# Release checklist

- [ ] `scripts/verify-all.sh` passes: every target, 8 suites, every binding.
- [ ] Windows exports and DLL dependencies checked; "not run on Windows" said plainly if true.
- [ ] README "what's new", dialect, gaps, targets, binding table match the code.
- [ ] Version strings relabelled (SOURCE_ID, shell banner, headers, messages).
- [ ] New branch `v0.N`; commit authored and committed by the owner only; no other names anywhere.
- [ ] Fresh clone builds and passes `test-sql`, `test-sqlite3-c`, `test-asm-sql`.
- [ ] `scripts/package.sh`: bundle verified, source zip, binaries zip, patch.
- [ ] Handover: files attached, commands one per line, which zip holds the exe.
- [ ] Notes updated with commit id, files, open gaps.
