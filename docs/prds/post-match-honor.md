# Post-Match Honor PRD

## Problem

After a match, Mobile players can continue from Honor to Statistics, but they
have to return to the League Client to honor their teammates. If they continue
from Mobile, they miss the chance to give honor.

## Proposed solution

Extend the Mobile **Honor** screen to show eligible teammates. As in the League
Client, tapping a teammate sends them an honor immediately, with no separate
submit step. Players can use **Continue** to move on to **Statistics** without
giving any more honors.

## Product requirements

1. When Honor opens, show the eligible teammates from the match. Identify each
   teammate by their player name and champion. Do not list the player or anyone
   the League Client does not allow them to honor.
2. Show how many honors the player has left, based on the League Client's
   allowance for that match. When the player taps a teammate, send one honor
   and show progress on that teammate's entry. Prevent repeat taps or other
   actions from sending extra honors while the request is pending.
3. If the Honor screen stays open after a successful vote, mark the teammate
   as honored, prevent another vote for that teammate, and update the remaining
   count. Let the player honor another eligible teammate if they have honors
   left. **Continue** sends no additional honors and does not undo any already
   given. If the League Client advances on its own, follow it to **Statistics**.
4. If there are no eligible teammates or no honors left, explain why and keep
   **Continue** available. If eligible teammates cannot be loaded, show an
   error and let the player retry or continue without honoring.
5. If an honor cannot be confirmed, do not mark the teammate as honored. If
   Honor is still available, show an error and let the player try again if the
   teammate is still eligible, or tap **Continue**. If Honor has ended, follow
   the current post-match state without implying the unconfirmed honor was sent.

## Scope

This covers giving honor to eligible teammates from Mobile after a match.
Honoring opponents, viewing received honors or honor history, and adding a
separate Desktop or MCP voting interface are out of scope.

## Related documents

- [Post-match honor implementation plan](../plans/post-match-honor.md)
