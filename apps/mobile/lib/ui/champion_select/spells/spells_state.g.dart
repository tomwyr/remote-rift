// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'spells_state.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DataCWProxy {
  Data catalog(SummonerSpellCatalog catalog);

  Data actions(SpellsActions actions);

  /// Creates a new instance with the provided field values.
  /// Passing `null` to a nullable field nullifies it, while `null` for a non-nullable field is ignored. To update a single field use `Data(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Data(...).copyWith(id: 12, name: "My name")
  /// ```
  Data call({SummonerSpellCatalog catalog, SpellsActions actions});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfData.copyWith(...)` or call `instanceOfData.copyWith.fieldName(value)` for a single field.
class _$DataCWProxyImpl implements _$DataCWProxy {
  const _$DataCWProxyImpl(this._value);

  final Data _value;

  @override
  Data catalog(SummonerSpellCatalog catalog) => call(catalog: catalog);

  @override
  Data actions(SpellsActions actions) => call(actions: actions);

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
          : catalog as SummonerSpellCatalog,
      actions: actions == const $CopyWithPlaceholder() || actions == null
          ? _value.actions
          // ignore: cast_nullable_to_non_nullable
          : actions as SpellsActions,
    );
  }
}

extension $DataCopyWith on Data {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfData.copyWith(...)` or `instanceOfData.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DataCWProxy get copyWith => _$DataCWProxyImpl(this);
}

abstract class _$SpellsActionsCWProxy {
  SpellsActions firstSpell(ActionStatus firstSpell);

  SpellsActions secondSpell(ActionStatus secondSpell);

  /// Creates a new instance with the provided field values.
  /// Passing `null` to a nullable field nullifies it, while `null` for a non-nullable field is ignored. To update a single field use `SpellsActions(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SpellsActions(...).copyWith(id: 12, name: "My name")
  /// ```
  SpellsActions call({ActionStatus firstSpell, ActionStatus secondSpell});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfSpellsActions.copyWith(...)` or call `instanceOfSpellsActions.copyWith.fieldName(value)` for a single field.
class _$SpellsActionsCWProxyImpl implements _$SpellsActionsCWProxy {
  const _$SpellsActionsCWProxyImpl(this._value);

  final SpellsActions _value;

  @override
  SpellsActions firstSpell(ActionStatus firstSpell) =>
      call(firstSpell: firstSpell);

  @override
  SpellsActions secondSpell(ActionStatus secondSpell) =>
      call(secondSpell: secondSpell);

  /// Creates a new instance with the provided field values.
  /// Passing `null` to a nullable field nullifies it, while `null` for a non-nullable field is ignored. To update a single field use `SpellsActions(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SpellsActions(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  SpellsActions call({
    Object? firstSpell = const $CopyWithPlaceholder(),
    Object? secondSpell = const $CopyWithPlaceholder(),
  }) {
    return SpellsActions(
      firstSpell:
          firstSpell == const $CopyWithPlaceholder() || firstSpell == null
          ? _value.firstSpell
          // ignore: cast_nullable_to_non_nullable
          : firstSpell as ActionStatus,
      secondSpell:
          secondSpell == const $CopyWithPlaceholder() || secondSpell == null
          ? _value.secondSpell
          // ignore: cast_nullable_to_non_nullable
          : secondSpell as ActionStatus,
    );
  }
}

extension $SpellsActionsCopyWith on SpellsActions {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfSpellsActions.copyWith(...)` or `instanceOfSpellsActions.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SpellsActionsCWProxy get copyWith => _$SpellsActionsCWProxyImpl(this);
}
