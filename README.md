# OnDeviceMinis

A small private iOS app for on-device chat with Apple Foundation Models.
No network, no API key, no accounts, no telemetry.

- App name: Minis
- Bundle id: `com.alot1z.ondeviceminis`
- Minimum iOS: 26.0
- Build: GitHub Actions on `macos-15` with Xcode 26.2
- Artifact: `OnDeviceMinis-unsigned-ipa` (unsigned zip, `Payload/Minis.app`)

## Checks

Run the zero-upstream check before every commit:

```
python3 scripts/check_zero_upstream.py
```

## Project form

A hand-written minimal `Minis.xcodeproj` with one app target and a shared
scheme. No package manager, no third-party tools. See `AGENTS.md` for rules.
