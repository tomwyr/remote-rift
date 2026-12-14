# Remote Rift LCU

Generated HTTP client and wire models for the League Client API.

## Overview

Remote Rift LCU supports Dart applications that integrate with a running League Client. It lets applications read the client’s current state and perform actions through the League Client API.

## Usage

Pass your HTTP transport and the League Client base URL to `LcuClient`. Supply the required authentication through the transport or the `prepareRequest` callback.

```dart
import 'package:remote_rift_lcu/remote_rift_lcu.dart';

final client = LcuClient(transport, baseUrl: leagueClientUrl);
final phase = await client.getGameflowPhase();
```

## Development

### Regenerate the client

From the repository root, run `just lcu-generate` with the project's Flutter SDK on your PATH. This rebuilds `packages/lcu/lib/` from the [reviewed Swagger snapshot](tool/swagger.sha).

To add an operation, edit the [operation list](bin/src/operation_contract.dart). To correct a wire
model, edit the [schema corrections](bin/src/schema_corrections.dart). Rerun the command, review the
generated diff, and commit it with the contract changes.

### Preview an upstream snapshot

Run `just lcu-generate <full-commit-sha>` from the repository root to generate from a candidate snapshot. Review the diff in `packages/lcu/lib/`, then run `just lcu-generate` to restore the output for the reviewed pin.

To check the latest upstream snapshot on demand, run the [Update League Client API workflow](../../.github/workflows/update_lcu_client.yml) from GitHub Actions. If the generated client changes and validation passes, review the proposed update in the workflow's pull request.
