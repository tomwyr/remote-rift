# Remote Rift Desktop

Desktop application for **Remote Rift**, an application that lets you queue for League of Legends games from your phone.

<img width="250" alt="Remote Rift Desktop connecting to the League client" src="docs/images/connecting.png" />&nbsp;&nbsp;
<img width="250" alt="Remote Rift Desktop connected to the League client" src="docs/images/connected.png" />&nbsp;&nbsp;
<img width="250" alt="Remote Rift Desktop warning that the game client cannot be reached" src="docs/images/connected-with-warning.png" />

## Overview

Remote Rift Desktop is available for Windows and macOS. It provides a thin wrapper around Remote Rift Connector, allowing the mobile application to access the League client and displaying key service information.

## Architecture

The project is implemented in Flutter, targeting Windows and macOS from a single shared codebase.

### Code structure

The project is organized into the following main layers:

- **UI** - Contains widgets paired with cubits and state classes, where applicable, to manage feature-specific state and logic.

When launched, the application starts the Remote Rift API and registers a service entry via mDNS on the local network. The application then displays a window with the UI and adds an entry to the system tray.

### Application updates

The application supports runtime updates through the `remote_rift_updater` package, which checks for newer releases on GitHub. Users are notified of available updates, which are installed upon confirmation.

For more details, refer to the [Remote Rift Updater documentation](../../packages/updater/README.md).

> [!note]
> The updater executable is automatically built and bundled with the application using the [build.dart](hook/build.dart) hook script.

### Dependencies

This section describes selected third-party packages used throughout the application:

- [bloc](https://pub.dev/packages/bloc) - State management using blocs and cubits, providing clear separation of UI and state logic with minimal boilerplate.

- [slang](https://pub.dev/packages/slang) - Localization via strongly typed code generation from YAML files, with support for advanced translation features.

## Usage

To run the application on a device:

1. Download the latest version from the [GitHub releases page](https://github.com/tomwyr/remote-rift/releases) for your operating system. Builds are available for Windows and macOS.
2. Run the downloaded application. You may need to grant permission to allow communication with devices on your local network.
3. Start the League of Legends client and wait for the connection to be established.
4. Run the Remote Rift Mobile application following the [setup instructions](../mobile/README.md#usage).

Remote Rift Desktop supports multiple active IPv4 and IPv6 network adapters automatically. Remote Rift Mobile must be on the same local network with mDNS and direct TCP connections available.

Guest Wi-Fi, client isolation, VLAN or routed-network boundaries, firewalls, and networks that block multicast can prevent automatic discovery.

> [!NOTE]
> Link-local IPv6 addresses require an interface identifier. The current Bonsoir Darwin implementation does not provide it, so Remote Rift ignores those addresses on Apple platforms. IPv4 and global IPv6 endpoints continue to work.

## AI integrations

Remote Rift Desktop can expose the local League Client connection through the Model Context Protocol (MCP). Select the **AI integrations** button in the top bar, then select **Enable** and copy the displayed configuration into an MCP-compatible AI host.

The server runs only on the computer running Remote Rift Desktop and requires the bearer token included in the copied configuration. Select **Reset AI host connection** to replace that token when needed.

See the [Remote Rift MCP documentation](../../packages/mcp/README.md) for available tools and library integration details.

## Development

To run the project locally:

1. Ensure Flutter is installed.
2. Run `flutter pub get` to install dependencies.
3. Run `dart run slang` to generate localization source files.
4. Run the application using `flutter run` or an IDE.
5. After modifying source files, restart the application or use hot reload.

To print diagnostics to the terminal, add `--dart-define=CONSOLE_DIAGNOSTICS=true` to
`flutter run` or run `just --set diagnostics true desktop-run <device>` from the repository root.
The same Just option works with `desktop-run-custom-address`. The Diagnostics setting controls
file capture independently.

### Building project

Run `flutter build windows` or `flutter build macos` to compile the application for the target platform.

### Localization

To update localized strings:

1. Edit the YAML files in `lib/i18n`.
2. Run `dart run slang` to regenerate localization code.
3. Reload the application to apply the changes.

## Related Projects

- [Remote Rift Website](../website) - A landing page showcasing the application and guiding users on getting started.
- [Remote Rift Mobile](../mobile) - A mobile application that allows interaction with the League Client remotely.
