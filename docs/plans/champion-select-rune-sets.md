# Champion Select Rune Sets Implementation Plan

Implement the [Champion Select Rune Sets PRD](../prds/champion-select-rune-sets.md).
Desktop reads and selects rune sets through the League Client API (LCU). Mobile
shows the active set on a **Runes** card and opens a picker on tap.

## 1. Add League Client operations

- Add typed models beside `lcu_models.dart`. Preserve LCU field names, generate
  JSON serializers, and use the existing `LcuApiClient` request helpers.
- List pages with `GET /lol-perks/v1/pages` and read the active page with
  `GET /lol-perks/v1/currentpage`. Select a saved page with
  `PUT /lol-perks/v1/currentpage`. Extend the private request helper to accept
  an integer body. For page ID `123`, send `123` as the entire JSON body.
- List recommendations with
  `GET /lol-perks/v1/recommended-pages/champion/{championId}/position/{position}/map/{mapId}`.
  Use the local player's picked or hovered champion ID and the map ID from
  `GET /lol-gameflow/v1/session`. Read the recommender's role from
  `GET /lol-perks/v1/recommended-pages-position/champion/{championId}`.
  If it returns no role, use the local player's assigned role. Skip the
  recommendation request if the champion, map, or role is unknown.
- Apply a recommendation with `POST /lol-perks/v1/pages`. Send
  `isTemporary: true`, a name using the champion and keystone, both style IDs
  (`primaryStyleId` and `subStyleId`), and the ordered `selectedPerkIds`.
  Include `runeRecommendationId` and `recommendationChampionId` so Mobile can
  mark the active recommendation. This POST activates the temporary page.
  Include `order`, `isRecommendationOverride`, or `recommendationIndex` only
  if live verification shows they are needed for activation, reuse of the
  temporary slot, or matching the active recommendation.
  [LCU Swagger](https://github.com/KebsCS/lcu-and-riotclient-api/blob/main/lcu/swagger.json#L126613-L127265)

## 2. Add connector reads and actions

- Add value-equal rune models in core and map LCU responses in mapper extensions.
  Identify a saved page by its numeric ID. Match an active recommendation by
  its recommendation ID and champion ID.
- Add a rune selection action and required availability flag to
  `ChampionSelectActionType` and `ChampionSelectActionAvailability`.
  Use the existing session mapper's local-player and remaining-time checks.
- Read the active page in `_getChampionSelectState` on each session poll.
  Send its name and selection identity through `/session/watch`. Include the
  local player's picked or hovered champion ID and assigned role so Mobile can
  detect changes. Continue publishing champion, spell, and timer updates
  when the active page read fails.
- Register `GET /champ-select/rune-sets` in `ConnectorRoutes.configureChampSelect`.
  Return permanent pages by name. Label each recommendation with its keystone
  and secondary path name, read from a perk whose style ID matches the page's
  secondary style ID. Use the keystone alone if the path name is unavailable.
  Return saved pages when recommendations are unavailable.
- Register `POST /champ-select/rune-set` beside the GET. Use `decodeBodyOrNull`
  to decode JSON with a saved or recommended discriminator. A saved pick carries
  the page ID. A recommended pick carries the recommendation ID, champion ID,
  keystone name, style IDs, and ordered perk IDs from the picker response. Return 400
  for malformed input and 204 after the connector command succeeds. Use
  Mobile's existing request and completion logging helpers.
- Run the write through `_runChampionSelectAction` to check the gameflow phase,
  local player, and action availability. Send a saved page ID directly to
  the LCU. For a recommendation, compare the submitted champion ID with the
  picked or hovered champion ID in the session the helper already fetched.
  Apply the submitted build directly and let the LCU validate the page.
  Read `GET /lol-perks/v1/currentpage` after either write. Confirm the saved
  page ID or the recommendation ID and champion before reporting success.

## 3. Add the Mobile card and picker

- Provide `RunesCubit` through `RunesScope` for the champion-select session and
  update its rune snapshot from the live session. Compose the **Runes** card when selection is
  available. Use `context.select` to read the active name for the
  `AppStatusSection` and show **Unavailable** when the name is unknown.
- Open **Choose rune set** using `AppBottomSheet` and re-expose the existing
  `RunesCubit` through `BlocProvider.value`. Map rune choices to the shared
  `PickerSheet` entries in the presentation layer. Show **Recommended** and
  **Saved** when they have choices. Mark the active choice by its saved page ID
  or by its recommendation ID and champion ID.
- Keep rune choices, load errors, and submission status in value-equal
  `RunesState` fields independent of the champion and spell pickers.
  The sheet requests choices on mount and when the player's champion or assigned
  role changes. It clears the catalog on dismissal. The cubit discards results
  from superseded requests. Show **Retry** if loading fails.
- Use a `void` cubit command and store the submission status in `RunesState`.
  Block another pick until the write finishes, even if the sheet
  closes. On success, emit a typed event if the catalog revision is still
  current so the submitting sheet can close.
  On failure, show an error and keep the sheet open so the player can tap a
  rune set to submit again. Disable picks when champion select ends.
- Add rune-specific strings under `runes` in `apps/mobile/lib/i18n/en.i18n.yaml`.

## Verification

- Run `just core-build-runner-build`, `dart run build_runner build` from
  `apps/mobile` if Mobile state output changes, and `just mobile-slang-generate`.
  Format handwritten Dart, analyze affected packages, and hot reload the
  active Flutter app when available.
- With Desktop and Mobile running, use Mobile to select a saved page and two
  recommendations. Confirm the card name and checkmark update and the two
  recommendations use the same temporary slot. Select a page in the League
  Client and confirm Mobile follows.
- Check saved pages before choosing a champion, recommendation refresh after a
  hover change, and a queue without an assigned role. Check list and write
  failures, retry, rapid taps, a selection for a previous champion, and leaving champion
  select during a write. Confirm the rune picker opens if the champion and
  spell catalog fails.
