// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'champions_state.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DataCWProxy {
  Data catalog(ChampionCatalog catalog);

  Data actions(ChampionsActions actions);

  /// Creates a new instance with the provided field values.
  /// Passing `null` to a nullable field nullifies it, while `null` for a non-nullable field is ignored. To update a single field use `Data(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Data(...).copyWith(id: 12, name: "My name")
  /// ```
  Data call({ChampionCatalog catalog, ChampionsActions actions});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfData.copyWith(...)` or call `instanceOfData.copyWith.fieldName(value)` for a single field.
class _$DataCWProxyImpl implements _$DataCWProxy {
  const _$DataCWProxyImpl(this._value);

  final Data _value;

  @override
  Data catalog(ChampionCatalog catalog) => call(catalog: catalog);

  @override
  Data actions(ChampionsActions actions) => call(actions: actions);

  /// Creates a new instance with the provided field values.
  /// Passing `null` to a nullable field nullifies it, while `null` for a non-nullable field is ignored. To update a single field use `Data(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Data(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Data call({
    Object? catalog = const $CopyWithPlaceholder(),
    Object? actions = const $CopyWithPlaceholder(),
  }) {
    return Data(
      catalog: catalog == const $CopyWithPlaceholder() || catalog == null
          ? _value.catalog
          // ignore: cast_nullable_to_non_nullable
          : catalog as ChampionCatalog,
      actions: actions == const $CopyWithPlaceholder() || actions == null
          ? _value.actions
          // ignore: cast_nullable_to_non_nullable
          : actions as ChampionsActions,
    );
  }
}

extension $DataCopyWith on Data {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfData.copyWith(...)` or `instanceOfData.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DataCWProxy get copyWith => _$DataCWProxyImpl(this);
}

abstract class _$ChampionsActionsCWProxy {
  ChampionsActions pickChampion(ActionStatus pickChampion);

  ChampionsActions banChampion(ActionStatus banChampion);

  /// Creates a new instance with the provided field values.
  /// Passing `null` to a nullable field nullifies it, while `null` for a non-nullable field is ignored. To update a single field use `ChampionsActions(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ChampionsActions(...).copyWith(id: 12, name: "My name")
  /// ```
  ChampionsActions call({ActionStatus pickChampion, ActionStatus banChampion});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfChampionsActions.copyWith(...)` or call `instanceOfChampionsActions.copyWith.fieldName(value)` for a single field.
class _$ChampionsActionsCWProxyImpl implements _$ChampionsActionsCWProxy {
  const _$ChampionsActionsCWProxyImpl(this._value);

  final ChampionsActions _value;

  @override
  ChampionsActions pickChampion(ActionStatus pickChampion) =>
      call(pickChampion: pickChampion);

  @override
  ChampionsActions banChampion(ActionStatus banChampion) =>
      call(banChampion: banChampion);

  /// Creates a new instance with the provided field values.
  /// Passing `null` to a nullable field nullifies it, while `null` for a non-nullable field is ignored. To update a single field use `ChampionsActions(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ChampionsActions(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ChampionsActions call({
    Object? pickChampion = const $CopyWithPlaceholder(),
    Object? banChampion = const $CopyWithPlaceholder(),
  }) {
    return ChampionsActions(
      pickChampion:
          pickChampion == const $CopyWithPlaceholder() || pickChampion == null
          ? _value.pickChampion
          // ignore: cast_nullable_to_non_nullable
          : pickChampion as ActionStatus,
      banChampion:
          banChampion == const $CopyWithPlaceholder() || banChampion == null
          ? _value.banChampion
          // ignore: cast_nullable_to_non_nullable
          : banChampion as ActionStatus,
    );
  }
}

extension $ChampionsActionsCopyWith on ChampionsActions {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfChampionsActions.copyWith(...)` or `instanceOfChampionsActions.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ChampionsActionsCWProxy get copyWith => _$ChampionsActionsCWProxyImpl(this);
}
