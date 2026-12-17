import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:remote_rift_core/remote_rift_core.dart';
import 'package:remote_rift_logging/remote_rift_logging.dart';
import 'package:remote_rift_ui/remote_rift_ui.dart';

import 'data/api_client.dart';
import 'data/app_config.dart';
import 'data/app_settings_store.dart';
import 'data/champion_history_store.dart';
import 'data/diagnostic_events.dart';
import 'data/diagnostics_service.dart';
import 'data/mobile_logger.dart';
import 'ui/champion_select/champion_select_cubit.dart';
import 'ui/champion_select/champions/champions_cubit.dart';
import 'ui/champion_select/runes/runes_cubit.dart';
import 'ui/champion_select/runes/runes_state.dart';
import 'ui/champion_select/spells/spells_cubit.dart';
import 'ui/champion_select/swaps/swaps_cubit.dart';
import 'ui/connection/connection_cubit.dart';
import 'ui/diagnostics/diagnostics_cubit.dart';
import 'ui/game/game_cubit.dart';
import 'ui/honor/honor_cubit.dart';

class Dependencies {
  static final appConfig = AppConfig.defaults();

  static late final AppSettingsStore _settingsStore;
  static late final ChampionHistoryStore _championHistoryStore;
  static late final AppLogger _logger;

  static Future<void> initialize() async {
    final directory = await getApplicationSupportDirectory();
    _settingsStore = AppSettingsStore(directory);
    _championHistoryStore = ChampionHistoryStore(directory);
    _logger = await MobileLogger.open();
  }

  static ConnectionCubit connectionCubit(BuildContext context) => ConnectionCubit(
    appConfig: appConfig,
    apiClient: _apiClient,
    serviceRegistry: _serviceRegistry,
    settingsStore: _settingsStore,
    logger: _logger,
  );

  static GameCubit gameCubit(BuildContext context) =>
      GameCubit(apiClient: _apiClient, logger: _logger);

  static HonorCubit honorCubit(BuildContext context, {required PostGamePhase phase}) {
    return HonorCubit(apiClient: _apiClient, logger: _logger, phase: phase);
  }

  static ChampionSelectCubit championSelectCubit(
    BuildContext context, {
    required ChampionSelect championSelect,
  }) => ChampionSelectCubit(
    apiClient: _apiClient,
    championSelect: championSelect,
  );

  static ChampionsCubit championsCubit(BuildContext context) {
    return ChampionsCubit(
      apiClient: _apiClient,
      historyStore: _championHistoryStore,
    );
  }

  static SpellsCubit spellsCubit(BuildContext context) {
    return SpellsCubit(apiClient: _apiClient);
  }

  static SwapsCubit swapsCubit(BuildContext context, {required List<SwapRequest> requests}) {
    return SwapsCubit(apiClient: _apiClient, requests: requests);
  }

  static RunesCubit runesCubit(BuildContext context, {required RuneSessionSnapshot session}) {
    return RunesCubit(apiClient: _apiClient, session: session);
  }

  static DiagnosticsCubit diagnosticsCubit(BuildContext context) {
    return DiagnosticsCubit(
      settingsStore: _settingsStore,
      service: DiagnosticsService(logger: _logger, logStorage: _logger.logStorage),
    );
  }

  static final _apiClient = RemoteRiftApiClient(
    client: HttpClient(),
    logger: _logger,
  );
  static final _serviceRegistry = ServiceRegistry.remoteRift(
    backend: BonsoirServiceDiscovery(),
    observer: _logger.discoveryObserver,
  );
}
