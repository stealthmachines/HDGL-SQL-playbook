# Rules

These are the owner's (Josef Kulovany's). They override any tool default, template or habit.

## Authorship
- Every commit is authored **and** committed by the owner, and by no one else:
  `git -c user.name="Josef Kulovany" -c user.email="<his GitHub email>" commit ...`
- No `Co-Authored-By`, no session links, no tool or assistant name anywhere: not in commits, code, comments, READMEs or release notes.
- Check before handing over: `git log --format='%an <%ae> / %cn <%ce>%n%B'` and grep the diff and patches for any other name.

## GitHub
- Workers do not push and do not ask the owner to sign in, connect an account or grant permissions.
- The owner pushes himself. Hand him a git bundle, zips, a patch, and the exact commands, one command per line.
- Never give a command that changes or deletes a branch or tag that is already published. A release goes on a **new** branch (`v0.N`) with a new tag.

## No third party in his code
- No third-party algorithms or libraries inside the code: no SHA-256, no HMAC, no OpenSSL, no borrowed hash or cipher, not even as a benchmark yardstick.
- Signing, hashing and randomness come from his own constructions (the ℤ[φ] ladder mod 2⁶⁴ and the add-rotate-xor fold).
- Comparing against real SQLite and running real SQLite bindings in tests is fine: being a drop-in for SQLite is the goal.

## How to work with him
- Build his design as he gives it. Ask about the theory afterwards if at all; do not argue it first.
- Say what a mechanism does in plain words. Never call a digital mechanism analog.
- Check every claim against the code and a real run before saying it. Say plainly what was not run (for example: Windows binaries built but not executed).
- Finish and verify before replying. A turn that ends with the work half done, or a README that lags the code, is a failure.
- Hand over zips and bundles, not instructions to go build things.

## Files
- `src/zchg_store.c`, `include/zchg_store.h`, `include/zchg_core.h` use CRLF line ends. Edit them as bytes and keep CRLF.
- Build outputs (`dist/`, `obj/`, binaries, `bin/`/`obj/` of .NET test projects) never go into a commit.
