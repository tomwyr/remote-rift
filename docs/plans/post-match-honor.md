# Post-Match Honor Implementation Plan

Implement the [Post-Match Honor PRD](../prds/post-match-honor.md). Mobile loads
the active Honor ballot from Desktop and sends one vote as soon as the player
taps an eligible teammate. **Continue** remains a separate action that sends no
additional votes. The existing session stream still drives the transition to
**Statistics**.

## 1. Add League Client ballot and vote operations

- Add typed transport models and generated JSON serializers in `lcu_models.dart`.
  In `LcuApiClient`, read `GET /lol-honor-v2/v1/ballot` without a body. Use the
  response's `gameId`, `eligibleAllies`, `honoredPlayers`, and `votePool.votes`.
  Read each teammate's `puuid`, `summonerName`, and `championName` from the ballot.
  Keep the raw vote count and recipient fields in the transport models.
- The [captured LCU schema][lcu-vote] lists `POST /lol-honor/v1/honor` with a
  JSON body containing `recipientPuuid` and `honorType`, and a `204` response.
  Use the recipient PUUID from the current ballot. Keep the one-tap honor type
  in the LCU transport code, not in Mobile or the connector request. This schema
  requires a body but does not mark its individual fields as required or list
  allowed honor types. Do not send a game ID or summoner ID on this LCU route.
- The installed League Client's post-game handler sends `honorType: "HEART"`
  on a tap, reads confirmed recipients from `honoredPlayers`, and subtracts
  their count from `votePool.votes`, including votes for opponents. It renders
  `eligibleAllies` directly and marks honored rows by matching recipient
  PUUIDs. Verify in a live match that the [ballot][lcu-ballot] reflects a vote
  after the write and retains honored teammates while the screen stays open.
- Keep `submitHonorBallot()` calling bodyless `POST /lol-honor/v1/ballot` for
  **Continue**. Verify that it advances after both zero votes and a partial
  ballot without adding or discarding votes. Do not call it from the per-vote
  command just to confirm a vote; it advances the post-match sequence.

## 2. Add connector reads and actions

- In `RemoteRiftConnector`, use the existing `.preEndOfGame` and `honor-vote`
  checks for ballot reads, votes, and Continue. A ballot read failure must not
  stop session updates.
- Map the ballot to a value-equal `HonorBallot` application model with the match
  ID, remaining votes, and teammate entries (recipient ID, player name, champion,
  and honored status). Start with `eligibleAllies`, never `eligibleOpponents`,
  exclude the local player, and match recorded votes by recipient PUUID. Verify
  that `eligibleAllies` excludes the local player before adding an identity read.
  If the League Client removes voted allies from that list, include the ballot's
  confirmed recipient IDs in the response for rows Mobile has already displayed.
  Retain a removed row from the same match only if its recipient ID is confirmed.
- Add `getHonorBallot()` and `honorTeammate(HonorTeammateInput)` to the connector.
  For a vote, read the current ballot after the Honor guard, check the submitted
  match ID and that the recipient is an eligible, unhonored teammate with votes
  left, and reuse that ballot to build the LCU body. Return `Future<void>` on accepted writes.
  Throw typed failures for changed ballots and ineligible votes. Do not
  automatically retry LCU writes.
- Register `GET /post-game/honor` and `POST /post-game/honor` in
  `ConnectorRoutes.configurePostGame`. Return `200` with
  `{gameId, remainingVotes, teammates: [{recipientId, playerName, championName, honored}]}`
  for the GET. If live verification shows voted rows disappear, include
  `honoredRecipientIds` for reconciling previously displayed rows. Decode the
  POST using `decodeBodyOrNull` and a typed input
  `{gameId, recipientId}` copied from that response. Return `400` for malformed
  input and `204` after an accepted vote. Let connector errors propagate through
  the existing route handling. Leave `/post-game/continue` and
  `/post-game/play-again` unchanged. Use the existing request and completion
  logging patterns without logging teammate names or IDs.
- Add the typed GET and POST to Mobile's `RemoteRiftApiClient`. Raise the
  advertised `ApiServiceConfig.version` and Mobile's `AppConfig.apiMinVersion`
  together from `0.15.0` to `0.16.0`, using the existing update-required flow for
  older Desktop services. Keep the existing session payload and routes readable
  by older Mobile clients; no separate legacy voting path is needed.

## 3. Extend the Mobile Honor screen

- Replace the inline `Honor()` branch in `GameComponent` with
  `HonorComponent.builder`, following `ChampionSelectComponent.builder` for
  feature-local provisioning. The builder provides `HonorCubit`; the Honor
  view loads the ballot on mount. Move the Continue command and its feedback
  from `GameCubit` and `GameAction` into Honor. Keep `GameCubit` responsible for
  the session stream and the parent responsible for displaying its current phase.
- Reuse `AppStatusLayout` and `GameDataBody`. Render tappable teammate rows with
  the player and champion names, the remaining count, and a visible honored
  status. A tap calls the cubit's `void honorTeammate` command directly. Show
  progress on that row and disable voting and **Continue** until that write and
  its ballot refresh settle. Refresh the ballot after an accepted vote to get
  the updated count and eligibility; never decrement based on a tap alone.
- Keep ballot data, load status, the pending recipient, Continue progress, and
  recoverable failures in value-equal `HonorState`. Discard completions from a
  disposed view or superseded ballot request. Never reopen Honor or navigate
  to Statistics based on an action response; let `/session/watch` do that.
  Keep Continue pending after success until the stream leaves Honor. If the
  request fails and Honor is still active, show a recoverable error.
- Show **Retry** when the ballot cannot load and keep **Continue** available
  during loading, failure, and empty states. Distinguish no eligible teammates
  from no votes left. On vote failure, refresh before re-enabling voting so a
  lost response cannot cause a duplicate vote. If the refreshed ballot confirms
  the recipient, show the confirmed vote; otherwise show a recoverable error
  and allow another tap only if the recipient is still eligible. If refreshing
  also fails, keep **Retry** and **Continue** available but disable voting until
  eligibility is known. Add strings under `honor` in Mobile's `en.i18n.yaml`.

## 4. Extend the simulator and verify

- Add the verified ballot GET and vote POST to `LcuRoutes` and `SimulatorRoutes`.
  Give `Simulator` a fresh ballot with at least two eligible teammates and two
  votes on entering Honor. Record one vote per recipient, expose the updated
  ballot, and mirror the observed phase behavior. Keep the existing bodyless
  ballot submission advancing to Statistics from zero or partial votes.
- Run `just core-build-runner-build` and `just mobile-slang-generate`. Format
  handwritten Dart, analyze affected packages, and hot reload the active
  Flutter app when available.
- With Desktop and Mobile connected to the simulator, tap one teammate and
  confirm the row and remaining count update without a second submit step.
  Honor another teammate, confirm duplicate taps do not spend another vote,
  and check **Continue** with no votes cast and after a partial ballot. Repeat
  the normal flow against the League Client to verify the wire behavior.
- Check empty eligibility, an exhausted vote pool, load failure and **Retry**,
  write failure, a lost vote response, and the League Client leaving Honor
  during a request. Confirm no request for a previous match can honor a player
  in a new match. Verify that a `0.15.0` service shows Mobile's update-required
  state and that **Play Again** still works from **Statistics**.

[lcu-ballot]: https://github.com/KebsCS/lcu-and-riotclient-api/blob/main/lcu/swagger.json#L35289-L35385
[lcu-vote]: https://github.com/KebsCS/lcu-and-riotclient-api/blob/main/lcu/swagger.json#L116520-L116573
