# Champion Select Swap Requests PRD

## Problem

Players using Mobile during champion select have to return to the League Client
to answer a teammate's swap request. They can miss a request while choosing a
champion or loadout.

## Proposed solution

Show incoming swap requests on the Mobile champion select screen.
Players can see how each swap would change their pick order or assigned role
and accept or decline incoming requests without leaving champion select.

## Product requirements

1. Show each incoming swap request and identify the teammate who sent it.
2. For a **Pick order** swap, show the player's current pick number and the
   pick number they would receive. For a **Role** swap, show their current
   assigned role and the role they would receive.
3. Let the player tap **Accept** or **Decline** on an incoming request. Show
   progress on that request and prevent a second response while the first is
   being sent.
4. Remove a request when the player answers it, the sender cancels it, or
   it expires. Reflect accepted changes to the player's pick order or role,
   including swaps completed in the League Client. Hide the swap section when
   no requests remain.
5. If a response fails, explain the failure and let the player try again while
   the same request is still open. Never apply a response to a newer request.

## Scope

Players can view and answer incoming pick order and assigned role (lane) swap
requests during Mobile champion select. Sending, tracking, or canceling outgoing
requests and trading champions are outside the scope of this feature.

## Related documents

- [Champion select swap requests implementation plan](../plans/champion-select-swap-requests.md)
- [Champion select status](../plans/champion-select-status.md)
- [Champion select rune sets PRD](champion-select-rune-sets.md)
