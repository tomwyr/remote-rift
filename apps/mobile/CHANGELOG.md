## [0.21.4] - 2026-12-18

- Added a Mobile-specific filename for diagnostic log exports.
- Updated local network service discovery.
- Requires Desktop 0.19.0 or later.

## [0.21.3] - 2026-12-17

- Fixed received honors on the Honor and Statistics screens.
- Removed the Favorites section from the champion ban picker.
- Added a confirmation after sharing diagnostic logs.
- Expanded diagnostic logging for received honors.
- Added diagnostic logging for Desktop discovery.
- Requires Desktop 0.19.0 or later.

## [0.21.2] - 2026-12-16

- Expanded diagnostic logging for incoming pick order and role swap requests during champion select.
- Requires Desktop 0.19.0 or later.

## [0.21.1] - 2026-12-15

- Rebuilt the Android app with Flutter 3.47.7 to verify ready-check vibration.
- Requires Desktop 0.19.0 or later.

## [0.21.0] - 2026-12-15

- Added incoming pick order and role swap requests to champion select so you can review each change and accept or decline it.
- Requires Desktop 0.19.0 or later.

## [0.20.2] - 2026-12-14

- Updated the shared League Client integration.
- Requires Desktop 0.18.0 or later.

## [0.20.1] - 2026-12-13

- Added haptic ticks in the final five seconds of a ready check and when you needed to act in champion select.
- Added a vibration when the Pick Intent phase began.
- Fixed uneven timing in the champion-select countdown.
- Dimmed the connection icon when the connection was unavailable.
- Showed a dash when no rune set was selected.
- Requires Desktop 0.18.0 or later.

## [0.20.0] - 2026-12-12

- Added received honors to the Honor and Statistics screens so you can see which teammates honored you.
- Added haptic feedback when an honor was confirmed or received.
- Added animated hearts for honors given, received, and left to give.
- Clarified the prompt to declare your pick intent during champion select.
- Requires Desktop 0.18.0 or later.

## [0.19.0] - 2026-12-11

- Added teammate honors after a match. The app automatically opens Statistics after the last vote.
- Added a champion select status for when both teams are banning.
- Kept the champion picker steady while it loads.
- Limited recent champion picks to the last five days.
- Requires Desktop 0.17.1 or later.

## [0.18.0] - 2026-12-07

- Added Honor and Statistics screens after a match. Tap Continue to reach Statistics,
  then Play Again to return to the lobby.
- Requires Desktop 0.16.0 or later.

## [0.17.0] - 2026-12-07

- Added rune set selection in champion select, including recommendations for your champion.
- Improved search and grouping in champion select pickers.
- Moved the connection status below the app title.
- Fixed requests that load champion select options from Desktop.

## [0.16.5] - 2026-11-29

- Added recently picked and banned champions to the champion picker.
- Refined champion picker search, the None option, and lock-in feedback.
- Moved the connection indicator next to Settings.

## [0.16.4] - 2026-11-28

- Added a Privacy policy link under About in Settings.
- Added the iOS export compliance declaration.

## [0.16.3] - 2026-11-27

- Fixed champion-select prompts so the app waits until planning ends to prompt for a pick or ban.
- Fixed the lock-in button for bans where no champion is selected.

## [0.16.2] - 2026-11-25

- Mobile releases now go to the Google Play Internal testing track for Android testers.

## [0.16.1] - 2026-11-25

- Updated iOS builds to use the iOS 27 SDK
- Changed automated Google Play beta uploads to create drafts
- Updated the Android APK signing key. Uninstall the previous GitHub APK before installing this version.

## [0.16.0] - 2026-11-25

- Added diagnostic logging and log sharing in Settings
- Added release builds for Google Play beta and TestFlight

## [0.15.1] - 2026-09-28

- Improved status layout spacing
- Modernized iOS build configuration
- Champion pick and ban lists now show favorite champions before the remaining catalog entries

## [0.15.0] - 2026-09-27

- Added champion pick-intent selection
- Improved champion-select status, bans, and layout
- Improved ready-check timer synchronization

## [0.14.1] - 2026-09-26

- Refined haptic feedback for game and champion-select state changes
- Improved handling of lost client connections and game-client launches
- Fixed displaying the assigned champion-select position

## [0.14.0] - 2026-09-24

- Added the application version to screen footers
- Added support for opening Riot Client from Mobile

## [0.13.0] - 2026-09-13

- Added support for champion select phase

## [0.12.0] - 2026-08-21

- Updated the app for Flutter 3.47 and Dart 3.13

## [0.11.0] - 2026-08-12

- Improved desktop service discovery across multiple active IPv4 networks
- Added IPv6 service discovery and connection support

## [0.10.0] - 2026-08-09

- Redesigned the mobile application interface

## [0.9.0] - 2026-02-16

- Added check for connector API version compatibility
- Disabled vibration when application is not in foreground

## [0.8.1] - 2026-01-28

- Improved displaying loading state while lobby is being created
- Added detection of lost desktop application connections

## [0.8.0] - 2026-01-28

- Added support for game queue selection
- Improved displaying connection state when game client connection becomes unstable
- Extended loading state duration after user actions until state changes
- Updated internal dependencies

## [0.7.0] - 2026-01-26

- Added displaying time left to answer pending games
- Added displaying active game mode

## [0.6.1] - 2026-01-10

- Switched to using service registry from foundation

## [0.6.0] - 2026-01-09

- Added automatic detection of the API address
- Added vibration on game state changes

## [0.5.1] - 2025-12-15

- Fixed endless connecting state being displayed when the connector isn’t running

## [0.5.0] - 2025-12-15

- Added logic for connecting to the connector service
- Added support for queueing into ranked games
