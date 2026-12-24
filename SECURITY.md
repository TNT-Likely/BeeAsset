# Security Policy

[简体中文](SECURITY.zh-CN.md) · English

## Reporting a vulnerability

**Please do not disclose security issues in a public issue.** Email `sunxiaoyes@outlook.com` with a subject that starts with `[BeeAssets Security]`.

This is a spare-time project with no guaranteed response time, but you will get an acknowledgement as soon as possible. Fixes may credit the reporter in the release notes (say so if you prefer to stay anonymous).

Ideally a report includes: the affected platform and version, steps to reproduce, and the real-world impact. **Please do not** test on real user data, and never submit anyone else's backup files or databases.

## Scope

| In scope | Notes |
|---|---|
| App (`lib/`) | The local database or backup files being decrypted, the app lock being bypassed, the privacy mask failing, data being uploaded unintentionally |
| Quote gateway (`workers/`) | Exploitable abuse (bypassing rate limits to hammer upstreams, injection, …) |
| Website (`website/`) | XSS, open redirects, … |

Out of scope:

- Availability or accuracy of the upstream market-data sources themselves
- Issues that require an already-unlocked device with system-level access
- Purely theoretical issues with no concrete exploit

## Security design at a glance (for researchers)

- Holdings live in an on-device Drift database encrypted with SQLCipher; the key is stored in the system's secure storage (Keychain / Keystore).
- Backup files are encrypted with AES-256-GCM using a key derived on the client with PBKDF2; the password is never uploaded and cannot be recovered.
- The app has no account system and never sends holdings to any server; quote requests contain only the symbol and the asset category.
- No crash-reporting or analytics SDKs: the app does not send crash information or usage behavior to any server.
