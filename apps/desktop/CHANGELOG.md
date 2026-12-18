## [0.19.3] - 2026-12-18

- Expanded diagnostic logging for incoming pick order swap requests during champion select.
- Added a Desktop-specific filename for diagnostic log exports.
- Updated local network service discovery.

## [0.19.2] - 2026-12-17

- Expanded diagnostic logging for honors received after a match.

## [0.19.1] - 2026-12-16

- Fixed an error when selecting a saved rune set from Mobile during champion select.
- Expanded diagnostic logging for incoming pick order and role swap requests.

## [0.19.0] - 2026-12-15

- Added support for responding to pick order and role swap requests from Mobile during champion select.
- Updated in-app notifications to match Mobile.

## [0.18.1] - 2026-12-14

- Updated the League Client integration.

## [0.18.0] - 2026-12-12

- Added support for showing honors received from teammates on Mobile after a match.
- Post-match screens require Mobile 0.20.0 or later.

## [0.17.1] - 2026-12-11

- Added support for honoring teammates after a match from Mobile.
- Added support for showing when both teams are banning in Mobile champion select.
- Fixed which champions appear as favorites in Mobile champion select.

## [0.16.0] - 2026-12-07

- Added support for advancing from Honor to Statistics and returning to the lobby from Mobile.
- Added diagnostic logging for both post-game actions.

## [0.15.0] - 2026-12-07

- Added support for selecting recommended rune sets from Mobile during champion select.
- Expanded diagnostic logs for champion select.

## [0.14.4] - 2026-12-01

- Kept Settings at the far right of the top bar when the Update button appears.

## [0.14.3] - 2026-12-01

- Fixed macOS updates to preserve the app bundle, including symbolic links and executable permissions.
- Kept Desktop open when the update location is unwritable.

## [0.14.2] - 2026-11-29

- Fixed the Connector API to use the configured League Client lockfile.
- Added a tooltip to the system tray icon.

## [0.14.1] - 2026-11-27

- Improved how Desktop detects whether the League Client is reachable.
- Fixed champion pick intent and lock-in availability for connected Mobile clients.
- Added League Client status queries to diagnostic logs.

## [0.14.0] - 2026-11-25

- Added diagnostic logging and log export in Settings
- Added support for showing favorite champions first in Mobile champion select

## [0.13.0] - 2026-09-27

- Added champion pick-intent selection
- Improved champion-select game-state messaging
- Improved ready-check timer synchronization

## [0.12.1] - 2026-09-26

- Added MCP server activation and auto-start controls
- Improved handling of lost League Client connections
- Fixed champion-select position serialization

## [0.12.0] - 2026-09-24

- Added the application version to screen footers
- Added post-update status notifications
- Added local MCP server integration for AI clients
- Added support for opening Riot Client from Mobile
- Added configurable League Client lockfile location

## [0.11.0] - 2026-09-13

- Added support for champion select phase
- Improved updater reliability

## [0.10.0] - 2026-08-21

- Updated the app for Flutter 3.47 and Dart 3.13

## [0.9.0] - 2026-08-12

- Added support for multiple active IPv4 networks
- Added IPv6 API listener support

## [0.8.0] - 2026-08-09

- Redesigned the desktop application interface
- Fixed reporting the API service version

## [0.7.0] - 2026-02-16

- Added support for application updates

## [0.6.4] - 2026-01-28

- Fixed missing network entitlement

## [0.6.3] - 2026-01-28

- Improved displaying connection state when game client connection becomes unstable
- Updated internal dependencies

## [0.6.2] - 2026-01-26

- Updated internal dependencies

## [0.6.1] - 2026-01-26

- Updated connector dependencies

## [0.6.0] - 2026-01-23

- Added support for automatic API address detection
- Added displaying UI states when API address is unavailable or ambiguous
- Improved tray and window behavior on Windows

## [0.5.1] - 2026-01-10

- Switched to using service registry from foundation

## [0.5.0] - 2026-01-09

- Added displaying current state of the game client connection
- Added displaying the application in the system tray
