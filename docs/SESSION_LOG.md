# Session Log

---

## Session Log: 2026-10-29 - hover-selects-window

**Project**: alt-tab-macos (`/Users/timmetz/Developer/Projects/Personal/alt-tab-macos`)
**Session ID**: de55dcbb-f5d0-438e-83c2-70e4f7ccb989
**Account**: personal
**Started / saved**: 2026-10-29T14:05:59+0700 / 2026-10-29T14:11:44+0700

### Summary
Tim wanted pointing at a tile in the switcher to select it, so releasing the shortcut switches to that app without a click. AltTab already has this as the "Select windows on mouse hover" setting (`mouseHoverEnabled`, off by default). The session turned it on in the installed fork, restarted AltTab, and made it the fork's default. Tim confirmed it works.

### Decisions
- Use the existing `mouseHoverEnabled` setting instead of new code, since `Windows.updateSelectedAndHoveredWindowIndex` already moves the selection on hover when it is on.
- Make it the fork's default in `Preferences.swift`, so a fresh install of the fork starts with it on.

### Files changed
- `src/preferences/Preferences.swift` - `mouseHoverEnabled` defaults to `true` (commit `0a104d8b` on `group-by-screen`)
- `docs/SESSION_LOG.md`, `docs/logs/index.jsonl` - created with this entry

### Referenced
- `src/switcher/state/Windows.swift` - `updateSelectedAndHoveredWindowIndex`, where hover updates the selection only when `mouseHoverEnabled` is on
- `src/preferences/settings-window/tabs/controls/AdditionalControlsSheet.swift` - the settings switch for the preference
- `defaults` domain `nl.timmetz.alt-tab-macos` - `mouseHoverEnabled` set to `true` for the installed `/Applications/AltTab.app`

### Open items
- [ ] Push `group-by-screen` when Tim wants it on the remote

### Continuation prompt
Read `docs/SESSION_LOG.md`, section "## Session Log: 2026-10-29 - hover-selects-window" (Session ID de55dcbb-f5d0-438e-83c2-70e4f7ccb989). Context: the fork now selects a tile on mouse hover by default. Continue with: whatever fork tweak Tim asks for next. Paths: `src/preferences/Preferences.swift`, `src/switcher/state/Windows.swift`.

---

## Session Log: 2026-11-18 - login-permission-fix-upstream-merge

**Project**: alt-tab-macos (`/Users/timmetz/Developer/Projects/Personal/alt-tab-macos`)
**Session ID**: 1bb07dcf-6b48-4be9-9c84-81c5c7af28ea
**Account**: personal
**Started / saved**: 2026-11-18T15:09:51+0700 / 2026-11-18T16:29:40+0700

### Summary
Tim reported that Codex was missing from the switcher and that AltTab asked for permissions after every restart although they were granted. Both came from one login event: `tccd` ran out of file descriptors for five seconds, answered "denied" for Accessibility, AltTab restarted itself into the same window, and the new process kept window tracking in "global permission failure" for the whole session. The session fixed both in code, moved signing to the Apple Development certificate (the self-signed one expired on Nov 14), merged 47 upstream commits, installed the result as 11.10.2, and pushed `group-by-screen` to the fork.

### Decisions
- Read the Accessibility grant from tccd (`AccessibilityPermission.isGrantedNow`) in `AxObserverRegistry`, never from `AXIsProcessTrusted`, whose in-process cache can stay false for the life of a process launched during a denial.
- Act on an Accessibility denial only after it has lasted six seconds (`PermissionDenialConfirmation`), so a tccd blip causes no restart and no permissions window; a real revocation takes six seconds to register.
- Sign with "Apple Development: Tim Metz (VY6F26DN68)": its designated requirement names the certificate subject, so TCC grants survive rebuilds and the yearly renewal. Confirmed by the second install today, which needed no new grant.
- Merge upstream `origin/master` (through 950c1a4e) into the fork, since it is mostly bug fixes and merged with one conflict.
- Give the fork's four UI strings English text in all 21 language catalogs, because upstream's build now fails on a string missing from any language.

### Files changed
- `src/macos/PermissionDenialConfirmation.swift`, `PermissionDenialConfirmationTests.swift`, `PermissionDenialConfirmationSpecs.md` - new pure policy for confirming a denial, with tests and spec
- `src/macos/SystemPermissions.swift` - denial confirmation before restart or permissions window; `isGrantedNow()`; merged into upstream's `PermissionStartup` structure
- `src/window-tracking/AxObserverRegistry.swift` - global-failure escalation and recovery tick read the grant from tccd
- `alt-tab-macos.xcodeproj/project.pbxproj` - the new source and test files
- `resources/l10n/Localizable.strings`, `resources/l10n/*.lproj/Localizable.strings` - the fork's four strings
- `config/local.xcconfig` (gitignored) - `CODE_SIGN_IDENTITY` is the Apple Development certificate, `CURRENT_PROJECT_VERSION` 11.10.2
- `/Applications/AltTab.app` - replaced with the merged Release build; previous app kept at `DerivedData/AltTab-previous.app`
- System Settings - Tim removed and re-added AltTab under Accessibility and Screen & System Audio Recording for the new signature
- Commits `3590f260` (fix) and `96ef03ca` (merge), pushed to `fork/group-by-screen`

### Referenced
- `/usr/bin/log show` for `tccd` and `AltTab` around 12:38:40 to 12:39:10 on 2026-11-18 - the evidence: `Too many open files`, `SecStaticCodeCreateWithPath ... 100024`, `authValue` 2 then 0 then 2 (zsh has a `log` builtin, so the full path is needed)
- `AltTab --list`, `--detailed-list` - the running app's window list; `--qa-state` and `--qa-telemetry` exist only in Debug builds since the merge, and in Release they start a second app instance
- `src/startup/StartupRecovery.swift`, `src/macos/PermissionStartup` - upstream's new restart budget and startup latch, which the fix now sits inside
- `scripts/codesign/generate_selfsigned_certificate.sh` - makes a certificate with openssl's default 30-day validity
- `scripts/l10n/validate_localizations.py`, `scripts/l10n/extract_l10n_strings.sh` - the build-time catalog check and how to regenerate the source catalog
- `~/Library/LaunchAgents/nl.timmetz.alt-tab-macos.plist` - the login item; it sets no log path

### Open items
- [ ] After the next restart: no permissions window, and Codex in the switcher without relaunching AltTab. The login fix is proven by unit tests only until then.
- [ ] Confirm in Settings that upstream's Pro trial and reminder screens do not appear in the fork.
- [ ] Optional: report the stale `AXIsProcessTrusted` bug upstream (`lwouis/alt-tab-macos`); Tim sends it.
- [ ] Optional: give the launch agent a log path and `--logs=info`.
- [ ] Optional: delete the old remote branch `fork/feat/group-by-screen`, which holds an earlier copy of two commits already on `group-by-screen`.

### Continuation prompt
Read `docs/SESSION_LOG.md`, section "## Session Log: 2026-11-18 - login-permission-fix-upstream-merge" (Session ID 1bb07dcf-6b48-4be9-9c84-81c5c7af28ea). Context: the fork tolerates a brief false Accessibility denial at login, is merged with upstream 11.10.2, and is signed with the Apple Development certificate. Continue with: checking the first login after a restart, or the next fork tweak Tim asks for. Paths: `src/macos/SystemPermissions.swift`, `src/window-tracking/AxObserverRegistry.swift`, `config/local.xcconfig`.

<!-- END_OF_SESSION_LOG -->
