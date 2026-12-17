# HDGL-SQL playbook

How work on [HDGL-SQL](https://github.com/stealthmachines/HDGL-SQL) is done: the rules, the loop for every change, the checks before a release, and how a release is handed over. Written down from the v0.3 → v0.5 work so the next worker, person or program, starts where the last one stopped.

| File | What it is |
|------|-----------|
| [RULES.md](RULES.md) | The owner's rules. They come before anything else here. |
| [WORKFLOW.md](WORKFLOW.md) | The loop for one change: edit, compare against SQLite, pin the answer in a test. |
| [UNIVERSALITY.md](UNIVERSALITY.md) | How HDGL-SQL runs wherever SQLite runs: the two ways in, the targets, every binding and how it is checked. |
| [RELEASE.md](RELEASE.md) | Full verification, then branch, bundle, zips, patch, and the owner's push commands. |
| [LESSONS.md](LESSONS.md) | Things that went wrong once and how to not repeat them. |
| [checklists/change.md](checklists/change.md) | One-page checklist for a change. |
| [checklists/release.md](checklists/release.md) | One-page checklist for a release. |
| [scripts/compare.sh](scripts/compare.sh) | Run one script on real SQLite and on HDGL-SQL; the outputs must match. |
| [scripts/verify-all.sh](scripts/verify-all.sh) | Every build target, every test suite, every binding. |
| [scripts/package.sh](scripts/package.sh) | Bundle, source zip, binaries zip, patch, from a finished branch. |

The short version:

1. Read [RULES.md](RULES.md).
2. Make the change; prove it gives SQLite's answer (`scripts/compare.sh`), then pin that answer in `tests/test_sql.c`.
3. Before calling anything done, run `scripts/verify-all.sh`. Nothing is "done" until it ran.
4. Release on a new branch with `scripts/package.sh`; the owner pushes it himself with the commands it prints.
