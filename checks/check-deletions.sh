#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Fails a deletion line with a blank date, file, hash or owner confirmation.
f=deletions.log
[ -f "$f" ] || { echo "FAIL: $f is missing"; exit 1; }
awk -F'\t' '
/^#/ || /^[[:space:]]*$/ { next }
{
  if (NF < 4) { printf "FAIL: %s line %d has %d fields, need 4\n", FILENAME, NR, NF; exit 1 }
  for (i = 1; i <= 4; i++) if ($i == "") { printf "FAIL: %s line %d has a blank field %d\n", FILENAME, NR, i; exit 1 }
}' "$f" || exit 1
echo "PASS: $f"
