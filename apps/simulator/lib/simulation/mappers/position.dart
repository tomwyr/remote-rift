import 'package:remote_rift_lcu/remote_rift_lcu.dart' as lcu;

extension LobbyPositionPreferencesMapper on lcu.LolLobbyLobbyPositionPreferences {
  String get assignedPosition {
    return switch (firstPreference) {
      'TOP' => 'top',
      'JUNGLE' => 'jungle',
      'BOTTOM' => 'bottom',
      'UTILITY' => 'utility',
      _ => 'middle',
    };
  }

  lcu.LolLobbyLobbyPositionPreferences normalized() {
    return lcu.LolLobbyLobbyPositionPreferences(
      firstPreference: _normalizePreference(firstPreference),
      secondPreference: _normalizePreference(secondPreference),
    );
  }
}

String _normalizePreference(String? preference) {
  final value = preference ?? '';
  return switch (value) {
    'TOP' || 'JUNGLE' || 'MIDDLE' || 'BOTTOM' || 'UTILITY' || 'FILL' || 'UNSELECTED' => value,
    '' => 'UNSELECTED',
    _ => throw FormatException('Unknown lobby position preference', value),
  };
}
