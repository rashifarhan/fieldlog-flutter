# Build order

1. Scaffold Android and iOS targets with Flutter. Define immutable visit data and a repository contract.
2. Store drafts, visits and retry times in Drift. Check restart and repeated submission with a file-backed database.
3. Persist simulated receipts separately. Test a server commit followed by a dropped response.
4. Serialize uploads and schedule retries. Exercise overlapping triggers, limits, timeouts and yesterday’s backlog.
5. Connect the two screens, validation, draft recovery, photo picker and feedback. Test local failures without clearing usable data.
6. Review edge cases, record the flow, check a fresh clone and add Android CI.

The review found that a manual retry could stop after five deferred visits and an interrupted save could restore an earlier edit. Regression tests now exercise eight deferred visits and an immediate save after typing.
