// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'champion_select_state.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ChampionSelectStateCWProxy {
  ChampionSelectState championSelect(ChampionSelect championSelect);

  ChampionSelectState lockInStatus(ActionStatus lockInStatus);

  /// Creates a new instance with the provided field values.
  /// Passing `null` to a nullable field nullifies it, while `null` for a non-nullable field is ignored. To update a single field use `ChampionSelectState(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ChampionSelectState(...).copyWith(id: 12, name: "My name")
  /// ```
  ChampionSelectState call({
    ChampionSelect championSelect,
    ActionStatus lockInStatus,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfChampionSelectState.copyWith(...)` or call `instanceOfChampionSelectState.copyWith.fieldName(value)` for a single field.
class _$ChampionSelectStateCWProxyImpl implements _$ChampionSelectStateCWProxy {
  const _$ChampionSelectStateCWProxyImpl(this._value);

  final ChampionSelectState _value;

  @override
  ChampionSelectState championSelect(ChampionSelect championSelect) =>
      call(championSelect: championSelect);

  @override
  ChampionSelectState lockInStatus(ActionStatus lockInStatus) =>
      call(lockInStatus: lockInStatus);

  /// Creates a new instance with the provided field values.
  /// Passing `null` to a nullable field nullifies it, while `null` for a non-nullable field is ignored. To update a single field use `ChampionSelectState(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ChampionSelectState(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ChampionSelectState call({
    Object? championSelect = const $CopyWithPlaceholder(),
    Object? lockInStatus = const $CopyWithPlaceholder(),
  }) {
    return ChampionSelectState(
      championSelect:
          championSelect == const $CopyWithPlaceholder() ||
              championSelect == null
          ? _value.championSelect
          // ignore: cast_nullable_to_non_nullable
          : championSelect as ChampionSelect,
      lockInStatus:
          lockInStatus == const $CopyWithPlaceholder() || lockInStatus == null
          ? _value.lockInStatus
          // ignore: cast_nullable_to_non_nullable
          : lockInStatus as ActionStatus,
    );
  }
}

extension $ChampionSelectStateCopyWith on ChampionSelectState {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfChampionSelectState.copyWith(...)` or `instanceOfChampionSelectState.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ChampionSelectStateCWProxy get copyWith =>
      _$ChampionSelectStateCWProxyImpl(this);
}
