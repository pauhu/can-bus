#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Fails a write allowlist row with a blank field, or whose validation record does not resolve (symlinks followed) to a regular file inside the repo. A header-only writes.tsv prints SKIP. It does not read the validation record or prove the write is safe.
f=writes.tsv
[ -f "$f" ] || { echo "FAIL: $f is missing"; exit 1; }
ROOT=$(pwd -P) || exit 1
awk -F'\t' -v root="$ROOT" -v cols="vehicle command validation_record" '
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
  if (p ~ /^\// || p ~ /\.\./ || index(p, "\047") > 0) { printf "FAIL: %s line %d validation record %s is not a plain relative path\n", FILENAME, NR, p; bad = 1; exit 1 }
  cmd = "realpath -e -- \047" p "\047 2>/dev/null"; r = ""; cmd | getline r; close(cmd)
  if (r == "" || index(r, root "/") != 1 || system("test -f \047" r "\047") != 0) { printf "FAIL: %s line %d validation record %s does not resolve to a file inside the repo\n", FILENAME, NR, p; bad = 1; exit 1 }
}
END { if (!rows && !bad) print "EMPTY" }' "$f" > .writes.out; rc=$?
out=$(cat .writes.out); rm -f .writes.out
[ "$rc" -eq 0 ] || { echo "$out"; exit 1; }
[ "$out" = EMPTY ] && { echo "SKIP: $f has no write row yet (empty template)"; exit 0; }
echo "PASS: $f (validation records exist inside the repo; their content is not read)"
