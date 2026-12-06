import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

import 'champion.dart';

part 'role_preference_input.g.dart';

@JsonSerializable()
class RolePreferenceInput({
  required final ChampionPosition first,
  required final ChampionPosition second,
}) extends Equatable {
  factory fromJson(Map<String, dynamic> json) => _$RolePreferenceInputFromJson(json);

  Map<String, dynamic> toJson() => _$RolePreferenceInputToJson(this);

  @override
  List<Object?> get props => [first, second];
}
