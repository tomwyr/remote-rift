# Generated League Client API implementation plan

Implement the [Generated League Client API PRD](../prds/generated-league-client-api.md)
with `packages/lcu` as a dependency of `packages/core`. Generate the
HTTP operations used by Remote Rift and their referenced schemas from the pinned
Swagger. The Connector, game data store, and ready-check timer call generated
operations through `LcuApiClient.run` to preserve Core's typed errors.

## Phase 1 — Prove generation against the LCU contract

1. Use the [published LCU Swagger snapshot](https://github.com/KebsCS/lcu-and-riotclient-api/blob/main/lcu/swagger.json)
   as the upstream input. Pin its full commit SHA and the generator version.
   Use [swagger_parser](https://pub.dev/packages/swagger_parser/versions/2.4.0)
   with its `package:http` backend and plain serializers. Verify the adapter
   with the gameflow phase GET and champion action PATCH.
2. Select the operations by HTTP method and path. Apply the checked-in
   corrections to the selected contracts and their referenced schemas. Compare
   the generated operation metadata with the selection. Fail with the method
   and path or schema name when generation cannot include a required entry.
3. Use sanitized League Client payloads to check enum wire values, required and
   nullable fields, JSON arrays and scalars, and successful empty responses.
   Record upstream schema gaps and corrections in the generation inputs. For
   PATCH requests, support the fields the endpoint accepts and preserve omitted
   fields. Verify simulator responses against the resulting wire contract.

## Phase 2 — Integrate the client and document regeneration

1. Keep generated Dart in `packages/lcu/lib/src/` and the generation entry
   point in `packages/lcu/bin/`. Generate `lib/remote_rift_lcu.dart` as the sole
   public entry point. Declare `swagger_parser` as a development dependency. Use `just lcu-generate` with the reviewed pin by default or pass a
   candidate SHA for update checks. Generate and format into a temporary directory,
   then replace the output after success so removed operations and models leave no
   stale files. Commit the generated
   Dart and document the regeneration command in the core README.
2. Route generated requests through the connection adapter. Resolve the current
   lockfile port and Basic auth per attempt, reuse the existing loopback HTTPS
   client and five-second timeout, and preserve the one-time refresh and retry
   after a socket failure. Translate rejected requests and invalid responses to
   the existing typed errors. Preserve JSON `null` for the successful no-lobby
   response and preserve HTTP `204` for bodyless mutation responses.
3. Use generated wire types at the HTTP boundary. Let Remote Rift's callers
   choose which fields to send for each action. Keep product normalization and
   duration conversion in the application mappers or existing adapters. Update
   Core and the simulator together wherever they share replaced wire types. Import
   each package through its root export. Verify that Desktop can select the simulator lockfile and return
   to the default League Client path.

## Phase 3 — Check upstream and propose updates

1. Add `.github/workflows/update_lcu_client.yml` with a daily `08:00 UTC` schedule
   and `workflow_dispatch`. Serialize runs that share the update branch. Query the
   latest commit touching upstream `lcu/swagger.json` and exit successfully if it
   matches the reviewed pin. Fetch a changed snapshot by SHA and run the same
   generation command used locally.
2. Compare the generated Dart with the default branch before persisting the
   candidate pin. Report a successful no-op for identical output. For changed
   output, validate the affected packages and simulator. Report fetch, generation,
   and validation failures in the Actions run, including the candidate SHA when
   known.
3. Open or update one pull request from a dedicated branch with the candidate pin
   and generated Dart. Identify the old and new upstream SHAs in the PR body. Give
   write access to the publishing job and verify the repository permits Actions
   to create PRs. With `GITHUB_TOKEN`, the existing PR checks require maintainer
   approval to start. [GitHub token behavior](https://docs.github.com/en/actions/concepts/security/github_token#when-github_token-triggers-workflow-runs)

## Acceptance checks

- Regenerate twice from the reviewed pin. Both runs produce identical Dart, and
  regeneration from the checked-in inputs leaves the working tree clean.
- Format and analyze the affected Dart packages. Exercise Draft and ARAM with
  the simulator, including lobby creation, position preferences, ready check,
  champion and spell updates, and recovery after restarting on a new port.
  Confirm representative reads against the real League Client when available.
- Confirm the generated PATCH request supports accepted fields beyond those
  Remote Rift uses today and omits optional fields the caller leaves unset.
- Exercise the update workflow with the current pin, a newer snapshot with
  identical output, a changed client, and a failed generation. Confirm the
  changed client opens or updates the same PR and the default branch keeps using
  its reviewed pin until merge.
