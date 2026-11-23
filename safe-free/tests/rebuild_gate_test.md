# Rebuild Cost Gate Tests

The cost class comes from the spare list entry's `rebuild_cost_class`
field — NOT from REBUILD_COSTS.md (which does not exist until task
129). The gate only engages for QUARANTINE_ONLY entries: NEVER_FREE
entries DENY at the spare check (Step 2) before the gate runs. All 7
current entries are NEVER_FREE, so these scenarios need a signed
fixture list via SAFE_FREE_SPARE_LIST (sign with `pl wsign` — a mock
.sig DENYs at verification).

## Test Scenarios
1. **NEVER Cost**: Attempt to quarantine a QUARANTINE_ONLY path whose entry class is `NEVER`. Expect immediate DENY.
2. **HIGH Cost (No Ticket)**: Attempt to quarantine a QUARANTINE_ONLY path marked `HIGH` without `--manual-approval`. Expect DENY.
3. **HIGH Cost (With Ticket, No YES)**: Attempt to quarantine a QUARANTINE_ONLY path marked `HIGH` with `--manual-approval` but enter `NO` or empty at prompt. Expect DENY.
4. **HIGH Cost (With Ticket, YES)**: Attempt to quarantine a QUARANTINE_ONLY path marked `HIGH` with `--manual-approval` and enter `YES`. Expect ALLOW.
5. **LOW Cost**: Attempt to quarantine a QUARANTINE_ONLY path marked `LOW`. Expect ALLOW without ticket.

## Test output (driver-appended)
