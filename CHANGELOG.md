# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.4.1] — 2026-12-05

### Fixed

- The app no longer looks open while doing nothing after the Mac sleeps or the screen
  unlocks. Sleep, a screen lock and a session switch all switch the event tap off and
  invalidate the trackpad objects without telling the app, and a switched-off tap
  delivers no events, so nothing inside it could ever notice. Both halves are rebuilt
  on the way back instead.
- A tap the system switches off on its own is put back within two seconds, and replaced
  when the system refuses to switch that one on again: the app no longer needs a
  relaunch to start working again.
- App Nap no longer throttles the engine while it sits in the background. The activity
  never keeps the Mac awake, only the app responsive.

## [1.4.0] — 2026-12-05

### Fixed

- A trackpad that disappears mid-touch — unplugged, switched off, out of range — can no
  longer wedge the engine: its contacts are dropped instead of staying counted above zero for
  the rest of the session, and the same trackpad is registered again when it comes back
  rather than being suppressed by the identifier it kept.
- The Setup window's status pill leaves *Starting…* the moment the event tap comes up,
  instead of waiting for the first release to push a change through the window.
- *Open* on the Accessibility step lands on the Accessibility list: the System Settings pane
  identifier for macOS 13 and later is tried first, because the pre-Ventura one still
  resolved and opened the top of System Settings instead.
- *Install* in the move banner survives a copy the `.pkg` installers left in place: a
  root-owned copy is replaced through the same administrator prompt the installer uses,
  instead of failing into a Finder window.
- The launch update check runs once: changing a preference no longer restarts its countdown
  or stacks a second check on top of it.

### Added

- `.app.zip` bundles for both architectures are built by `scripts/package.sh` and published
  with every release, and their checksums are part of `SHA256SUMS`.

### Changed

- CI builds and verifies one architecture at a time rather than a universal binary, which is
  the shape the app actually ships in.
- The README's install table, privacy section and version badge match what is published.

## [1.3.0] — 2026-11-21

### Added

- **Self-updater.** The app checks GitHub releases shortly after launch and every six
  hours; when a newer tag appears it downloads the matching package and applies it
  through `installer` with administrator privileges, then relaunches. The Accessibility
  grant survives the swap because the signing identity never changes. Toggle it with
  *Update automatically* in Options; the status menu's *Check for Updates…* row and the
  Setup window's *Check now* row drive the same flow. Self-updating runs only from
  /Applications — anywhere else the check hands off to the releases page.

### Changed

- Menu bar and Dock presence are fully independent: hiding both leaves the engine
  working quietly in the background — the forced reachability fallback is gone.
- Roomier bottom edge on the setup window.

## [1.2.1] — 2026-11-21

### Changed

- The app opens quietly: no permission modal or System Settings until the user clicks
  *Grant* in Setup — reverting the auto-open introduced in 1.2.0.
- The Dock icon is enabled by default alongside the menu bar mark.
- More breathing room between the footer and the window's bottom edge.

## [1.2.0] — 2026-11-21

### Added

- The permission flow opens on its own: at launch the system modal appears without a
  Grant click, and the exact Accessibility pane slides in right behind it.
- Developer links and the contact email live in the Setup window's About section, with a
  *More…* control that opens the full About panel.

### Changed

- Toggling the Dock off keeps an open window in front of the frontmost app, instead of
  reading like the app just quit.
- The window tracks its SwiftUI content, so rows that appear later (the permission guide)
  can no longer push the footer's controls out of reach.
- The `.pkg` is the recommended download: files installed by the installer carry no
  quarantine prompt, unlike a browser-downloaded `.dmg` or `.app.zip`.

## [1.1.1] — 2026-11-21

### Fixed

- The Accessibility grant survives rebuilds and updates. Builds now sign with a stable
  self-signed identity (`NDRD Local`) instead of an ad-hoc signature, whose hash changed
  on every build and silently invalidated the TCC grant while the System Settings toggle
  still looked switched on.
- Preference changes made in the Setup window reach the status item and the menu in the
  same frame; the mark and the menu no longer wait for the next poll.

## [1.1.0] — 2026-11-20

### Added

- The menu bar presence is a three-way mode — *Always*, *While a window is open*, *Never* —
  carried in the status menu as a submenu and in the Setup window as a segmented control.
  The window-open mode is kept in sync by the existing permission poll.
- A step-by-step permission guide in the Setup window, with buttons that open the exact
  *Accessibility* and *Trackpad* panes in System Settings.
- The contact email in the About panel.

### Changed

- The menu bar mark is the cursor glyph from the app icon, as a template image; a missing
  permission dims it instead of swapping in a different glyph.
- The status item is created and removed explicitly instead of toggled through
  `NSStatusItem.isVisible`, so it can never linger hidden in the overflow area.
- Options rows follow the macOS settings layout: label on the left, control on the right.

### Fixed

- A menu bar mode other than *Always* now guarantees the Dock icon stays on, and turning
  the Dock off falls back to *Always* — the app can no longer end up unreachable.

## [1.0.0] — 2026-11-20

### Added

- Menu bar app that releases a tap-drag as soon as the last trackpad contact ends.
- Event-tap based duplicate suppression, so the system's own delayed `leftMouseUp` cannot
  turn into a stray click.
- First-run window with permission status, trackpad configuration checks, and a drag test.
- Independent "Show in Menu Bar" and "Show in Dock" switches, with a guard that keeps the
  app reachable through at least one of them.
- Launch at login via `SMAppService`.
- Universal build (`arm64` + `x86_64`), per-architecture `.pkg` installers, and a universal
  `.dmg`.
- Rotating diagnostic log at `~/Library/Logs/NoDragReleaseDelay.log`.

### Notes

- Requires macOS 13 or later and Accessibility permission.
- Inactive while drag lock is enabled, by design.

[1.4.1]: https://github.com/AmirAliManzar/no-drag-release-delay/releases/tag/v1.4.1
[1.4.0]: https://github.com/AmirAliManzar/no-drag-release-delay/releases/tag/v1.4.0
[1.3.0]: https://github.com/AmirAliManzar/no-drag-release-delay/releases/tag/v1.3.0
[1.2.1]: https://github.com/AmirAliManzar/no-drag-release-delay/releases/tag/v1.2.1
[1.2.0]: https://github.com/AmirAliManzar/no-drag-release-delay/releases/tag/v1.2.0
[1.1.1]: https://github.com/AmirAliManzar/no-drag-release-delay/releases/tag/v1.1.1
[1.1.0]: https://github.com/amiralimanzar/no-drag-release-delay/releases/tag/v1.1.0
[1.0.0]: https://github.com/amiralimanzar/no-drag-release-delay/releases/tag/v1.0.0
