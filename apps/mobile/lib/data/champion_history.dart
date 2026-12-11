import 'package:clock/clock.dart';
import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:remote_rift_core/remote_rift_core.dart';

part 'champion_history.g.dart';

@JsonSerializable()
class ChampionHistory({
  required List<int> pickIds,
  required List<int> banIds,
  required final Map<int, DateTime> pickedAtById,
}) extends Equatable {
  static const limitPerAction = 5;
  static const pickLifetime = Duration(days: 5);

  final List<int> pickIds = _limitedIds(pickIds);
  final List<int> banIds = _limitedIds(banIds);

  factory empty() => ChampionHistory(pickIds: [], banIds: [], pickedAtById: {});

  factory fromJson(Map<String, dynamic> json) => _$ChampionHistoryFromJson(json);

  Map<String, dynamic> toJson() => _$ChampionHistoryToJson(this);

  List<int> idsFor(ChampionAction action) {
    return switch (action) {
      .pick => pickIds,
      .ban => banIds,
    };
  }

  ChampionHistory recording(ChampionAction action, int championId) {
    switch (action) {
      case .pick:
        final ids = _limitedIds([championId, ...pickIds]);
        return ChampionHistory(
          pickIds: ids,
          banIds: banIds,
          pickedAtById: {
            for (var id in ids)
              if (_recordedPickAt(id, championId) case var pickedAt?) id: pickedAt,
          },
        );
      case .ban:
        return ChampionHistory(
          pickIds: pickIds,
          banIds: [championId, ...banIds],
          pickedAtById: pickedAtById,
        );
    }
  }

  ChampionHistory pruned(DateTime now) {
    final cutoff = now.subtract(pickLifetime);
    final recentPicksById = {
      for (var id in pickIds)
        if (_recentPickAt(id, cutoff) case var pickedAt?) id: pickedAt,
    };
    return ChampionHistory(
      pickIds: recentPicksById.keys.toList(),
      banIds: banIds,
      pickedAtById: recentPicksById,
    );
  }

  DateTime? _recordedPickAt(int id, int championId) {
    return id == championId ? clock.now().toUtc() : pickedAtById[id];
  }

  DateTime? _recentPickAt(int id, DateTime cutoff) {
    if (pickedAtById[id] case var pickedAt? when pickedAt.isAfter(cutoff)) {
      return pickedAt;
    }
    return null;
  }

  static List<int> _limitedIds(List<int> ids) {
    return ids.toSet().take(limitPerAction).toList();
  }

  @override
  List<Object?> get props => [pickIds, banIds, pickedAtById];
}
