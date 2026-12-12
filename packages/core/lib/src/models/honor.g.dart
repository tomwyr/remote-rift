// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'honor.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HonorBallot _$HonorBallotFromJson(Map<String, dynamic> json) => HonorBallot(
  gameId: (json['gameId'] as num).toInt(),
  remainingVotes: (json['remainingVotes'] as num).toInt(),
  teammates: (json['teammates'] as List<dynamic>)
      .map((e) => HonorTeammate.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$HonorBallotToJson(HonorBallot instance) =>
    <String, dynamic>{
      'gameId': instance.gameId,
      'remainingVotes': instance.remainingVotes,
      'teammates': instance.teammates.map((e) => e.toJson()).toList(),
    };

HonorTeammate _$HonorTeammateFromJson(Map<String, dynamic> json) =>
    HonorTeammate(
      recipientId: json['recipientId'] as String,
      playerName: json['playerName'] as String,
      championName: json['championName'] as String,
      honored: json['honored'] as bool,
    );

Map<String, dynamic> _$HonorTeammateToJson(HonorTeammate instance) =>
    <String, dynamic>{
      'recipientId': instance.recipientId,
      'playerName': instance.playerName,
      'championName': instance.championName,
      'honored': instance.honored,
    };

ReceivedHonors _$ReceivedHonorsFromJson(Map<String, dynamic> json) =>
    ReceivedHonors(
      gameId: (json['gameId'] as num).toInt(),
      teammates: (json['teammates'] as List<dynamic>)
          .map((e) => HonorPlayer.fromJson(e as Map<String, dynamic>))
          .toList(),
      teammateIds: (json['teammateIds'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$ReceivedHonorsToJson(ReceivedHonors instance) =>
    <String, dynamic>{
      'gameId': instance.gameId,
      'teammates': instance.teammates.map((e) => e.toJson()).toList(),
      'teammateIds': instance.teammateIds,
    };

HonorPlayer _$HonorPlayerFromJson(Map<String, dynamic> json) =>
    HonorPlayer(id: json['id'] as String, name: json['name'] as String);

Map<String, dynamic> _$HonorPlayerToJson(HonorPlayer instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};

HonorTeammateInput _$HonorTeammateInputFromJson(Map<String, dynamic> json) =>
    HonorTeammateInput(
      gameId: (json['gameId'] as num).toInt(),
      recipientId: json['recipientId'] as String,
    );

Map<String, dynamic> _$HonorTeammateInputToJson(HonorTeammateInput instance) =>
    <String, dynamic>{
      'gameId': instance.gameId,
      'recipientId': instance.recipientId,
    };
