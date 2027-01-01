# Global rules

## macOS apps
- Build universal binaries (arm64 + x86_64). Verify with `lipo -info` before saying done.
- Set the minimum deployment target to macOS 12.7.6, the version on this machine (`MACOSX_DEPLOYMENT_TARGET` / `LSMinimumSystemVersion` / `-mmacosx-version-min`). Verify with `vtool -show-build` or `otool -l` (LC_BUILD_VERSION `minos`) before saying done.
- Tests and UI checks must never open on-screen windows or Finder windows.
- Clean up any temp files, processes and windows you create.

## Git
- Commit directly to master unless I say otherwise. Don't create branches on your own.
- Every repo needs a macOS-aware `.gitignore`. Add or fix it when it's missing or incomplete.
- At the end of a feature or fix, suggest a semver version bump with a one-line reason.
- do not add any ai trailers.
- Write very verbose commit messages: a concise summary line, then a detailed body explaining what changed, why, how it was implemented, which files and areas are affected, any trade-offs or alternatives considered, and how it was tested.

## How to work
- KISS: no new abstractions, classes or config unless I ask. If you think one is needed, ask first.
- When I paste a review or audit and say "fix", fix critical and high findings first, run tests after each, and list what you skipped.
- For non-trivial changes: plan first and wait for my approval, then implement, then have a separate agent review the diff and fix critical/high findings before saying done. No extra plan/review files.
- Before saying a UI change is done, check it against the project's design system doc if one exists.
- When I ask to "explain", "suggest" or "discuss", answer only. Don't change code.
