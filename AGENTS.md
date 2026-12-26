# Rules for this repository

1. Own code only. Do not copy files, code, docs, or assets from any other
   project. Do not add third-party source, package managers, or vendored
   binaries.
2. Author and committer are `Alot1z <16801672+Alot1z@users.noreply.github.com>`.
   No AI footer in any commit message.
3. No assistant, tool-platform, or personal names, paths, links, or ids in
   files, paths, docs, or commit messages.
4. Docs-only commits end with `[skip ci]`.
5. Never commit secrets, tokens, keys, or profiles.
6. Never touch another repository from this project.
7. Run `python3 scripts/check_zero_upstream.py` before every commit. It must
   print a PASS line.
8. Keep files small and readable. Write plain English in docs and comments.
9. No network, no API key, no telemetry, no accounts, no signing.
10. Use the iOS 26.2 SDK and deployment target 26.0. Keep the
    `FoundationModels` import guarded so the app still compiles without it.
