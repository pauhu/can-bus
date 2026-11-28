#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Fails a write allowlist row with a blank field, or whose validation record does not resolve (symlinks followed) to a regular file inside the repo. A header-only writes.tsv prints SKIP. It does not read the validation record or prove the write is safe.
f=writes.tsv
[ -f "$f" ] || { echo "FAIL: $f is missing"; exit 1; }
ROOT=$(pwd -P) || exit 1
t=$(mktemp) || exit 1
trap 'rm -f "$t"' EXIT
# awk only validates columns and prints "line<TAB>path"; paths never reach a shell.
awk -F'\t' -v cols="vehicle command validation_record" '
/^#/ || /^[[:space:]]*$/ { next }
!h {
  h = 1; n = split(cols, w, " ")
  for (i = 1; i <= NF; i++) c[$i] = i
  for (k = 1; k <= n; k++) if (!(w[k] in c)) { printf "FAIL: %s has no %s column\n", FILENAME, w[k]; bad = 1; exit 1 }
  next
}
{
  for (k = 1; k <= n; k++) if ($(c[w[k]]) == "") { printf "FAIL: %s line %d has a blank %s\n", FILENAME, NR, w[k]; bad = 1; exit 1 }
  p = $(c["validation_record"])
  rows++
  if (p ~ /^\// || p ~ /\.\./) { printf "FAIL: %s line %d validation record %s is not a plain relative path\n", FILENAME, NR, p; bad = 1; exit 1 }
  printf "ROW\t%d\t%s\n", NR, p
}
END { if (!rows && !bad) print "EMPTY" }' "$f" > "$t"; rc=$?
if [ "$rc" -ne 0 ]; then grep '^FAIL' "$t"; exit 1; fi
[ "$(cat "$t")" = EMPTY ] && { echo "SKIP: $f has no write row yet (empty template)"; exit 0; }
bad=0
while IFS='	' read -r tag ln p; do
  [ "$tag" = ROW ] || continue
  r=$(realpath -e -- "$p" 2>/dev/null) || r=""
  case "$r" in "$ROOT"/*) [ -f "$r" ] || r="" ;; *) r="" ;; esac
  if [ -z "$r" ]; then echo "FAIL: $f line $ln validation record $p does not resolve to a file inside the repo"; bad=1; break; fi
done < "$t"
[ "$bad" -eq 0 ] || exit 1
echo "PASS: $f (validation records exist inside the repo; their content is not read)"
