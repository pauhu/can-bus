# CAN Bus Logging: An Open Method

Copyright © 2026 Pauhu Ltd. Written and maintained by Pauhu Ltd. Free to use, copy and adapt under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), with credit to Pauhu Ltd.

A practical method for reading and logging data from a vehicle or machine over its CAN bus, through a standard diagnostic
port such as OBD2, on the owner's own device. There are two modes, and they are set up and recorded separately. Passive
listening never transmits. Active diagnostic polling sends standard read requests, which do transmit on the bus. Writes to
the vehicle, and clearing fault codes, are not part of either mode's default path. They need the controls in step 5, and a
confirmation on the device alone is not enough.

## The method

Work through the steps in order. A logging setup that skips the passive-listening check does not record anything.

## 1. Scope the data and get consent

Write which vehicle or machine is logged, whose data it is, what is recorded and why. The owner of the vehicle or machine
signs the scope. Data about other people, such as a passenger or an operator, is out of scope unless they also consent in
writing.

Accept when:

- the scope names the vehicle or machine, the owner, the purpose, the data fields and the modes in use;
- the signed scope is stored with the log.

## 2. Separate passive listening from active polling

Passive listening reads frames and never transmits. Its configuration must have every transmit path disabled. A bench
capture with the logger running shows no frames sent by the logger.

Active diagnostic polling sends standard read requests, such as requests for fault codes. Those requests do transmit. Active
polling is enabled only for the reads listed in its allowlist in polling.tsv, and each listed read is written in the scope.
Active polling never sends a write, a clear or any other command that changes the vehicle.

Keep the adapter's firmware and settings recorded, with the transmit settings for each mode.

Accept when:

- the configuration file lists the transmit path of passive listening as disabled;
- a bench capture with passive listening shows no frames sent by the logger;
- a bench capture with active polling shows only the reads named in polling.tsv being sent.

## 3. Allowlist the message identifiers

Log only the message identifiers listed in the allowlist. Unknown identifiers are counted, not stored in full, so the log does
not collect data the scope did not name. The allowlist is written with the meaning of each identifier and its source.

Accept when:

- a script rejects any stored frame whose identifier is not in the allowlist;
- the count of unknown identifiers is shown in each log summary.

## 4. Store locally first

The log is written to encrypted storage on the device. Nothing leaves the device without a separate step that asks the owner
to confirm the upload, names the destination and records the consent.

Accept when:

- the log file is encrypted at rest and the key is held on the device;
- a test with the network switched on shows no upload until the owner confirms.

## 5. Read fault codes, and control any write

Reading fault codes uses active polling. It is allowed and logged. Clearing a fault code, or writing any value to the vehicle
or machine, is refused unless all of these hold:

- an authorized person is present and named in the record;
- the vehicle is stationary and safe to work on, shown by the vehicle's own state data where it is available and by the
  person's check on site where it is not;
- the command is on the write allowlist for that vehicle;
- the vehicle-specific validation for that command is on file.

The person's confirmation on the device is required, but it is not enough on its own. Automated code never clears a code or
writes a value on its own. Each attempt, allowed or refused, is recorded with the person, the reason, the time and the result
of each check.

Accept when:

- a test that tries to clear a code without an authorized person, a stationary vehicle, an allowlisted command or a
  validation record is refused and logged;
- a test with every condition met records the person, the reason, the time and each check result, and the command is sent
  only to the vehicle named in the scope.

## 6. Timestamp the log and hash it into a separate record

Each frame has a timestamp from the device clock. The clock source is recorded. Every hour, the log file is hashed, and the
hash is appended to a separate protected record. That record is append-only and is kept apart from the log, so an
alteration of the log cannot also alter its hash.

Accept when:

- each frame in a sample carries a timestamp and clock source;
- an altered byte in a saved log file is detected by comparing the file with the hash in the separate append-only record.

## 7. Replay to check the decoding

Keep a recorded capture and its decoded output. Replay the capture and check that the decoding gives the same values. A
decoding change needs a new replay result before the new decoder is used.

Accept when:

- the replay of the reference capture reproduces the decoded values exactly;
- a changed decoder fails the replay until its result is recorded.

## 8. Delete on the owner's schedule

Keep logs only as long as the scope says. The owner chooses the schedule. Deletion is logged with the date and the file hash,
so the deletion itself can be checked.

Accept when:

- a script lists logs older than the schedule and deletes them after the owner's confirmation;
- each deletion is in the deletion log.

## What each check proves and does not prove

- The configuration check proves passive listening was set up without a transmit path. It does not prove the adapter hardware
  refuses every write. A bench test is needed for that.
- The passive capture proves the logger sent no frames during the test. It does not prove it sends nothing in other
  conditions. The active polling capture proves only the listed reads were sent during the test.
- The allowlist proves stored frames match the named identifiers. It does not prove the identifiers were decoded correctly.
- The write control test proves a clear or write is refused unless every condition holds. It does not prove the
  vehicle-specific validation is complete, or that the person understood what the command does.
- The hash check proves the log file has not changed since its hash was appended to the separate record. It does not prove
  the first copy was accurate.
- The replay proves the decoding reproduces the reference values. It does not prove the reference values match the
  vehicle's own display.

## Done means

Done means: the scope is signed, passive listening's transmit path is disabled and tested on a bench, active polling sends
only the reads named in polling.tsv, only allowlisted identifiers are stored, logs stay encrypted on the device until the
owner confirms an upload, fault codes are read through active polling, no clear or write happens without every control in
step 5, every log is timestamped and hashed into a separate protected record, the decoding replays correctly, and deletion
follows the owner's schedule. A logger that was never tested for its transmit behaviour in each mode is not done.

## Files to keep in the repo

    scope.md           the vehicle or machine, the owner, the purpose, the fields and the modes, signed
    adapter.md         the adapter model, firmware and settings, with the transmit checks for both modes
    allowlist.tsv      identifiers, meaning, source, and the decoding rule
    polling.tsv        the standard read requests active polling may send, with purpose
    writes.tsv         the write allowlist per vehicle, with the validation record for each command
    replay/            the reference capture, its decoded output and the replay result
    confirmations.log  each clear or write attempt, allowed or refused, with the person, the reason and the checks
    hashes/            the hourly hash of each log file, in a separate protected append-only record
    deletions.log      each deletion, with the date and the file hash

## Using Pauhu with this method

Pauhu is a modular AI system whose parts fit this method. It does not make a vehicle or machine safe to work on, and it does
not replace the bench test, the vehicle-specific validation or the on-site checks made by an authorized person. Where a part
supports it, an answer carries a source citation, its version date, the time it was retrieved and a receipt. Those records
help you trace where a decoding rule came from. They do not prove a reading correct.
