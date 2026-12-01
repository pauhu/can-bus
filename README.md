# Pauhu CAN Bus Logging

CAN bus logging method: read-only vehicle and machine data logs on your device, OBD2 included. Free developer key via GitHub.

This repository is a base pack: the open method in [METHOD.md](METHOD.md), plus everything an AI coding assistant needs to connect to the Pauhu demo backend over MCP. Fork it and build your own expansion pack.

## Quickstart

1. Get a free Pauhu developer key by signing in with GitHub at https://api.pauhu.dev/v1/dev/github/start (terms: https://pauhu.dev/developer-terms/). Free, 90 days, 50 requests a day (reset 00:00 UTC), at most 5 a minute.
2. Set it in your own environment: `export PAUHU_DEV_KEY=...`
3. Run one example: `bash examples/quickstart.sh`, `node examples/quickstart.mjs` or `python3 examples/quickstart.py`. Without a key, each stops and says where to get one.
4. To connect an AI assistant, use `examples/mcp-config.json` or `server.json`. Instructions for agents are in [AGENTS.md](AGENTS.md).

## The Method

[METHOD.md](METHOD.md) is a step-by-step method you can run with your own tools, with checkable acceptance criteria and what each check does and does not prove.

## Utensils

Empty templates and checks for the files the method names. Each check prints PASS, FAIL or SKIP and exits 1 only on FAIL. SKIP means the record has no entries yet, so nothing was verified; on an empty template a PASS means there was no record to fail, not that the work was done. A check proves record format and links, not that the method is complete, and it never runs a test or reads a served copy.

- `scope.md`: the vehicle or machine, owner, purpose, data fields, modes and signature.
- `adapter.md`: adapter model, firmware, settings and the transmit checks for both modes.
- `allowlist.tsv`: allowed message identifiers with meaning, source and decoding rule.
- `polling.tsv`: the standard read requests active polling may send, with purpose.
- `writes.tsv`: the write allowlist per vehicle, with a validation record for each command.
- `replay/`: reference replay records (`replay/TEMPLATE.md`).
- `confirmations.log`: each clear or write attempt, allowed or refused.
- `hashes/hourly.tsv`: hourly hashes of each log file, kept in a separate append-only record.
- `deletions.log`: each deletion with its date, file hash and owner confirmation.
- `checks/check-allowlist.sh`: fails an allowlist row with a blank meaning, source or decoding rule.
- `checks/check-polling.sh`: fails a polling read with a blank purpose or scope reference.
- `checks/check-writes.sh`: fails a write row with a blank field or a validation record that does not resolve (symlinks followed) to a file inside the repo. Header only: SKIP. The record's content is not read.
- `checks/check-confirmations.sh`: fails an attempt line with a blank field.
- `checks/check-hashes.sh`: fails an hourly hash line that is not a 64-character sha256.
- `checks/check-deletions.sh`: fails a deletion line with a blank field.
- `checks/check-replay.sh`: fails a replay record with a blank decoder version, result or run date.
- `.github/workflows/checks.yml`: runs every script in `checks/` on push.

## The Pauhu Menu

This repository is one item on [the Pauhu Menu](https://github.com/pauhu), which lists every Pauhu repository and the developer key terms in one place.

## Build Your Own Expansion Pack

Fork this base pack and add your own tools; see [EXTENDING.md](EXTENDING.md). Keep the LICENSE and NOTICE files.

## Licence

METHOD.md is licensed under CC BY 4.0, with credit to Pauhu Ltd. Every other file in this repository, including code, configuration, README.md, AGENTS.md and llms.txt, is licensed under the Apache License 2.0 ([LICENSE](LICENSE), [NOTICE](NOTICE)).

Copyright © 2026 Pauhu Ltd. Written and maintained by Pauhu Ltd.
