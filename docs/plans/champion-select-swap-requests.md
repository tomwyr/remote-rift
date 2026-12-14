# Champion Select Swap Requests Implementation Plan

Implement the [Champion Select Swap Requests PRD](../prds/champion-select-swap-requests.md).
Desktop publishes incoming requests through the existing session stream. Mobile
shows what the player would exchange and lets them **Accept** or **Decline**.

## 1. Send swap responses to the League Client

- Add four POST operations to `appOperations` in
  `packages/lcu/bin/src/operation_contract.dart`. Under
  `/lol-champ-select/v1/session`, use `/pick-order-swaps/{id}/accept` and
  `/pick-order-swaps/{id}/decline` for **Pick order**, and
  `/position-swaps/{id}/accept` and `/position-swaps/{id}/decline` for **Role**.
  Each takes only the swap contract's `id` in the path, with no request body.
  Run `just lcu-generate` and review the generated methods against the
  [pinned Swagger snapshot](https://github.com/KebsCS/lcu-and-riotclient-api/blob/e8c7cf2ad885f6af82dfcad87be9afa5792dae66/lcu/swagger.json).

## 2. Publish incoming requests

- In core's `mappers/champion_select.dart`, read `pickOrderSwaps` and
  `positionSwaps` from the session already fetched by `_getChampionSelectState`.
  Keep only `.received` contracts. Exclude outgoing requests, inactive
  contracts and champion trades.
- Map each request to a value-equal sealed model. Use the collection to
  determine the swap type and pair it with the contract's `id` to identify
  the request. Identify the local player through `localPlayer` and show
  the sender as the League Client identifies them to teammates. Never expose
  internal names or account identifiers.
- For **Pick order**, store the local player's and sender's current pick
  numbers on the **Pick order** variant.
- For **Role**, call `toChampionPosition()` for each player and store both
  roles on the **Role** variant.
- Add the incoming requests to `ChampionSelect`. Include the list in `props`
  and serialize it for `/session/watch`.
  Export the public models and typed response input from core and regenerate
  serializers with `just core-build-runner-build`.

## 3. Respond through Desktop

- Register `POST /champ-select/swap-response` in
  `ConnectorRoutes.configureChampSelect`. Mobile sends the displayed request
  key and tapped decision as JSON, for example
  `{"type":"pickOrder","id":4,"decision":"accept"}`.
  Use enums for `pickOrder` or `role` and `accept` or `decline`. Decode with
  `decodeBodyOrNull`, return 400 for malformed input and 204 on success.
  Send the typed input through `RemoteRiftApiClient._post` as
  `selectRuneSet` does.
- Add `respondToSwap` to `ChampionSelectActionType` and handle it in
  `ChampionSelectActionAvailability.allows` across playable phases, including
  another player's turn. Keep the existing unavailable guard. In the connector's
  `Future<void>` command, use `_runChampionSelectAction` and match the full
  key against incoming requests mapped from the guard's fresh session.
  Throw `championSelectActionUnavailable` if absent. Dispatch the matching
  generated POST using the current contract ID and decision. Let the shared
  guard handle rejected requests and the route handler report errors.

### Record swap responses

- Add `swapResponseCompleted` to `ChampionSelectDiagnostics` in both
  `apps/mobile/lib/data/diagnostic_events.dart` and
  `packages/core/lib/src/diagnostic_events.dart`. Record the swap type and
  decision. Omit player labels, IDs and request bodies. Skip per-poll logs.
- In Mobile's `_post` callback, call `_recordConnectorOperation` through the
  new helper with `/champ-select/swap-response`, the error, the decision as
  `action` and the swap type in `details`. This preserves the existing failure
  codes and HTTP status reporting.
- In core, follow `selectRuneSet` and wrap the entire guarded command. Use
  `_recordOutcome` to record `league_client.swap.response.completed` once
  when the command succeeds or fails. Rethrow errors after logging them.

## 4. Show and answer requests on Mobile

- Follow `RunesScope` to provide a feature-local `SwapsCubit` through
  `Dependencies`. Initialize it from `ChampionSelectCubit` and update it from
  subsequent snapshots. In `_BodyContent`, place one `AppStatusSection` per
  incoming request below the timer. Show the sender, type, current and proposed
  values, **Accept** and **Decline**. Show pick numbers only inside
  incoming **Pick order** requests. Omit the section when empty.
- Track progress and recoverable errors for each request in value-equal
  cubit state. When the player taps either button, call a `void` cubit
  command. Disable both buttons for that request and show progress on the
  button the player tapped. Keep showing progress across timer ticks.
- If Desktop accepts the response, keep both buttons disabled until the
  stream removes the request. If the command fails and the same request
  remains open, show an inline error and enable both buttons again.
- Match each request by key and revision. Remove it as soon as it disappears
  from the stream. Ignore results that arrive after the request changes or
  disappears. Read each proposed exchange from the latest snapshot. Keep
  other champion select controls usable.
- Add strings under `championSelect` in `apps/mobile/lib/i18n/en.i18n.yaml`,
  reuse position display names and run `just mobile-slang-generate`.

### Alert the player to new requests and confirm their response

- In `ChampionSelectComponent._vibrateOnStateChange`, compare incoming
  request keys (type and contract ID) across the two champion select snapshots.
  If any key is new, call `vibrateMillis(100)` once. Share the existing
  pick and ban branch so simultaneous alerts produce one pulse. Keep the
  lock-in haptic in the existing `else if` branch.
- Use the first snapshot as the baseline, as `BlocTransitionListener` does
  today. Timer ticks, repeated snapshots and removals trigger no alert.
- When Desktop returns 204 for **Accept** or **Decline**, have `SwapsCubit`
  emit a typed `SwapEvent.responseCompleted` once. Follow `RunesCubit.events`
  and close the event stream with the cubit. Keep this event separate from
  row updates so a successful response can still trigger feedback if the
  session stream removes the row first.
- As in `PostGameComponent`, use an `EventsListener` in the feature scope
  to call `hapticFeedback()` once per successful response while champion
  select remains active. Both feedback helpers already check that Mobile
  is in the foreground.

## 5. Verify with the League Client simulator

- Extend `SimulatedChampionSelect.session` with teammate roles and selectable
  incoming swap scenarios. Handle the four response
  routes in `lcu_routes.dart` through `Simulator`. When the player accepts,
  update the simulated draft order or assigned positions. Clear each request
  when it resolves.
- Exercise paired turns, completed picks and both team sides. Check that the
  displayed numbers follow the simulated allied pick order.
- Accept and decline each type on Mobile. Compare the sender and proposed
  exchange with the configured scenario. Check that a later **Pick order**
  request reflects the accepted swap or retains the original numbers after
  a decline. Verify that pick numbers disappear when the last **Pick order**
  request closes, even if a **Role** request remains. Check that accepting
  a role swap updates the displayed role and declining leaves it unchanged.
  The section should disappear when the last request closes.
- Simulate the player answering elsewhere, the sender canceling and the request
  expiring. Leave champion select while Mobile sends a response. Check that
  no stale controls or errors remain and that outgoing requests and trades
  never appear.
- Tap repeatedly and confirm that Mobile sends only one response. Have the
  simulator reject a response, then try again with the connection offline.
  Check that the player can retry only while the original request remains
  open. Replace it with a new request from the same teammate and confirm
  that the earlier response does not affect it.
- With Mobile in the foreground on a device that can vibrate, introduce
  each swap type. Check for one short pulse when a request arrives, including
  when two arrive together or a pick turn starts at the same time. Check
  that an unchanged request and its removal trigger no new alert.
- Check that **Accept** and **Decline** each produce one haptic when the
  command succeeds, whether the row disappears before or after the 204.
  Check that tapping alone, a failed attempt, an answer from the League
  Client and a late result after champion select ends produce no haptic.
- Inspect diagnostics for both decisions and swap types. Expect one outcome
  per attempt on Mobile and one per command that reaches core. Check a
  rejection and an offline attempt. Confirm that only Mobile logs the offline
  attempt and neither app records player labels, IDs or request bodies.

## Open questions about the League Client

The simulator can verify how Remote Rift handles a given session. To check how
the League Client populates it, compare snapshots of
`GET /lol-champ-select/v1/session` with the client during ordinary play when
examples become available.

- **Sender and label.** Does a received contract's `cellId` identify the
  sender? Swagger lists `requestorIndex` and `initiatedByLocalPlayer` on both
  ongoing swap notifications, but does not map `requestorIndex` to `cellId`. Match
  `cellId` to `myTeam` and compare the player with the sender shown in the
  client. Check whether the client displays `playerAlias` when
  `nameVisibilityType` hides the player's name.
- **Pick numbers.** Swagger exposes `pickTurn` on both players and actions.
  Does the player's value match the displayed pick number? Compare both
  fields with the client before and after a swap, including paired turns and
  completed picks. Check where numbering starts and whether each team counts
  separately.
- **Contract IDs.** Swagger defines `id` as an integer and uses it in the
  response path. It does not specify when IDs change. Compare the type and
  `id` of successive requests from the same teammate within and across drafts.
