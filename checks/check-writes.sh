#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Fails a write allowlist row with no validation record, or whose validation record does not name an existing file in the repo.
f=writes.tsv
[ -f "$f" ] || { echo "FAIL: $f is missing"; exit 1; }
awk -F'\t' -v cols="vehicle command validation_record" '
/^#/ || /^[[:space:]]*$/ { next }
!h {
  h = 1; n = split(cols, w, " ")
  for (i = 1; i <= NF; i++) c[$i] = i
  for (k = 1; k <= n; k++) if (!(w[k] in c)) { printf "FAIL: %s has no %s column\n", FILENAME, w[k]; exit 1 }
  next
}
{
  for (k = 1; k <= n; k++) if ($(c[w[k]]) == "") { printf "FAIL: %s line %d has a blank %s\n", FILENAME, NR, w[k]; exit 1 }
  p = $(c["validation_record"])
  if (p ~ /^\// || p ~ /\.\./ || index(p, "\047") > 0 || system("test -f \047" p "\047") != 0) { printf "FAIL: %s line %d validation record %s does not name an existing file in the repo\n", FILENAME, NR, p; exit 1 }
}' "$f" || exit 1
echo "PASS: $f"
