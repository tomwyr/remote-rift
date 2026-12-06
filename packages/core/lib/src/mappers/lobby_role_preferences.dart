import '../lcu/lcu_models.dart' as lcu;
import '../models/champion.dart';
import '../models/state.dart';

extension LobbyPositionPreferencesMapper on lcu.LobbyPositionPreferences {
  LobbyRolePreferences? toLobbyRolePreferencesOrNull() {
    return (firstPreference, secondPreference).toLobbyRolePreferencesOrNull();
  }
}

extension LobbyMemberMapper on lcu.LobbyMember {
  LobbyRolePreferences? toLobbyRolePreferencesOrNull() {
    return (firstPositionPreference, secondPositionPreference).toLobbyRolePreferencesOrNull();
  }
}

extension on (lcu.LobbyPositionPreference, lcu.LobbyPositionPreference) {
  LobbyRolePreferences? toLobbyRolePreferencesOrNull() {
    return switch (this) {
      (.unselected, .unselected) => const UnselectedLobbyRolePreferences(),
      (.fill, .unselected) || (.fill, .fill) => const FillLobbyRolePreferences(),
      (var first, var second) => _toLobbyRoleSelectionOrNull(first, second),
    };
  }
}

extension LobbyPositionPreferenceMapper on lcu.LobbyPositionPreference {
  ChampionPosition? toChampionPositionOrNull() {
    return switch (this) {
      .top => .top,
      .jungle => .jungle,
      .middle => .middle,
      .bottom => .bottom,
      .utility => .support,
      .unselected || .fill => null,
    };
  }
}

extension LobbyPositionMapper on ChampionPosition {
  lcu.LobbyPositionPreference toLcuLobbyPositionPreference() {
    return switch (this) {
      .top => .top,
      .jungle => .jungle,
      .middle => .middle,
      .bottom => .bottom,
      .support => .utility,
    };
  }
}

LobbyRoleSelection? _toLobbyRoleSelectionOrNull(
  lcu.LobbyPositionPreference first,
  lcu.LobbyPositionPreference second,
) {
  final firstRole = first.toChampionPositionOrNull();
  final secondRole = second.toChampionPositionOrNull();
  if (firstRole == null || secondRole == null || firstRole == secondRole) return null;

  return LobbyRoleSelection(first: firstRole, second: secondRole);
}
