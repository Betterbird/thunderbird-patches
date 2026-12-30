#!/bin/bash
# bbq.sh — Betterbird patch queue on git apply --reject
# usage: bbq.sh {init|push[-a]|pop[-a]|update <rev>|go <name>|new [-m <message>] <path>|del <path>|ren <old> <new>|import <url> <path>|ref|export <patch|commit>|msg <message>|fold <path>|log|fail|ser|app|revert [<file>...]|purge|st}
set -e
QDIR="$PWD/.git/bbq"; STATUS="$QDIR/status"; BASE="$QDIR/base"
SERIES="${SERIES:-$PWD/.git/patches/series}"; mkdir -p "$QDIR"
PATCHROOT="${PATCHROOT:-.git/patches}"

top()   { [ -s "$STATUS" ] && tail -n1 "$STATUS" || true; }
is_clean() { [ -z "$(git status --porcelain | grep -v '\.rej$')" ]; }
must_clean() { is_clean || { echo "abort: uncommitted changes"; exit 1; }; }

check_identity() { git config --get user.name > /dev/null && git config --get user.email > /dev/null || { echo "abort: git identity (user.name/user.email) not configured"; exit 1; }; }

check_init() { [ -f "$BASE" ] || { echo "no queue initialised, run bbq init"; exit 1; }; }

patch_message() {
  [ -f "$1" ] || return 0
  local line="" found=0
  while IFS= read -r line; do
    if [ "$found" = 0 ]; then
      case "$line" in
        "diff --git "*) return 0 ;;
        ""|[[:space:]]*) continue ;;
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

commit_message() {
  local msg="$(patch_message "$1")"
  if [ -n "$msg" ]; then echo "$msg"; else basename "$1"; fi
}

patch_subject() { patch_message "$1" | head -n1; }

copy_hints() {
  [ -f "$1" ] || return 0
  local line="" src="" dst=""
  while IFS= read -r line; do
    case "$line" in
      "copy from "*) src="${line#copy from }"; src="${src%$'\r'}" ;;
      "copy to "*)
        dst="${line#copy to }"
        dst="${dst%$'\r'}"
        [ -n "$src" ] && echo "$dst|$src"
        src=""
        ;;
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
    BEGIN {
      BINMODE = 3
      while ((getline line < hintfile) > 0) { split(line, a, "|"); hints[a[1]] = a[2] }
    }
    NR == FNR {
      if ($0 ~ /^diff --git /) {
        rest = substr($0, 13); idx = index(rest, " b/")
        dst = (idx > 0) ? substr(rest, idx + 3) : ""
        gsub(/[[:space:]]+$/, "", dst)
      } else if ($0 ~ /^copy from / && dst != "") {
        has_copy[dst] = 1
      }
      next
    }
    /^diff --git / {
      rest = substr($0, 13); idx = index(rest, " b/")
      if (idx > 0) {
        dst = substr(rest, idx + 3)
        gsub(/[[:space:]]+$/, "", dst)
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
  [ -f "$PATCHROOT/$1" ] || { echo "patch file $1 not found"; return 1; }
  find . -name '*.rej' -not -path './.git/*' -delete
  echo "applying $1"
  if ! git apply --reject "$PATCHROOT/$1" 2> "$QDIR/apply.log"; then
    if grep -q "No valid patches in input" "$QDIR/apply.log"; then
      rm -f "$QDIR/apply.log"
      if commit_message "$PATCHROOT/$1" | git commit -q --allow-empty -F -; then
        echo "$1" >> "$STATUS"
      fi
      return 0
    fi
    echo "patch failed, hunks saved:"
    cat "$QDIR/apply.log"
    find . -name '*.rej' -not -path './.git/*' -print
    git add -A -- . ':(exclude)*.rej'
    if commit_message "$PATCHROOT/$1" | git commit -q --allow-empty -F -; then
      echo "$1" >> "$STATUS"
      echo "partially applied, fix up and refresh $1"
    fi
    return 1
  fi
  rm -f "$QDIR/apply.log"
  git add -A
  if ! commit_message "$PATCHROOT/$1" | git commit -q -F -; then
    echo "commit failed, rolling back"
    git reset -q --hard
    return 1
  fi
  echo "$1" >> "$STATUS"
}

push_one() {
  check_init
  must_clean
  git merge-base --is-ancestor "$(cat "$BASE")" HEAD 2>/dev/null || { echo "base out of sync, run bbq init"; exit 1; }
  local next="$(next_patch)"
  [ -n "$next" ] || { echo "all patches applied"; return 0; }
  apply_patch "$next"
}

pop_one() {
  check_init
  must_clean
  [ -s "$STATUS" ] || { echo "no patches applied"; return 0; }
  [ "$(git rev-parse HEAD)" != "$(cat "$BASE")" ] || { echo "state file out of sync"; exit 1; }
  [ -f "$PATCHROOT/$(top)" ] || { echo "state file out of sync"; exit 1; }
  local subj="$(patch_subject "$PATCHROOT/$(top)")"
  if [ -n "$subj" ]; then
    [ "$(git log -1 --format=%B | head -n1)" = "$subj" ] || { echo "state file out of sync"; exit 1; }
  fi
  local popping="$(top)"
  echo "popping $popping"
  git reset -q --hard HEAD~1
  sed -i '$d' "$STATUS"
  [ -s "$STATUS" ] && echo "now at: $(top)" || echo "no patches applied"
}

pop_all() {
  check_init
  must_clean
  [ -s "$STATUS" ] || { echo "no patches applied"; return 0; }
  if [ "$(git rev-parse HEAD)" != "$(cat "$BASE")" ]; then
    local applied=$(wc -l < "$STATUS")
    local commits=$(git rev-list --count "$(cat "$BASE")..HEAD")
    [ "$applied" = "$commits" ] || { echo "state file out of sync"; exit 1; }
  fi
  git reset -q --hard "$(cat "$BASE")"
  : > "$STATUS"
  echo "all patches popped"
}

qlog() {
  check_init
  local out="$(git log --oneline --reverse "$(cat "$BASE")..HEAD")"
  [ -n "$out" ] && echo "$out" || echo "no patches applied"
}

qfailures() {
  [ -f "$QDIR/apply.log" ] || { echo "no apply log"; return 0; }
  cat "$QDIR/apply.log"
}

qseries() {
  check_init
  local p=""
  for p in $(list_series); do
    if grep -qxF "$p" "$STATUS" 2>/dev/null; then
      echo "$p (*)"
    else
      echo "$p"
    fi
  done
}

qapp() {
  check_init
  [ -s "$STATUS" ] || { echo "no patches applied"; return 0; }
  cat "$STATUS"
}

qupdate() {
  local rev="$1"
  [ -n "$rev" ] || { echo "usage: bbq.sh update <rev>"; exit 1; }
  [ -s "$STATUS" ] && { echo "patches applied, pop them first"; exit 1; }
  git fetch origin "$rev"
  git config advice.detachedHead false
  git checkout "$rev"
  init
}

qrevert() {
  if [ "$#" -gt 0 ]; then
    git reset -q --hard -- "$@"
  else
    git reset -q --hard
  fi
  echo "revert done"
}

qclean() {
  git clean -fd
  find . -name '*.rej' -not -path './.git/*' -delete
}

qst() {
  git status
  local rej="$(find . -name '*.rej' -not -path './.git/*' -print)"
  if [ -n "$rej" ]; then
    echo
    echo "Rejected hunks (.rej):"
    echo "$rej"
  fi
}

qdel() {
  local p="$1"
  [ -n "$p" ] || { echo "usage: bbq.sh del <path>"; exit 1; }
  check_init
  list_series | grep -qxF "$p" || { echo "patch $p not in series"; exit 1; }
  grep -qxF "$p" "$STATUS" 2>/dev/null && { echo "patch $p is applied, cannot delete"; exit 1; }
  awk -v p="$p" '$1 != p' "$SERIES" > "$SERIES.tmp" && mv "$SERIES.tmp" "$SERIES"
  rm -f "$PATCHROOT/$p"
  echo "deleted $p"
}

qren() {
  local old="$1" new="$2"
  [ -n "$old" ] && [ -n "$new" ] || { echo "usage: bbq.sh ren <old-path> <new-path>"; exit 1; }
  check_init
  [ -f "$PATCHROOT/$old" ] || { echo "patch $old not found"; exit 1; }
  [ ! -e "$PATCHROOT/$new" ] || { echo "$new already exists"; exit 1; }
  mkdir -p "$(dirname "$PATCHROOT/$new")"
  mv "$PATCHROOT/$old" "$PATCHROOT/$new"
  awk -v o="$old" -v n="$new" '$1 == o { print n; next } { print }' "$SERIES" > "$SERIES.tmp" && mv "$SERIES.tmp" "$SERIES"
  if grep -qxF "$old" "$STATUS" 2>/dev/null; then
    awk -v o="$old" -v n="$new" '$0 == o { print n; next } { print }' "$STATUS" > "$STATUS.tmp" && mv "$STATUS.tmp" "$STATUS"
  fi
  echo "renamed $old to $new"
}

insert_series() {
  local p="$1" n=0 last=0 first=0 line="" f=""
  while IFS= read -r line; do
    n=$((n+1))
    f="${line%% *}"
    [ -n "$f" ] || continue
    case "$f" in
      \#*) continue ;;
    esac
    if [ "$first" -eq 0 ]; then first=$n; fi
    if grep -qxF "$f" "$STATUS" 2>/dev/null; then
      last=$n
    fi
  done < "$SERIES"
  if [ "$last" -gt 0 ]; then
    awk -v after="$last" -v p="$p" 'NR == after { print; print p; next } { print }' "$SERIES" > "$SERIES.tmp" && mv "$SERIES.tmp" "$SERIES"
  elif [ "$first" -gt 0 ]; then
    awk -v before="$first" -v p="$p" 'NR == before { print p } { print }' "$SERIES" > "$SERIES.tmp" && mv "$SERIES.tmp" "$SERIES"
  else
    { echo "$p"; cat "$SERIES"; } > "$SERIES.tmp" && mv "$SERIES.tmp" "$SERIES"
  fi
}

qimport() {
  local url="$1" p="$2"
  [ -n "$url" ] && [ -n "$p" ] || { echo "usage: bbq.sh import <url> <path-under-patches>"; exit 1; }
  check_init
  local fetch="$url"
  case "$fetch" in
    */rev/*) fetch="${fetch/\/rev\//\/raw-rev\/}" ;;
  esac
  [ -e "$PATCHROOT/$p" ] && { echo "$p already exists"; exit 1; }
  list_series | grep -qxF "$p" && { echo "$p already in series"; exit 1; }
  mkdir -p "$(dirname "$PATCHROOT/$p")"
  wget -q -O "$PATCHROOT/$p" "$fetch" || curl -sL -o "$PATCHROOT/$p" "$fetch" || { echo "download failed"; exit 1; }
  insert_series "$p"
  echo "imported $p"
}

qgo() {
  check_init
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
  git config core.autocrlf false
  echo "queue initialised, base: $(cat "$BASE")"
}

qnew() {
  local msg="" name=""
  if [ "$1" = "-m" ]; then
    msg="$2"
    name="$3"
  else
    name="$1"
  fi
  [ -n "$name" ] || { echo "usage: bbq.sh new [-m <message>] <path-under-patches>"; exit 1; }
  case "$name" in
    *.patch) ;;
    *) echo "patch path must end in .patch"; exit 1 ;;
  esac
  check_init
  local path="$PATCHROOT/$name"
  check_identity
  mkdir -p "$(dirname "$path")"
  git add -A -- . ':(exclude)*.rej'
  if [ -n "$msg" ]; then
    git commit -q --allow-empty -m "$msg"
  else
    git commit -q --allow-empty -m "$(basename "$name")"
  fi
  echo "$name" >> "$STATUS"
  insert_series "$name"
  export_head quiet
  echo "created $name, added to series"
}

emit_export() {
  local c="$1" patch="$2"
  local hints="$QDIR/hints" diff="$QDIR/export.diff"
  if [ -n "$patch" ]; then
    collect_hints "$patch" "$c" "$c~1" "$hints"
  fi
  git diff --find-copies-harder "$c~1" "$c" -U4 > "$diff"
  echo "# Git commit patch"
  git log -1 --format='# User %an <%ae>' "$c"
  echo "# Date $(git log -1 --format='%ai' "$c")"
  git log -1 --format='%B' "$c"
  if [ -n "$patch" ]; then
    rewrite_copy_from "$diff" "$hints"
  else
    cat "$diff"
  fi
}

export_head() {
  local name="$(top)"
  local path="$PATCHROOT/$name"
  [ -n "$name" ] || { echo "no patches applied"; exit 1; }
  emit_export HEAD "$path" > "$QDIR/export.out"
  mv "$QDIR/export.out" "$path"
  [ "$1" = "quiet" ] || echo "exported $path"
}

qexport() {
  local arg="$1" c="" name=""
  [ -n "$arg" ] || { echo "usage: bbq.sh export <patch-path|commit>"; exit 1; }
  if list_series | grep -qxF "$arg"; then
    check_init
    if grep -qxF "$arg" "$STATUS" 2>/dev/null; then
      name="$arg"
      local n=$(grep -nxF "$arg" "$STATUS" | head -n1 | cut -d: -f1)
      c="$(git rev-list --reverse "$(cat "$BASE")..HEAD" | sed -n "${n}p")"
    else
      echo "patch $arg not applied"
      exit 1
    fi
  else
    c="$(git rev-parse --verify "$arg^{commit}" 2>/dev/null)" || { echo "no such patch or commit: $arg"; exit 1; }
  fi
  emit_export "$c" "${name:+$PATCHROOT/$name}"
}

qref() {
  check_init
  check_identity
  git add -A -- . ':(exclude)*.rej'
  git commit -q --amend --no-edit --allow-empty
  export_head
}

qmsg() {
  local msg="$1"
  [ -n "$msg" ] || { echo "usage: bbq.sh msg <message>"; exit 1; }
  check_init
  [ -s "$STATUS" ] || { echo "no patches applied"; exit 1; }
  check_identity
  git commit -q --amend -m "$msg"
  export_head
}

qfold() {
  local name="$1"
  [ -n "$name" ] || { echo "usage: bbq.sh fold <path>"; exit 1; }
  check_init
  [ -s "$STATUS" ] || { echo "no patches applied"; exit 1; }
  grep -qxF "$name" "$STATUS" 2>/dev/null && { echo "patch $name is applied, pop it first"; exit 1; }
  list_series | grep -qxF "$name" || { echo "patch $name not in series"; exit 1; }
  local next="$(next_patch)"
  [ "$next" = "$name" ] || { echo "patch $name is not the next unapplied patch"; exit 1; }
  check_identity
  must_clean
  echo "folding $name into $(top)"
  find . -name '*.rej' -not -path './.git/*' -delete
  if ! git apply --reject "$PATCHROOT/$name" 2> "$QDIR/apply.log"; then
    echo "patch failed, hunks saved:"
    cat "$QDIR/apply.log"
    find . -name '*.rej' -not -path './.git/*' -print
    echo "partially applied, fix up and refresh $(top)"
  fi
  rm -f "$QDIR/apply.log"
  git add -A -- . ':(exclude)*.rej'
  local msg2="$(commit_message "$PATCHROOT/$name")"
  {
    printf '%s\n' "$(git log -1 --format=%B HEAD)"
    echo "* * *"
    echo "$msg2"
  } | git commit -q --amend --allow-empty -F -
  export_head quiet
  awk -v p="$name" '$1 != p' "$SERIES" > "$SERIES.tmp" && mv "$SERIES.tmp" "$SERIES"
  rm -f "$PATCHROOT/$name"
  echo "folded $name into $(top)"
}

case "${1:-}" in
  init)   init ;;
  push)   if [ "$2" = "-a" ]; then
            while [ -n "$(next_patch)" ]; do push_one; done
            [ -n "$(next_patch)" ] || echo "all patches applied"
          else push_one; fi ;;
  pop)    if [ "$2" = "-a" ]; then pop_all; else pop_one; fi ;;
  update) qupdate "$2" ;;
  revert) shift; qrevert "$@" ;;
  purge)  qclean ;;
  st)     qst ;;
  go)     qgo "$2" ;;
  new)    shift; qnew "$@" ;;
  del)    qdel "$2" ;;
  ren)    qren "$2" "$3" ;;
  import) qimport "$2" "$3" ;;
  ref)    qref ;;
  export) qexport "$2" ;;
  msg)    qmsg "$2" ;;
  fold)   qfold "$2" ;;
  log)    qlog ;;
  fail)   qfailures ;;
  ser)    qseries ;;
  app)    qapp ;;
  *) echo "usage: bbq.sh {init|push[-a]|pop[-a]|update <rev>|go <name>|new [-m <message>] <path>|del <path>|ren <old> <new>|import <url> <path>|ref|export <patch|commit>|msg <message>|fold <path>|log|fail|ser|app|revert [<file>...]|purge|st}"; exit 1 ;;
esac
