# Champion Picker History PRD

## Problem

During timed champion select, Mobile players often search or scroll for champions
they have already picked or banned in earlier matches. Finding those champions
takes time on every repeat selection.

## Proposed solution

Prioritize recently selected champions in the Mobile picker. Players can quickly
repeat a familiar pick or ban while still browsing and searching the same catalog
when they want a different champion.

## Product requirements

1. Make available recent champions easy to find when the picker opens, so a
   repeat selection can be made without entering a search.
2. Keep pick and ban histories separate. Share pick history between preferred
   champion selection and picking so either can help with the next pick.
3. Remember successful selections across matches and app restarts. Failed
   selections leave the player's history intact.
4. Keep the full catalog searchable and respect current champion availability.
   Players can use the picker normally when history is empty or unavailable.

## Scope

The feature covers preferred champion selection, picking, and banning in Mobile.
Summoner spells and cross-device history are outside its scope.

## Related documents

- [Champion picker history implementation plan](../plans/champion-picker-history.md)
