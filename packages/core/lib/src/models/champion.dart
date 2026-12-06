import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'champion.g.dart';

@JsonSerializable()
class Champion({
  required final String name,
}) extends Equatable {
  factory fromJson(Map<String, dynamic> json) => _$ChampionFromJson(json);

  Map<String, dynamic> toJson() => _$ChampionToJson(this);

  @override
  List<Object?> get props => [name];
}

@JsonEnum(fieldRename: .snake)
enum ChampionPosition { top, jungle, middle, bottom, support }
