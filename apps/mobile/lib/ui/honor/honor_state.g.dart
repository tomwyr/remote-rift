// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'honor_state.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$HonorStateCWProxy {
  HonorState phase(PostGamePhase phase);

  HonorState ballot(HonorBallot? ballot);

  HonorState ballotStatus(HonorLoadStatus ballotStatus);

  HonorState receivedHonors(ReceivedHonors? receivedHonors);

  HonorState receivedHonorsStatus(HonorLoadStatus receivedHonorsStatus);

  HonorState actions(HonorActions actions);

  /// Creates a new instance with the provided field values.
  /// Passing `null` to a nullable field nullifies it, while `null` for a non-nullable field is ignored. To update a single field use `HonorState(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// HonorState(...).copyWith(id: 12, name: "My name")
  /// ```
  HonorState call({
    PostGamePhase phase,
    HonorBallot? ballot,
    HonorLoadStatus ballotStatus,
    ReceivedHonors? receivedHonors,
    HonorLoadStatus receivedHonorsStatus,
    HonorActions actions,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfHonorState.copyWith(...)` or call `instanceOfHonorState.copyWith.fieldName(value)` for a single field.
class _$HonorStateCWProxyImpl implements _$HonorStateCWProxy {
  const _$HonorStateCWProxyImpl(this._value);

  final HonorState _value;

  @override
  HonorState phase(PostGamePhase phase) => call(phase: phase);

  @override
  HonorState ballot(HonorBallot? ballot) => call(ballot: ballot);

  @override
  HonorState ballotStatus(HonorLoadStatus ballotStatus) =>
      call(ballotStatus: ballotStatus);

  @override
  HonorState receivedHonors(ReceivedHonors? receivedHonors) =>
      call(receivedHonors: receivedHonors);

  @override
  HonorState receivedHonorsStatus(HonorLoadStatus receivedHonorsStatus) =>
      call(receivedHonorsStatus: receivedHonorsStatus);

  @override
  HonorState actions(HonorActions actions) => call(actions: actions);

  /// Creates a new instance with the provided field values.
  /// Passing `null` to a nullable field nullifies it, while `null` for a non-nullable field is ignored. To update a single field use `HonorState(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// HonorState(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  HonorState call({
    Object? phase = const $CopyWithPlaceholder(),
    Object? ballot = const $CopyWithPlaceholder(),
    Object? ballotStatus = const $CopyWithPlaceholder(),
    Object? receivedHonors = const $CopyWithPlaceholder(),
    Object? receivedHonorsStatus = const $CopyWithPlaceholder(),
    Object? actions = const $CopyWithPlaceholder(),
  }) {
    return HonorState(
      phase: phase == const $CopyWithPlaceholder() || phase == null
          ? _value.phase
          // ignore: cast_nullable_to_non_nullable
          : phase as PostGamePhase,
      ballot: ballot == const $CopyWithPlaceholder()
          ? _value.ballot
          // ignore: cast_nullable_to_non_nullable
          : ballot as HonorBallot?,
      ballotStatus:
          ballotStatus == const $CopyWithPlaceholder() || ballotStatus == null
          ? _value.ballotStatus
          // ignore: cast_nullable_to_non_nullable
          : ballotStatus as HonorLoadStatus,
      receivedHonors: receivedHonors == const $CopyWithPlaceholder()
          ? _value.receivedHonors
          // ignore: cast_nullable_to_non_nullable
          : receivedHonors as ReceivedHonors?,
      receivedHonorsStatus:
          receivedHonorsStatus == const $CopyWithPlaceholder() ||
              receivedHonorsStatus == null
          ? _value.receivedHonorsStatus
          // ignore: cast_nullable_to_non_nullable
          : receivedHonorsStatus as HonorLoadStatus,
      actions: actions == const $CopyWithPlaceholder() || actions == null
          ? _value.actions
          // ignore: cast_nullable_to_non_nullable
          : actions as HonorActions,
    );
  }
}

extension $HonorStateCopyWith on HonorState {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfHonorState.copyWith(...)` or `instanceOfHonorState.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$HonorStateCWProxy get copyWith => _$HonorStateCWProxyImpl(this);
}

abstract class _$HonorActionsCWProxy {
  HonorActions vote(ActionStatus vote);

  HonorActions pendingRecipientId(String? pendingRecipientId);

  HonorActions continueFromHonor(ActionStatus continueFromHonor);

  HonorActions playAgain(ActionStatus playAgain);

  /// Creates a new instance with the provided field values.
  /// Passing `null` to a nullable field nullifies it, while `null` for a non-nullable field is ignored. To update a single field use `HonorActions(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// HonorActions(...).copyWith(id: 12, name: "My name")
  /// ```
  HonorActions call({
    ActionStatus vote,
    String? pendingRecipientId,
    ActionStatus continueFromHonor,
    ActionStatus playAgain,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfHonorActions.copyWith(...)` or call `instanceOfHonorActions.copyWith.fieldName(value)` for a single field.
class _$HonorActionsCWProxyImpl implements _$HonorActionsCWProxy {
  const _$HonorActionsCWProxyImpl(this._value);

  final HonorActions _value;

  @override
  HonorActions vote(ActionStatus vote) => call(vote: vote);

  @override
  HonorActions pendingRecipientId(String? pendingRecipientId) =>
      call(pendingRecipientId: pendingRecipientId);

  @override
  HonorActions continueFromHonor(ActionStatus continueFromHonor) =>
      call(continueFromHonor: continueFromHonor);

  @override
  HonorActions playAgain(ActionStatus playAgain) => call(playAgain: playAgain);

  /// Creates a new instance with the provided field values.
  /// Passing `null` to a nullable field nullifies it, while `null` for a non-nullable field is ignored. To update a single field use `HonorActions(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// HonorActions(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  HonorActions call({
    Object? vote = const $CopyWithPlaceholder(),
    Object? pendingRecipientId = const $CopyWithPlaceholder(),
    Object? continueFromHonor = const $CopyWithPlaceholder(),
    Object? playAgain = const $CopyWithPlaceholder(),
  }) {
    return HonorActions(
      vote: vote == const $CopyWithPlaceholder() || vote == null
          ? _value.vote
          // ignore: cast_nullable_to_non_nullable
          : vote as ActionStatus,
      pendingRecipientId: pendingRecipientId == const $CopyWithPlaceholder()
          ? _value.pendingRecipientId
          // ignore: cast_nullable_to_non_nullable
          : pendingRecipientId as String?,
      continueFromHonor:
          continueFromHonor == const $CopyWithPlaceholder() ||
              continueFromHonor == null
          ? _value.continueFromHonor
          // ignore: cast_nullable_to_non_nullable
          : continueFromHonor as ActionStatus,
      playAgain: playAgain == const $CopyWithPlaceholder() || playAgain == null
          ? _value.playAgain
          // ignore: cast_nullable_to_non_nullable
          : playAgain as ActionStatus,
    );
  }
}

extension $HonorActionsCopyWith on HonorActions {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfHonorActions.copyWith(...)` or `instanceOfHonorActions.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$HonorActionsCWProxy get copyWith => _$HonorActionsCWProxyImpl(this);
}
