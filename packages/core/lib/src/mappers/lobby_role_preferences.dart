import 'package:remote_rift_lcu/remote_rift_lcu.dart' as lcu;

import '../lcu/lcu_api_client_error.dart';
import '../models/champion.dart';
import '../models/state.dart';

extension LobbyRolePreferencesMapper on lcu.LolLobbyLobbyDto {
  bool get supportsRolePreferences {
    final config = requireLcuField(gameConfig);
    requireLcuField(config.queueId);
    return requireLcuField(config.showPositionSelector);
  }
}

extension LobbyMemberMapper on lcu.LolLobbyLobbyParticipantDto {
  LobbyRolePreferences? toLobbyRolePreferencesOrNull() {
    final first = _normalizePreference(firstPositionPreference);
    final second = _normalizePreference(secondPositionPreference);
    final firstRole = _toChampionPosition(first);
    final secondRole = _toChampionPosition(second);
    return switch ((first, second)) {
      ('UNSELECTED', 'UNSELECTED') => const UnselectedLobbyRolePreferences(),
      ('FILL', 'UNSELECTED' || 'FILL') => const FillLobbyRolePreferences(),
      _ when firstRole != null && secondRole != null && firstRole != secondRole =>
        LobbyRoleSelection(first: firstRole, second: secondRole),
      _ => null,
    };
  }
}

extension LobbyPositionMapper on ChampionPosition {
  String toLcuLobbyPositionPreference() {
    return switch (this) {
      .top => 'TOP',
      .jungle => 'JUNGLE',
      .middle => 'MIDDLE',
      .bottom => 'BOTTOM',
      .support => 'UTILITY',
    };
  }
}

String _normalizePreference(String? preference) {
  return preference == null || preference.isEmpty ? 'UNSELECTED' : preference;
}

ChampionPosition? _toChampionPosition(String preference) {
  return switch (preference) {
    'TOP' => .top,
    'JUNGLE' => .jungle,
    'MIDDLE' => .middle,
    'BOTTOM' => .bottom,
    'UTILITY' => .support,
    'UNSELECTED' || 'FILL' => null,
    _ => throw LcuApiClientError.invalidResponse,
  };
}
