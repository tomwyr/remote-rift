# Champion Picker History Implementation Plan

Implement the [champion picker history PRD](../prds/champion-picker-history.md) in
Remote Rift Mobile. Show **Favorites** first, then eligible non-favorites in
**Recent**, newest first, followed by the rest of the catalog. In the ban picker,
**None** appears first, followed by the first non-empty section.

## 1. Store pick and ban history locally

- Add a typed `ChampionHistory` model with separate, immutable pick and
  ban lists of champion IDs. Give the model a pure operation that returns an
  updated snapshot for a pick or ban. The model owns deduplication, newest-first
  ordering, and the limit of five IDs per list. Preferred champion selections
  use the pick list.
- Add a Mobile `ChampionHistoryStore` under `lib/data`. Follow Mobile's
  `AppSettingsStore` for opening an application support file, using generated
  JSON serialization, defaulting a missing file to empty history, and reporting
  expected storage failures as a typed error. Use `champion-history.json`
  and pass one store instance through `Dependencies.championSelectCubit`.
- Delegate caching and file operations to `JsonFileStore`. Use `load` to read
  the snapshot and `update` to apply the model's recording operation to the
  stored snapshot, following Desktop's `AppSettingsStore` update pattern.

## 2. Record selections in Champion Select

- Start history and catalog loading from the `ChampionSelectComponent` lifecycle.
  `ChampionSelectCubit` coordinates those loads and publishes the current history
  snapshot in `ChampionSelectState.Data`. Let the catalog render while history
  loads. Include the snapshot in state equality, preserve it across live session
  updates, and ignore UI updates after the cubit closes.
- After a successful `pickChampion` or `banChampion` API call,
  `ChampionSelectCubit` passes the action and champion ID to the store and
  publishes the resulting snapshot. This records the selection before lock-in,
  including a preferred champion selected during planning. Failed submissions,
  canceling the sheet, **None**, lock-in, and summoner spell actions leave
  history intact.
- Keep history persistence outside the API failure path. Complete the existing
  selection flow and dismiss the sheet promptly after API success. Let the shared
  store finish the update if the feature closes during submission, and ensure a
  delayed load cannot overwrite a newer history snapshot. If history fails to
  load, show the catalog with empty history. If recording fails, keep the last
  published history and the successful selection result.

## 3. Order and label picker rows

- Centralize promotion in the champion catalog model or its mapper. Combine
  the current action's ordered history with the existing name-filtered catalog
  and champion availability. Keep favorites in their existing order, even
  when they appear in history. Promote eligible non-favorites in history order
  and display each champion once. In `picker_list_entries.dart`, turn those
  groups into row models. Show **Champions** above regular results when they
  follow **None**, **Recent**, or **Favorites**. Omit headers for empty groups.
- Leave disabled champions in their usual catalog sections. Ignore history IDs
  absent from the catalog. Keep the existing empty search results and summoner
  spell picker ordering.
- In `picker_sheet.dart`, use the same label-and-divider header for **Recent**,
  **Favorites**, and **Champions**. Render **None** as a selectable row before the
  first header. Localize **Recent** in `apps/mobile/lib/i18n/en.i18n.yaml`.

## Verification

- Run `dart run build_runner build` from `apps/mobile` for the history serializer
  and state copy output. Run `just mobile-slang-generate` for the section label.
  Format changed handwritten Dart, analyze Mobile, and hot reload the active
  Flutter app when available.
- Verify a non-favorite preferred champion appears first under **Recent** in the
  pick sheet. Pick again before lock-in to confirm successful selections update
  the order. Verify a non-favorite ban appears under **Recent** in the ban picker
  and leaves pick order intact.
  Reopen the app and confirm both histories persist.
- Verify reselecting a champion moves its single row to the top, a sixth distinct
  selection evicts the oldest, and a recently used favorite appears once under
  **Favorites**. Search for recent and regular champions. Confirm an unavailable
  recent champion remains disabled in its usual section and returns to **Recent**
  when available again.
- Check fresh installs, failed submissions, and unavailable history storage.
  Confirm the picker falls back to the catalog and storage failures leave
  successful selections usable. Confirm **None**, lock-in, and summoner spells
  leave both histories intact.
