# Generated League Client API PRD

## Problem

Maintainers update Remote Rift's League Client API (LCU) requests and wire models
by hand. Missed endpoint or payload changes can break matchmaking for players.

## Proposed solution

Generate the Dart client from a pinned Swagger snapshot. Have GitHub Actions
propose updates so maintainers spend less time rewriting code and can catch
compatibility issues before they affect players.

## Product requirements

1. Reproduce the client without running League from a pinned Swagger commit,
   pinned generator version, and checked-in inputs.
2. Verify that generated requests and responses match the League Client's wire
   protocol. Record upstream schema gaps and corrections in the generation inputs.
3. Keep Desktop compatible with the League Client and simulator through existing
   settings. Preserve restart recovery and existing errors.
4. Check upstream daily and on demand. Open or update one pull request with the
   new pin and diff when generated Dart changes.
5. Report generation and validation failures. Use the reviewed pin in development
   and CI until an update merges.

## Scope

Generate the League Client HTTP operations called by Remote Rift and the schemas
those operations reference. This includes gameflow, matchmaking, champion
select, rune pages, and post-game flows. The League Client defines the
contract for each selected operation.

## Related documents

- [Generated League Client API implementation plan](../plans/generated-league-client-api.md)
- [Remote Rift Simulator PRD](league-client-simulator.md)
- [Published LCU Swagger snapshot](https://github.com/KebsCS/lcu-and-riotclient-api/blob/main/lcu/swagger.json)
