import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

import 'champion.dart';

part 'swap.g.dart';

enum SwapType { pickOrder, role }

enum SwapDecision { accept, decline }

typedef SwapKey = (SwapType, int);

sealed class SwapRequest({
  required final int id,
  required final String sender,
}) extends Equatable {
  SwapType get type;
  SwapKey get swapKey => (type, id);

  factory fromJson(Map<String, dynamic> json) => switch (json['type']) {
    'pickOrder' => PickOrderSwap.fromJson(json),
    'role' => RoleSwap.fromJson(json),
    _ => throw const FormatException('Unknown swap type'),
  };

  Map<String, dynamic> toJson();
}

@JsonSerializable()
class PickOrderSwap({
  required super.id,
  required super.sender,
  required final int current,
  required final int proposed,
}) extends SwapRequest {
  @override
  @JsonKey(includeToJson: true)
  final SwapType type = .pickOrder;

  factory fromJson(Map<String, dynamic> json) => _$PickOrderSwapFromJson(json);

  @override
  Map<String, dynamic> toJson() => _$PickOrderSwapToJson(this);

  @override
  List<Object?> get props => [id, sender, current, proposed];
}

@JsonSerializable()
class RoleSwap({
  required super.id,
  required super.sender,
  required final ChampionPosition current,
  required final ChampionPosition proposed,
}) extends SwapRequest {
  @override
  @JsonKey(includeToJson: true)
  final SwapType type = .role;

  factory fromJson(Map<String, dynamic> json) => _$RoleSwapFromJson(json);

  @override
  Map<String, dynamic> toJson() => _$RoleSwapToJson(this);

  @override
  List<Object?> get props => [id, sender, current, proposed];
}

@JsonSerializable()
class SwapResponseInput({
  required final SwapType type,
  required final int id,
  required final SwapDecision decision,
}) {
  factory fromJson(Map<String, dynamic> json) => _$SwapResponseInputFromJson(json);

  Map<String, dynamic> toJson() => _$SwapResponseInputToJson(this);
}
