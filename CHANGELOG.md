# Changelog

All notable changes to this package. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the package uses [semantic versioning](https://semver.org/) (pre-1.0: a minor bump may break the API). Each version is a git tag (`vX.Y.Z`) with a GitHub release.

## [0.2.0] - 2026-12-30
### Changed
- `StreamRecoveryController` no longer opens healthy streams again every 5 minutes: without an offline cache Firestore bills the whole result each time. A stream that failed is opened again once after 5 minutes. **When upgrading:** a stream whose query is built on the clock (`DateTime.now()`, today, this week) must pass `heartbeatInterval` to keep following it.
### Added
- `PageState.remove(id)`: takes a deleted item out for good. Setting `items` brought an item of a frozen older page back at the next emission.
### Fixed
- `PageState` (`firstPageOnly`): an empty older page ends the list; every new item made it fetch again.
- `PageState.fetchMore` reports a failed fetch through `SignalsKitLog` instead of throwing into the scroll listener.

## [0.1.1] - 2026-11-25
### Changed
- App-neutral wording in the README.

## [0.1.0] - 2026-11-25
### Added
- `LoadPhase`, `PendingActions` / `ActionPhase`, `StreamRecoveryController`, `PageState<T>` and the future-signal guards.

[0.2.0]: https://github.com/arnoutvandervorst/signals_kit/releases/tag/v0.2.0
[0.1.1]: https://github.com/arnoutvandervorst/signals_kit/releases/tag/v0.1.1
[0.1.0]: https://github.com/arnoutvandervorst/signals_kit/releases/tag/v0.1.0
