#!/bin/bash
# bbq.sh — Betterbird patch queue on git apply --reject
# usage: bbq.sh {push[-a]|pop[-a]|go <name>|new <path>|ref|export -a|series|applied}
set -e
QDIR="$PWD/.git/bbq"; STATUS="$QDIR/status"; BASE="$QDIR/base"
SERIES="${SERIES:-$PWD/.git/patches/series}"; mkdir -p "$QDIR"
PATCHROOT="${PATCHROOT:-.git/patches}"

top()   { [ -s "$STATUS" ] && tail -n1 "$STATUS" || true; }
is_clean() { [ -z "$(git status --porcelain | grep -v '\.rej$')" ]; }
must_clean() { is_clean || { echo "abort: uncommitted changes"; exit 1; }; }

check_identity() { git config --get user.name > /dev/null && git config --get user.email > /dev/null || { echo "abort: git identity (user.name/user.email) not configured"; exit 1; }; }

patch_message() {
  [ -f "$1" ] || return 0
  local line="" found=0
  while IFS= read -r line; do
    if [ "$found" = 0 ]; then
      case "$line" in
        "Subject:"*)
          echo "${line#Subject:}" | sed -e 's/^ *//' -e 's/^\[PATCH\] //'
          found=1
          ;;
        "#"*|"From "*|"From:"*|"Date:"*) continue ;;
        *) echo "$line"; found=1 ;;
      esac
    else
      case "$line" in
        "diff --git "*|"---") return 0 ;;
        "MIME-Version:"*|"Content-Type:"*|"Content-Transfer-Encoding:"*) continue ;;
        *) echo "$line" ;;
      esac
    fi
  done < "$1"
}

patch_subject() { patch_message "$1" | head -n1; }

copy_hints() {
  [ -f "$1" ] || return 0
  local line="" src=""
  while IFS= read -r line; do
    case "$line" in
      "copy from "*) src="${line#copy from }" ;;
      "copy to "*) [ -n "$src" ] && echo "${line#copy to }|$src"; src="" ;;
    esac
  done < "$1"
}

collect_hints() {
  local patch="$1" commit="$2" parent="$3" hints="$4" d="" s="" bd="" bs=""
  : > "$hints"
  while IFS='|' read -r d s; do
    bd="$(git ls-tree "$commit" -- "$d" 2>/dev/null | awk '{print $3}')"
    bs="$(git ls-tree "$parent" -- "$s" 2>/dev/null | awk '{print $3}')"
    if [ -n "$bd" ] && [ "$bd" = "$bs" ]; then
      echo "$d|$s" >> "$hints"
    fi
  done < <(copy_hints "$patch")
}

rewrite_copy_from() {
  local diff="$1" hints="$2"
  awk -v hintfile="$hints" '
    BEGIN { while ((getline line < hintfile) > 0) { split(line, a, "|"); hints[a[1]] = a[2] } }
    NR == FNR {
      if ($0 ~ /^diff --git /) {
        rest = substr($0, 13); idx = index(rest, " b/")
        dst = (idx > 0) ? substr(rest, idx + 3) : ""
      } else if ($0 ~ /^copy from / && dst != "") {
        has_copy[dst] = 1
      }
      next
    }
    /^diff --git / {
      rest = substr($0, 13); idx = index(rest, " b/")
      if (idx > 0) {
        dst = substr(rest, idx + 3)
        if ((dst in hints) && (dst in has_copy)) {
          print "diff --git a/" hints[dst] " b/" dst
          prev_dst = dst
          next
        }
      }
      prev_dst = ""
      print
      next
    }
    /^copy from / && prev_dst != "" {
      print "copy from " hints[prev_dst]
      prev_dst = ""
      next
    }
    { print }
  ' "$diff" "$diff"
}

list_series() { grep -vE '^[[:space:]]*(#|$)' "$SERIES" | awk '{print $1}'; }

next_patch() {
  local cur="$(top)" p=""
  for p in $(list_series); do
    if [ -z "$cur" ]; then
      echo "$p"
      return 0
    fi
    if [ "$p" = "$cur" ]; then
      cur=""
    fi
  done
  return 0
}

apply_patch() {
  check_identity
  echo "applying $1"
  if ! git apply --reject "$PATCHROOT/$1" 2> "$QDIR/apply.log"; then
    echo "patch failed, hunks saved:"
    cat "$QDIR/apply.log"
    find . -name '*.rej' -not -path './.git/*' -print
    git reset -q --hard
    return 1
  fi
  rm -f "$QDIR/apply.log"
  find . -name '*.rej' -not -path './.git/*' -delete
  git add -A
  if ! patch_message "$PATCHROOT/$1" | git commit -q -F -; then
    echo "commit failed, rolling back"
    git reset -q --hard
    return 1
  fi
  echo "$1" >> "$STATUS"
}

push_one() {
  must_clean
  local next="$(next_patch)"
  [ -n "$next" ] || { echo "all patches applied"; return 0; }
  apply_patch "$next"
}

pop_one() {
  must_clean
  [ -s "$STATUS" ] || { echo "no patches applied"; return 0; }
  [ "$(git rev-parse HEAD)" != "$(cat "$BASE")" ] || { echo "state file out of sync"; exit 1; }
  [ -f "$PATCHROOT/$(top)" ] || { echo "state file out of sync"; exit 1; }
  local subj="$(patch_subject "$PATCHROOT/$(top)")"
  if [ -n "$subj" ]; then
    [ "$(git log -1 --format=%s)" = "$subj" ] || { echo "state file out of sync"; exit 1; }
  fi
  git reset -q --hard HEAD~1
  sed -i '$d' "$STATUS"
  [ -s "$STATUS" ] && echo "now at: $(top)" || echo "no patches applied"
}

pop_all() {
  must_clean
  git reset -q --hard "$(cat "$BASE")"
  : > "$STATUS"
  echo "all patches popped"
}

qgo() {
  must_clean
  local name="$1" idx=0 n=0 line=""
  while IFS= read -r line; do n=$((n+1)); [ "$line" = "$name" ] && idx=$n; done < "$STATUS"
  if [ "$idx" -gt 0 ]; then
    git reset -q --hard "HEAD~$((n-idx))"
    head -n "$idx" "$STATUS" > "$STATUS.tmp" && mv "$STATUS.tmp" "$STATUS"
  else
    while [ "$(top)" != "$name" ]; do
      [ -n "$(next_patch)" ] || { echo "patch $name not in series"; exit 1; }
      push_one || exit 1
    done
  fi
  echo "now at: $(top)"
}

init() {
  mkdir -p "$QDIR"
  git rev-parse --verify HEAD > /dev/null || { echo "abort: not in a git checkout"; exit 1; }
  git rev-parse HEAD > "$BASE"
  : > "$STATUS"
  [ -f "$SERIES" ] || { mkdir -p "$(dirname "$SERIES")"; touch "$SERIES"; }
  echo "queue initialised, base: $(cat "$BASE")"
}

qnew() {
  local name="$1"
  local path="$PATCHROOT/$name"
  [ -n "$name" ] || { echo "usage: bbq.sh new <path-under-patches>"; exit 1; }
  check_identity
  must_clean
  mkdir -p "$(dirname "$path")"
  git commit -q --allow-empty -m "$(basename "$name")"
  echo "$name" >> "$STATUS"
  echo "$name" >> "$SERIES"
  touch "$path"
  echo "created $name, added to series"
}

export_head() {
  local name="$(top)"
  local path="$PATCHROOT/$name"
  [ -n "$name" ] || { echo "no patches applied"; exit 1; }
  local hints="$QDIR/hints" diff="$QDIR/export.diff"
  collect_hints "$path" HEAD HEAD~1 "$hints"
  git diff --find-copies-harder HEAD~1 HEAD -U4 > "$diff"
  {
    git log -1 --format='From %H Mon Sep 17 00:00:00 2001%nFrom: %an <%ae>%nDate: %ad%nSubject: %s%n%n%b' HEAD
    echo "---"
    rewrite_copy_from "$diff" "$hints"
  } > "$path"
  echo "exported $path"
}

qref() {
  check_identity
  git add -A
  git commit -q --amend --no-edit --allow-empty
  export_head
}

qexport_all() {
  must_clean
  local base="$(cat "$BASE")" name="" c=""
  local hints="$QDIR/hints" diff="$QDIR/export.diff"
  git rev-list --reverse "$base..HEAD" > "$QDIR/commits"
  while IFS= read -r name; do
    IFS= read -r c < "$QDIR/commits" || { echo "series longer than history"; exit 1; }
    sed -i '1d' "$QDIR/commits"
    collect_hints "$PATCHROOT/$name" "$c" "$c~1" "$hints"
    git diff --find-copies-harder "$c~1" "$c" -U4 > "$diff"
    {
      git log -1 --format='From %H Mon Sep 17 00:00:00 2001%nFrom: %an <%ae>%nDate: %ad%nSubject: %s%n%n%b' "$c"
      echo "---"
      rewrite_copy_from "$diff" "$hints"
    } > "$PATCHROOT/$name"
    echo "exported $PATCHROOT/$name"
  done < "$STATUS"
}

case "${1:-}" in
  init)   init ;;
  push)   if [ "$2" = "-a" ]; then while [ -n "$(next_patch)" ]; do push_one; done; else push_one; fi ;;
  pop)    if [ "$2" = "-a" ]; then pop_all; else pop_one; fi ;;
  go)     qgo "$2" ;;
  new)    qnew "$2" ;;
  ref)    qref ;;
  export) [ "$2" = "-a" ] && qexport_all ;;
  series) list_series ;;
  applied) cat "$STATUS" 2>/dev/null ;;
  *) echo "usage: bbq.sh {init|push[-a]|pop[-a]|go <name>|new <path>|ref|export -a|series|applied}"; exit 1 ;;
esac
