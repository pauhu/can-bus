#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Fails a replay record with a blank decoder version, result or run date.
[ -d replay ] || { echo "FAIL: replay/ is missing"; exit 1; }
for f in replay/*.md; do
  [ -e "$f" ] || continue
  case "$f" in replay/TEMPLATE.md) continue ;; esac
  for k in "Decoder version" Result "Run date"; do
    grep -q "^$k:[[:space:]]*[^[:space:]]" "$f" || { echo "FAIL: $f has a blank $k"; exit 1; }
  done
done
echo "PASS: replay/"
