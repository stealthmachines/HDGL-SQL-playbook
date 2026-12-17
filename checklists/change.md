# Change checklist

- [ ] Read RULES.md (authorship, no third party, no pushes).
- [ ] Edit with a script that asserts each replaced string occurs once. CRLF files edited as bytes.
- [ ] `make -s` and `make -s sqlite3` (both).
- [ ] `scripts/compare.sh t.py`: same output as real SQLite, including errors and NULLs.
- [ ] Answers pinned in `tests/test_sql.c`, generated from SQLite.
- [ ] New statement shape excluded from the fast lane; strict table check walks it; new keywords reserved.
- [ ] `make test-sql test-asm-sql` pass (and anything else the change touches).
- [ ] README updated in the same change.
