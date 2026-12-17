# Dart and Flutter working agreements

## Writing

- Avoid nominalizations. Use a direct verb to say who does what and name what they act on.
  For example, write “Validate the input” instead of “Perform input validation.”

## PRDs

- Base requirements on agreed product behavior. Keep unconfirmed assumptions in a separate
  open questions section and leave them out of the requirements and scope.
- Store PRDs in `docs/prds`. Use the structure and level of detail of comparable PRDs.
- Keep PRDs focused on what users can see and do. Describe the user problem, proposed experience,
  observable requirements, and scope.
- Keep requirements concise and self-contained. Name who acts, what they do, and what they see.
  Describe the normal flow before exceptions.
- Reuse existing product terms and interaction patterns when they fit the feature. Use the agreed
  labels for new controls and choices.

## Implementation plans

- Base steps on agreed requirements and verified behavior. Do not design workarounds for
  speculative problems. List unconfirmed assumptions in a separate open questions section,
  explain how to verify them, and keep proposed fixes out of that section.
- Store implementation plans in `docs/plans`. Use the structure and level of detail of comparable
  plans. Link the plan and its PRD to each other when both exist.
- Keep steps concise and self-contained. Name the component, what triggers it, where its inputs
  come from, and what it does. Describe the normal flow before exceptions.
- Use the agreed product labels. Name the APIs and code paths that need to change.
- Inspect comparable code paths and the applicable working agreements before drafting. Follow
  existing conventions where they fit the feature. Name the components, state owners, and helpers
  to reuse. Explain any departure the feature requires.
- For remote calls, specify the endpoint, request shape, and source of each value. Distinguish
  fields the protocol requires from fields an existing client sends. Reuse state already read by
  shared guards. Add reads or validation only when the operation requires them.
- Confirm backward compatibility requirements before planning legacy defaults, fallbacks, or
  migrations. Follow the project's versioning conventions.
- Review the full plan against the affected code paths and the PRD when one exists. Include
  verification for the normal flow and the failures the feature must handle.

## Package READMEs

- Explain the package's purpose, capabilities, and stable behavior at the level of detail used by
  comparable packages. Name specific callers only when that helps the reader.
- Include short code examples when they clarify configuration or normal use. Keep session history
  and incidental implementation details out of the README.

## Commits

- Use a short, imperative, sentence-case subject without a conventional-commit prefix or period.
- Lead with a concrete action such as `Add`, `Fix`, `Support`, `Update`, or `Migrate`.
- Name the affected product capability; include app names or versions only when they clarify the change.

## Changelogs and release notes

- Before tagging a release, review the affected app's recent changelog entries and match their format
  and level of detail. Use concise, past-tense bullets with one change per bullet, and verify each
  claim against the shipped behavior. State any minimum companion-app version separately.
- When correcting a changelog entry for a published release, use `scripts/release/extract-notes.sh`
  to extract the updated entry, then update the existing GitHub release description and verify that
  it matches the changelog.

## Shared UI

- Share a visual primitive within an app once it has two established uses; move identical widgets used
  by multiple apps into a shared package.
- Keep shared widgets focused on common presentation and interaction. Resolve action-specific policy
  in feature widgets and map feature models to shared UI inputs at the presentation boundary; sharing
  a widget does not require shared model hierarchies or state lifecycles.
- Group localization keys by the component or feature that owns their meaning.

## Model boundaries

- Keep transport models faithful to remote protocols: preserve wire names, shapes, and raw domain terminology.
- Keep transport code independent of consuming apps and their call sites. Keep endpoint-specific
  encodings with the endpoint's transport code and out of shared transport models.
- Put product-facing naming, normalization, and derived state in application models and mappers.
- Add value checks and normalization only when supported by the protocol, observed data, or an
  explicit application invariant.
- Use enums for finite protocol values and configure JSON casing with `@JsonEnum(fieldRename:)`; do not add redundant `@JsonValue` annotations or `alwaysCreate`.
- Let generated serializers encode and decode protocol enums; do not manually map JSON strings or serialize enum names.
- Require fields unless absence is meaningful and expected; nullable fields represent genuinely unknown or unavailable data.
- Do not use a nullable successful result for an invalid current state; return a value or throw the feature's typed state error.
- Model mutually exclusive product states with distinct valid data as sealed types; preserve meaningful protocol states rather than mapping them to `null`.
- Prefer full, domain-neutral names over abbreviations, and do not couple reusable value types to their first flow.

## Serialization and time

- Expose elapsed or remaining time as `Duration`, not numeric milliseconds or seconds.
- Define JSON converters in dedicated converter files, keep wire units explicit, and verify both serialization directions when changing a time type.
- Prefer `json_serializable`; use a custom converter only when generated `fromJson` and `toJson` APIs cannot express the boundary.
- Check the package's `build.yaml` before setting serializer options on a model. Rely on package
  defaults for behavior shared by its models.
- Do not suppress generated serialization APIs unless omission is required for correct behavior.
- Decode sealed JSON types by switching directly on the discriminator and delegating to the selected variant's generated `fromJson` factory.
- Use `package:time` for readable duration creation and waiting, such as `1.seconds`, `100.milliseconds`, and `duration.delay`.
- Use a focused extension when package helpers cannot preserve required precision or semantics.
- Prefer `class const Name()` primary constructors for const metadata types when supported by the project toolchain.

## Mapping and data access

- Put transport-to-application conversion in mapper files; prefer descriptive `toXyz()` extensions for self-contained conversions.
- Keep connectors focused on orchestration; put self-contained eligibility and transport-value conversion on the relevant application model or mapper extension.
- Keep gateways limited to remote-service models and transport behavior; put product policy, staging, retries, selection, and application-model mapping in callers or domain layers.
- Gateway operations must express provider-specific capability through inputs or results; move generic-input operations, such as arbitrary-URI handling, to provider-neutral layers.
- Define interfaces from consumers' minimal needs; expose provider names, protocol models, or transport types only when genuinely required.
- Let shared packages own reusable contracts and infrastructure. Keep consumer-specific domain
  concepts and policies with the consumers that own them.
- Export public contracts needed by package consumers. Keep implementation-only types private or in
  unexported libraries. Use `show` only when the export needs an intentional restriction.
- Treat malformed gateway inputs as invalid input to that gateway; reserve invalid-response errors for remote-service data.
- Define extensions on non-null receivers; handle nullable values explicitly at call sites.
- Move self-contained parameter logic into a natural extension; inline one-line helpers that provide no useful abstraction.
- Name maps by their key, for example `itemsById`.
- Stores retain resolved values, not completed futures; track only concurrent work in a separate `InFlight`-suffixed member.
- Coalesce concurrent loads through the in-flight future, clear it when settled, and propagate errors so later calls can retry.
- Do not broadly catch errors as missing data; catch only for required cleanup, then rethrow.
- Throw typed feature domain/state errors from orchestration; do not use generic argument errors for invalid external or current-state conditions.
- Keep request encoding, headers, and error handling consistent across equivalent client
  operations. Let connector errors propagate through shared route handling. Add HTTP-status
  translation or protocol metadata only when the endpoint contract requires it.
- Keep feature-specific guards at feature boundaries; do not alter shared action-helper behavior, including concurrency semantics, without a shared requirement.
- Carry forward data fetched in an earlier step when its source, freshness, and fields meet the
  next operation's requirements. Fetch again when the next operation needs updated values, an
  authoritative check, or additional fields.
- Own mutable runtime configuration at the shared connection boundary. Callers depend on connection
  operations, not on a mutable configuration object.
- Persist feature configuration through typed JSON-serializable stores. Keep file-storage mechanics in
  the store and runtime connection policy at the connection boundary.
- Give transport-client methods typed inputs; do not expose raw `Map<String, dynamic>` payloads publicly.
- Match existing feature-action APIs: succeed with `Future<void>`, throw typed feature errors for expected domain/state failures, propagate infrastructure failures, and do not add outcome enums duplicating those semantics.
- Define typed request inputs for action arguments; prefer bodies to query parameters for structured input, and use a finite input discriminator for closely related route variants instead of duplicating routes or input types.

## Diagnostics

- Define diagnostic events in the owning component's `AppLogger` extensions. Call them from
  existing processing points and failure handlers, passing the inputs, results, or errors already
  available there. Derive fields used only for logging inside the extensions, along with event
  formatting and filtering. Preserve production reads, mapping, state, control flow, retries,
  and error propagation when adding diagnostics.
- Record what each layer observed and what it produced. Use stable event names, shared operation
  names for the same route, and existing failure codes. Explicitly choose the fields each event
  records and exclude sensitive values. Leave interpretation to the reader and keep product rules
  in the code that applies them.
- Keep each event compact. For repeated reads, use existing state to recognize changes when that
  gives enough coverage. Record a snapshot even when its input or output is empty if that
  observation is needed to interpret the operation.

## State management and UI

- A sealed state's base type may expose only values valid for every variant; model differing capabilities in the hierarchy instead of using getters that throw.
- Give states value equality; every `Equatable.props` value, including nested models and collection elements, must have stable value equality.
- Include every property that can change an emitted state's consumer-visible result in its equality.
- When every state needs an initial snapshot, provide it at construction; load asynchronously from the owning lifecycle, not cubit creation.
- Let each page or feature provide its own cubit through its established builder/provider convention.
- Keep displayed feature data in feature state; avoid drilling parallel snapshots through descendants that can select feature state.
- Keep asynchronous action progress and recoverable failure in state; widgets must not catch cubit action failures or duplicate action flags.
- Follow comparable features for loading, empty states, errors, and retries. Add a separate state or
  control when the feature requires different behavior.
- Expose Cubit commands called by widgets as `void`; keep their asynchronous work and resulting state
  transitions inside the Cubit rather than returning futures to the UI.
- Keep platform UI interactions, such as native file selection, at the widget boundary. Cubits accept
  the selected input, perform feature validation and persistence, and emit recoverable typed failures.
- For a fixed set of actions, use an explicit value-equal status wrapper with named properties and
  generated `CopyWith`.
- When updating state with multiple `copyWith` calls, bind an intermediate update or the complete
  updated state to a local variable before emitting it.
- Name state variants relative to each top-level cubit's state hierarchy, following the established
  `Initial`, `Loading`, `Failed`, and `Data` convention where applicable.
- A sealed state base may provide a finite status valid for every variant; data-bearing variants override it with resolved status so widgets need not extract subtypes.
- Put capabilities derived from emitted state, such as retryability after failure, on the applicable variant; widgets consume them, while cubits expose commands rather than accepting state solely to answer them.
- When actions can race a state stream, retain the initiating snapshot revision and discard completions after a newer snapshot arrives; never overwrite current state with stale completion.
- Model transient UI effects separately from persistent state with typed events; widgets consume them at their UI boundary rather than deriving effects from transitions.
- Keep Cubit `close()` focused on resource teardown.
- Keep displayed data available until the view has finished rendering it. Before applying a
  delayed UI effect, check that its intended destination still owns the interaction.
- For a modal route requiring an existing bloc, re-expose it with `BlocProvider.value`; do not create feature cubits solely for access in a new route context.
- Extract a self-contained sheet or substantial state branch into a meaningful widget that owns local UI state and resolves context dependencies instead of receiving forwarded callbacks or blocs.
- Name extracted widgets for the UI they build rather than the state variant that supplies their data.
- Use a switch for mutually exclusive widget states and independent conditions for widgets that
  can appear together.
- Use modal-route constraints for sheet bounds and `SafeArea` for system insets; do not manually recompute viewport height or safe-area padding unless required interaction behavior cannot use them.
- Use `context.select` for narrow dependencies and `context.watch` for complete state; do not add builders solely to read bloc state.
- Resolve `context.select`, `context.watch`, and `context.read` before constructing widget subtrees; do not nest them in constructor arguments, and extract meaningful state branches when that keeps dependencies with presentation.
- Give Desktop subpages a localized title through the shared shell rather than reusing the root-page title.
- For narrow Desktop settings, use setting eyebrow, current-value title, muted explanation, optional
  detailed value, then actions. Keep the title and explanation close; separate optional details,
  feedback, and actions with larger semantic gaps.
- Do not put independent setting values in a row in narrow windows. Use setting icons only when they
  form a consistent taxonomy across the page or product.

## Dart style

- Follow the pattern used by comparable code. Keep shared APIs and behavior when they meet the
  requirement. Introduce a new pattern only to address a concrete need the existing one cannot meet.
- Use dot shorthand when the receiver type is inferred, including `.infinity` and `.all`; spell out unnamed constructors rather than using `.new(...)`.
- When dot shorthand lacks an inferred receiver, restructure to establish context rather than adding an explicit local type solely for shorthand.
- In primary constructors, use `final` field parameters only when values are used after construction; keep values used only for initialization as ordinary parameters.
- Use primary constructors to assign fields and validate inputs. Use a factory for setup that
  derives the initial state.
- Name transformation factories for the operation they perform, such as `.sorted`; reserve conversion
  names such as `.from` for resolving model properties from other inputs.
- Use private properties only when they protect an invariant or hide an implementation detail.
- Use public constructors for simple data holders. Make a constructor private only when callers
  must use a specific creation path to enforce an invariant.
- When expected error types share handling, catch untyped errors, narrow with `if (error case ...)`, and rethrow unexpected errors.
- Retry only explicitly classified transient failures; immediately preserve invalid-data and unexpected failures, and distinguish final-attempt translation from non-final retry behavior.
- Use assertions for programmer-only construction invariants. Validate inputs in the constructor
  when invalid values must be rejected in release builds. Reserve typed feature errors for failures
  during operations.
- Prefer `if-case` over `switch` when one pattern is handled and all others propagate.
- Keep collections readable: resolve meaningful setup before long collections or loops, but do not extract trivial pure expressions merely to shorten them.
- Prefer collection literals with `if` and `for` elements over building collections through mutable `.add()` calls.
- Use spread literals such as `[...source]` to copy lists. Use `UnmodifiableListView` when callers
  need a live read-only view.
- Put reusable collection operations in shared extensions on their natural receiver types.
- Keep the steps in longer methods at a consistent level of detail. Extract self-contained
  low-level work such as parsing bytes so the calling method shows the order of operations.
- Separate self-contained phases of long methods with blank lines. Keep cohesive steps together,
  such as loading and publishing a result or deriving and emitting an updated state; extract helpers
  only for meaningful operations, not parameter forwarding.
- Let scope helpers create and clean up temporary resources before passing them to callbacks; keep resource operations at callers when that clarifies sequence.
- Keep consecutive important asynchronous effects explicit at call sites; do not hide persistence inside a fetching helper.
- In async contexts, await futures instead of returning them directly.
- Prefer `await` over `.then` in async methods.
- Do not use `unawaited()`. It has no effect on Future execution or error handling.
- Do not nest an async method call inside another call; await it into a named local first.
- Keep serialization models with related package models, prefer generated serializers, and preserve serialized names unless intentionally changing the schema.
- In `build` methods, group resolved locals and separate them from the returned widget tree with a blank line.
  In short setup callbacks, keep locals with the return statement that uses them.
- Keep readable styling, text fallbacks, and simple callbacks inline in widget construction. The
  separation of resolved data from widgets does not require extracting individual widget properties.
- Define const constructors only for widgets; do not require const call sites for ordinary models, but use const where language or framework semantics require it, such as annotation metadata.
- Resolve non-trivial data transformations and asynchronous inputs before constructing models or
  records. Keep ordinary widget construction and inherent styling nested where readable.
- Order model members as declared properties, adjacent `fromJson`/`toJson` APIs, then derived members
  and methods. Place `Equatable.props` last in each class.
- Use `=>` only where comparable declarations use expression bodies, and only for simple
  redirections, one straightforward condition, or a single switch expression.
- Use conditional expressions for simple values. Prefer a switch for complex branches so each
  case is easy to scan. Use `!= null` in conditional expressions to put the fallback last.
- Use braces for `if` control flows, except an early return that fits within 40 characters.
- Keep consecutive early-return guards together. Leave a blank line after the last guard only when
  the main flow that follows is a self-contained block of at least three lines of code.
- Non-empty Dart `switch` cases end automatically; use `break` only for intentional no-op cases.
- Prefer pattern matching and guards when clearer than chained conditions for nullable, validated values.
- Prefer `var` over `final` in pattern matches.
- For conditionally included collection values, prefer an `if-case` spread over a nullable element
  followed by a separate null check.
- Avoid unsafe `!`; bind and promote nullable values with locals or patterns.
- Avoid `as`; bind and promote narrowed values with locals or patterns.
- Use `==` when it provides the required comparison. Reserve `identical` for checks that require
  object identity.
- Do not create private pass-through methods; extract private methods only for meaningful shared logic, and keep equivalent duplication in that shared method.
- Keep helpers called only from instance members as instance methods.
- Extract a meaningful asynchronous suboperation when it separates concerns such as loading data from
  coordinating cache or in-flight state.
- Action helpers may cover only genuinely uniform flows; keep distinct semantics local and require callers to provide every emitted state value rather than hiding transition defaults.
- Do not nest non-trivial transformations in other calls; keep transformations visible while reusing established helpers for shared behavior such as filtering or deduplication.
- Use typedefs for long callback signatures; use positional callback parameters unless the contract requires named parameters.
- Use positional parameters for unambiguous private method inputs; use named parameters when they clarify the call site.
- Do not create separate types solely for identical shape and behavior; keep distinct domain concepts separate even when their current fields match.
- When a UI list displays distinct widget variants, model its rows as sealed entry types, resolve them before rendering, then switch on the row type in the list builder.
- Pass each complete sealed entry subtype to its corresponding renderer widget and use a consistent
  naming pattern for those widgets.
- Name subclasses relative to their shared base; do not repeat the base type's context in every subclass name.
- Keep private and local names concise when the scope supplies the context, such as `cubit` and
  `state`; qualify cubit variables when multiple cubits coexist in the same scope. Name a transformed
  result for what the transformation produced.
- Prefer positional record results when result positions are unambiguous at the call site.
- Omit trailing commas when an invocation fits cleanly on one line.
- Order top-level types from the main abstraction to its supporting types. Place private top-level
  declarations below public ones, except that a `StatefulWidget` and its `State` class stay adjacent.
- Place getters before methods. Within each group, put public members first and order private
  methods by call flow, with helpers after their callers; the exceptions are `Equatable.props` and
  Cubit `close()`, which go last. Keep event controllers adjacent to their stream getters, separated
  from other members by blank lines.
- Remove unused public APIs rather than retaining speculative entry points.
- Put localized enum display values in named shared presentation extensions, not widget-local extensions.
- Do not add `// ignore` directives; make unambiguous fixes or ask when intent is unclear.
- Name related typed errors as a consistent family with the same concise prefix or suffix.

## Comments

- Start documentation comments with what the declaration does or represents. Describe the normal
  result before exceptions, side effects, or caller responsibilities.
- Ground comments in the inputs, actions, and guarantees of the code they describe. Document
  downstream steps where they run. When downstream behavior is part of the contract, name the
  caller responsible for it.
- Make instructions self-contained. Name who acts, what they act on, and when the action is due.
  Explain how a resource comes into scope before assigning responsibility for it.
- Document resource lifetime and cleanup on the operation that creates or returns the resource.
- Use implementation comments to explain the non-obvious fact or invariant that makes the code
  correct. Tie the explanation to the relevant values or operations and match its scope to the code
  it explains, whether one line or a longer fragment. Omit comments that repeat context the code
  already provides.
- Give comments enough context for readers to understand why they matter at that point in the code.
  Remove comments whose relevance depends on context you cannot state concisely.
- Keep comments concise. Wrap them at 100 characters and separate sentences with periods.

## Tooling and verification

- Follow established conventions when fixing issues. Verify the cause and confirm that the fix
  addresses it before keeping the change. Use speculative edits only as temporary experiments
  and revert them unless verification confirms they work.
- Use language features only when compiler, analyzer, and generators support them; do not retain experimental flags as compatibility workarounds.
- In Pub workspaces, treat per-package resolution overrides as exceptional because dependency resolution is shared; verify their effect on root workspace commands.
- Run the relevant formatter and analyzer after changes; never manually format generated Dart.
- Treat generated Dart as read-only: change sources and regenerate through the project-supported generator; never hand-edit generated output for source API changes.
- Do not add or run tests unless requested.
- Hot reload an active Flutter app after code or UI changes when available.
