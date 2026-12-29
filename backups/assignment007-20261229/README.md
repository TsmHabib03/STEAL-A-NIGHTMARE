# Economy recovery preservation

Created during Assignment 007 on 29 December 2026. These two files preserve the owner-identified working economy place and its newer auto-recovery file outside Windows Temp and Studio AutoSaves.

- `Economy-0061-Isolated.rbxl` is a byte-identical copy of the saved Temp place, last written on 28 December at 14.56 UTC.
- `Economy-0061-Isolated_AutoRecovery_0.rbxl` is a distinct recovery snapshot, last written on 29 December at 07.10 UTC. Its newer timestamp does not establish that its behavior is correct.
- [Preservation manifest](preservation-manifest.json) records exact original paths, timestamps, sizes and SHA-256 values. Each source was hashed before and after copying, and both hashes matched the copy.
- [Live Edit capture](../../docs/evidence/assignment007-studio-edit-captures.json) separately preserves script text read from the open Economy and visual QA Edit DataModels. It does not serialize unsaved scene objects, script-editor draft buffers or Play state.

Neither copy was opened, saved through Studio, integrated or promoted during this assignment. FULLMAP remains the named playable baseline. Retain both files until an isolated comparison establishes which state contains the desired work. Disconnect the applicable automatic sync before opening a recovery copy for a future authorized comparison. Never overwrite the preserved files during that investigation.
