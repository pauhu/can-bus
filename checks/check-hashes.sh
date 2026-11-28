#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Fails an hourly hash line whose hash is not 64 characters.
f=hashes/hourly.tsv
[ -f "$f" ] || { echo "FAIL: $f is missing"; exit 1; }
awk -F'\t' '
/^#/ || /^[[:space:]]*$/ { next }
{
  if (NF < 3 || length($3) != 64) { printf "FAIL: %s line %d has no 64-character sha256\n", FILENAME, NR; exit 1 }
}' "$f" || exit 1
echo "PASS: $f"
