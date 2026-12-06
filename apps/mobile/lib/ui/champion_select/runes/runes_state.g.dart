// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'runes_state.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RunesStateCWProxy {
  RunesState session(RuneSessionSnapshot session);

  RunesState catalog(RuneCatalog catalog);

  RunesState selectRuneSetStatus(ActionStatus selectRuneSetStatus);

  /// Creates a new instance with the provided field values.
  /// Passing `null` to a nullable field nullifies it, while `null` for a non-nullable field is ignored. To update a single field use `RunesState(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// RunesState(...).copyWith(id: 12, name: "My name")
  /// ```
  RunesState call({
    RuneSessionSnapshot session,
    RuneCatalog catalog,
    ActionStatus selectRuneSetStatus,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfRunesState.copyWith(...)` or call `instanceOfRunesState.copyWith.fieldName(value)` for a single field.
class _$RunesStateCWProxyImpl implements _$RunesStateCWProxy {
  const _$RunesStateCWProxyImpl(this._value);

  final RunesState _value;

  @override
  RunesState session(RuneSessionSnapshot session) => call(session: session);

  @override
  RunesState catalog(RuneCatalog catalog) => call(catalog: catalog);

  @override
  RunesState selectRuneSetStatus(ActionStatus selectRuneSetStatus) =>
      call(selectRuneSetStatus: selectRuneSetStatus);

  /// Creates a new instance with the provided field values.
  /// Passing `null` to a nullable field nullifies it, while `null` for a non-nullable field is ignored. To update a single field use `RunesState(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// RunesState(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  RunesState call({
    Object? session = const $CopyWithPlaceholder(),
    Object? catalog = const $CopyWithPlaceholder(),
    Object? selectRuneSetStatus = const $CopyWithPlaceholder(),
  }) {
    return RunesState(
      session: session == const $CopyWithPlaceholder() || session == null
          ? _value.session
          // ignore: cast_nullable_to_non_nullable
          : session as RuneSessionSnapshot,
      catalog: catalog == const $CopyWithPlaceholder() || catalog == null
          ? _value.catalog
          // ignore: cast_nullable_to_non_nullable
          : catalog as RuneCatalog,
      selectRuneSetStatus:
          selectRuneSetStatus == const $CopyWithPlaceholder() ||
              selectRuneSetStatus == null
          ? _value.selectRuneSetStatus
          // ignore: cast_nullable_to_non_nullable
          : selectRuneSetStatus as ActionStatus,
    );
  }
}

extension $RunesStateCopyWith on RunesState {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfRunesState.copyWith(...)` or `instanceOfRunesState.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RunesStateCWProxy get copyWith => _$RunesStateCWProxyImpl(this);
}
