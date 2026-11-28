#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Fails an allowlist row with a blank meaning, source or decoding rule.
f=allowlist.tsv
[ -f "$f" ] || { echo "FAIL: $f is missing"; exit 1; }
awk -F'\t' -v cols="id meaning source decoding_rule" '
/^#/ || /^[[:space:]]*$/ { next }
!h {
  h = 1; n = split(cols, w, " ")
  for (i = 1; i <= NF; i++) c[$i] = i
  for (k = 1; k <= n; k++) if (!(w[k] in c)) { printf "FAIL: %s has no %s column\n", FILENAME, w[k]; exit 1 }
  next
}
{
  for (k = 1; k <= n; k++) if ($(c[w[k]]) == "") { printf "FAIL: %s line %d has a blank %s\n", FILENAME, NR, w[k]; exit 1 }
}' "$f" || exit 1
echo "PASS: $f"
