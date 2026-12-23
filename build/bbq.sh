#!/bin/bash
# bbq.sh — Betterbird patch queue on git apply --reject
# usage: bbq.sh {push[-a]|pop[-a]|go <name>|new <path>|ref|export -a|series|applied}
set -e
QDIR="$PWD/.git/bbq"; STATUS="$QDIR/status"; BASE="$QDIR/base"
SERIES="${SERIES:-$PWD/.git/patches/series}"; mkdir -p "$QDIR"
PATCHROOT="${PATCHROOT:-.git/patches}"

top()   { [ -s "$STATUS" ] && tail -n1 "$STATUS"; }
is_clean() { [ -z "$(git status --porcelain | grep -v '\.rej$')" ]; }
must_clean() { is_clean || { echo "abort: uncommitted changes"; exit 1; }; }

list_series() { grep -vE '^[[:space:]]*(#|$)' "$SERIES" | awk '{print $1}'; }

next_patch() {
  local cur="$(top)" seen=0 p=""
  for p in $(list_series); do
    if [ "$seen" = 1 ]; then echo "$p"; return 0; fi
    if [ -z "$cur" ] || [ "$(basename "$p")" = "$cur" ]; then seen=1; fi
  done
  return 0
}

apply_patch() {
  echo "applying $(basename "$1")"
  if ! git apply --reject "$PATCHROOT/$1"; then
    echo "patch failed, hunks saved:"
    find . -name '*.rej' -not -path './.git/*' -print
    git reset -q --hard
    return 1
  fi
  find . -name '*.rej' -not -path './.git/*' -delete
  git add -A
  git commit -q -m "$(basename "$1")"
  echo "$(basename "$1")" >> "$STATUS"
}

push_one() {
  must_clean
  local next="$(next_patch)"
  [ -n "$next" ] || { echo "all patches applied"; return 0; }
  apply_patch "$next"
}

pop_one() {
  must_clean
  [ -s "$STATUS" ] || { echo "no patches applied"; exit 1; }
  [ "$(git log -1 --format=%s)" = "$(top)" ] || { echo "state file out of sync"; exit 1; }
  git reset -q --hard HEAD~1
  sed -i '$d' "$STATUS"
  echo "now at: $(top)"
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
  local name="$1" path="$PATCHROOT/$name"
  [ -n "$name" ] || { echo "usage: bbq.sh new <path-under-patches>"; exit 1; }
  must_clean
  mkdir -p "$(dirname "$path")"
  git commit -q --allow-empty -m "$(basename "$name")"
  echo "$(basename "$name")" >> "$STATUS"
  echo "$name" >> "$SERIES"
  touch "$path"
  echo "created $name, added to series"
}

export_head() {
  local name="$(git log -1 --format=%s)"
  local path="$(grep "/$name\.patch$" "$SERIES" | head -n1)"
  [ -n "$path" ] || { echo "patch $name not in series"; exit 1; }
  git format-patch -1 --stdout HEAD > "$PATCHROOT/$path"
  echo "exported $PATCHROOT/$path"
}

qref() {
  git add -A
  git commit -q --amend --no-edit --allow-empty
  export_head
}

qexport_all() {
  must_clean
  local base="$(cat "$BASE")" name="" c="" path=""
  git rev-list --reverse "$base..HEAD" > "$QDIR/commits"
  while IFS= read -r name; do
    IFS= read -r c < "$QDIR/commits" || { echo "series longer than history"; exit 1; }
    sed -i '1d' "$QDIR/commits"
    path="$(grep "/$name\.patch$" "$SERIES" | head -n1)"
    git format-patch -1 --stdout "$c" > "$PATCHROOT/$path"
    echo "exported $PATCHROOT/$path"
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
