# Champion Select Rune Sets PRD

## Problem

Mobile players can pick a champion and change summoner spells during champion
select, but they still need the League Client to see or change their active
rune set. That makes it harder to finish their loadout from Mobile before
champion select ends.

## Proposed solution

Add a Runes card to Mobile champion select when rune selection is available.
The card shows the active rune set by name and opens a sheet where players can
choose a recommended build or one of their saved rune pages.

## Product requirements

1. Show which rune set is active and reflect changes made in the League Client.
2. Group choices under **Recommended** and **Saved**. Show recommendations for
   the hovered or locked-in champion and list saved rune pages by name. Keep
   saved pages available when there are no recommendations.
3. Make the current choice clear in the picker and let the player apply either
   kind of rune set in one tap.
4. Confirm which set is active after a successful change. If a change fails,
   explain the failure and let the player retry while rune selection is
   available.

## Scope

The feature covers viewing and switching rune sets during Mobile champion
select. Editing individual runes, managing permanent rune pages, and applying
recommended summoner spells are outside its scope.

## Related documents

- [Champion select rune sets implementation plan](../plans/champion-select-rune-sets.md)
- [Champion select status](../plans/champion-select-status.md)
- [Champion picker history PRD](champion-picker-history.md)
