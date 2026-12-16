///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

part of 'strings.g.dart';

// Path: <root>
typedef TranslationsEn = Translations; // ignore: unused_element
class Translations with BaseTranslations<AppLocale, Translations> {
	/// Returns the current translations of the given [context].
	///
	/// Usage:
	/// final t = Translations.of(context);
	static Translations of(BuildContext context) => InheritedLocaleData.of<AppLocale, Translations>(context).translations;

	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	Translations({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.en,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <en>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	dynamic operator[](String key) => _meta.getTranslation(key);

	late final Translations _root = this; // ignore: unused_field

	Translations $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

	// Translations
	late final Translations$app$en app = Translations$app$en._(_root);
	late final Translations$gameState$en gameState = Translations$gameState$en._(_root);
	late final Translations$honor$en honor = Translations$honor$en._(_root);
	late final Translations$runes$en runes = Translations$runes$en._(_root);
	late final Translations$picker$en picker = Translations$picker$en._(_root);
	late final Translations$championSelect$en championSelect = Translations$championSelect$en._(_root);
	late final Translations$lobbyRolePreferences$en lobbyRolePreferences = Translations$lobbyRolePreferences$en._(_root);
	late final Translations$gameError$en gameError = Translations$gameError$en._(_root);
	late final Translations$gameQueue$en gameQueue = Translations$gameQueue$en._(_root);
	late final Translations$connection$en connection = Translations$connection$en._(_root);
	late final Translations$home$en home = Translations$home$en._(_root);
	late final Translations$settings$en settings = Translations$settings$en._(_root);
	late final Translations$diagnostics$en diagnostics = Translations$diagnostics$en._(_root);
}

// Path: app
class Translations$app$en {
	Translations$app$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Remote Rift'
	String get title => 'Remote Rift';
}

// Path: gameState
class Translations$gameState$en {
	Translations$gameState$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Ready to queue'
	String get preGameTitle => 'Ready to queue';

	/// en: 'Choose a queue, then create a lobby.'
	String get preGameDescription => 'Choose a queue, then create a lobby.';

	/// en: 'In lobby'
	String get lobbyIdleTitle => 'In lobby';

	/// en: 'Start matchmaking to search for a game.'
	String get lobbyIdleDescription => 'Start matchmaking to search for a game.';

	/// en: 'Searching for a match'
	String get lobbySearchingTitle => 'Searching for a match';

	/// en: 'Matchmaking is looking for a game.'
	String get lobbySearchingDescription => 'Matchmaking is looking for a game.';

	/// en: 'Game found'
	String get foundPendingTitle => 'Game found';

	/// en: 'Accept the ready check before time runs out.'
	String get foundPendingDescription => 'Accept the ready check before time runs out.';

	/// en: 'Time left'
	String get foundPendingTimeLeft => 'Time left';

	/// en: 'Game accepted'
	String get foundAcceptedTitle => 'Game accepted';

	/// en: 'Waiting for other players to join before starting the game.'
	String get foundAcceptedDescription => 'Waiting for other players to join before starting the game.';

	/// en: 'Game declined'
	String get foundDeclinedTitle => 'Game declined';

	/// en: 'Waiting for the game to cancel before returning to the lobby.'
	String get foundDeclinedDescription => 'Waiting for the game to cancel before returning to the lobby.';

	/// en: 'Game in progress'
	String get inGameTitle => 'Game in progress';

	/// en: 'Wait for the current game to finish before queueing again.'
	String get inGameDescription => 'Wait for the current game to finish before queueing again.';

	/// en: 'Statistics'
	String get statisticsTitle => 'Statistics';

	/// en: 'The game has ended. Return to the lobby when you're ready.'
	String get statisticsDescription => 'The game has ended. Return to the lobby when you\'re ready.';

	/// en: 'Play Again'
	String get playAgainButton => 'Play Again';

	/// en: 'Unknown game state'
	String get unknownTitle => 'Unknown game state';

	/// en: 'The game is running, but its current state cannot be identified. Restart the League Client and Remote Rift Desktop, or join manually this time.'
	String get unknownDescription => 'The game is running, but its current state cannot be identified. Restart the League Client and Remote Rift Desktop, or join manually this time.';

	/// en: 'Action not completed'
	String get actionFailed => 'Action not completed';

	/// en: 'Review the current game state, then try again if the action is still available.'
	String get actionRecoveryDescription => 'Review the current game state, then try again if the action is still available.';
}

// Path: honor
class Translations$honor$en {
	Translations$honor$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Honor'
	String get title => 'Honor';

	/// en: 'Honors'
	String get cardLabel => 'Honors';

	/// en: 'Tap a teammate to give them an honor.'
	String get description => 'Tap a teammate to give them an honor.';

	/// en: 'Left to give'
	String get remainingVotes => 'Left to give';

	/// en: 'There are no eligible teammates left to honor.'
	String get noEligibleTeammates => 'There are no eligible teammates left to honor.';

	/// en: 'Received'
	String get receivedTitle => 'Received';

	/// en: 'Checking for honors from teammates…'
	String get receivedLoading => 'Checking for honors from teammates…';

	/// en: 'Couldn't check for honors from teammates.'
	String get receivedUnavailable => 'Couldn\'t check for honors from teammates.';

	/// en: 'Couldn't load the Honor ballot.'
	String get loadFailed => 'Couldn\'t load the Honor ballot.';

	/// en: 'Couldn't confirm the honor.'
	String get voteFailed => 'Couldn\'t confirm the honor.';

	/// en: 'Couldn't continue to Statistics. Try again.'
	String get continueFailed => 'Couldn\'t continue to Statistics. Try again.';

	/// en: 'Retry'
	String get retry => 'Retry';

	/// en: 'Continue'
	String get continueButton => 'Continue';
}

// Path: runes
class Translations$runes$en {
	Translations$runes$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Runes'
	String get label => 'Runes';

	/// en: '-'
	String get noSelection => '-';

	/// en: 'Choose runes'
	String get pickerTitle => 'Choose runes';

	/// en: 'Select a rune set to use in this match.'
	String get pickerGuidance => 'Select a rune set to use in this match.';

	/// en: 'Recommended'
	String get recommended => 'Recommended';

	/// en: 'Saved'
	String get saved => 'Saved';
}

// Path: picker
class Translations$picker$en {
	Translations$picker$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Search choices'
	String get search => 'Search choices';

	/// en: 'Search'
	String get searchLabel => 'Search';

	/// en: 'No matching choices'
	String get noSearchResults => 'No matching choices';
}

// Path: championSelect
class Translations$championSelect$en {
	Translations$championSelect$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Swap requests'
	String get swapsLabel => 'Swap requests';

	/// en: 'Pick order'
	String get swapPickOrder => 'Pick order';

	/// en: 'Role'
	String get swapRole => 'Role';

	/// en: '$sender wants to swap'
	String swapSender({required Object sender}) => '${sender} wants to swap';

	/// en: 'Pick #$current → Pick #$proposed'
	String swapPicks({required Object current, required Object proposed}) => 'Pick #${current} → Pick #${proposed}';

	/// en: 'Accept'
	String get swapAccept => 'Accept';

	/// en: 'Decline'
	String get swapDecline => 'Decline';

	/// en: 'Couldn’t send your response. Try again.'
	String get swapFailed => 'Couldn’t send your response. Try again.';

	/// en: 'Champion select'
	String get title => 'Champion select';

	/// en: 'Review your current champion-select choices.'
	String get description => 'Review your current champion-select choices.';

	/// en: 'Choose champion'
	String get pickTitle => 'Choose champion';

	/// en: 'Choose Pick Intent'
	String get preferredTitle => 'Choose Pick Intent';

	/// en: 'Choose champion to ban'
	String get banTitle => 'Choose champion to ban';

	/// en: 'Choose a champion for your turn.'
	String get pickGuidance => 'Choose a champion for your turn.';

	/// en: 'Choose a champion to declare your intent to your team.'
	String get preferredGuidance => 'Choose a champion to declare your intent to your team.';

	/// en: 'Choose a champion to ban for your turn.'
	String get banGuidance => 'Choose a champion to ban for your turn.';

	/// en: 'Choose Spell 1'
	String get spell1Title => 'Choose Spell 1';

	/// en: 'Choose Spell 2'
	String get spell2Title => 'Choose Spell 2';

	/// en: 'Choose a summoner spell for this slot.'
	String get spellGuidance => 'Choose a summoner spell for this slot.';

	/// en: 'Cancel'
	String get cancel => 'Cancel';

	/// en: 'Pick champion'
	String get pickAction => 'Pick champion';

	/// en: 'Pick Intent'
	String get preferredAction => 'Pick Intent';

	/// en: 'Ban champion'
	String get banAction => 'Ban champion';

	/// en: 'Lock In'
	String get lockInAction => 'Lock In';

	/// en: 'Retry'
	String get retry => 'Retry';

	/// en: 'Couldn't send that action. Try again.'
	String get actionFailed => 'Couldn\'t send that action. Try again.';

	/// en: 'Couldn't load choices. Check your connection and retry.'
	String get catalogFailed => 'Couldn\'t load choices. Check your connection and retry.';

	/// en: 'Choices unavailable'
	String get catalogFailureTitle => 'Choices unavailable';

	/// en: 'Champion'
	String get championLabel => 'Champion';

	/// en: 'Position'
	String get positionLabel => 'Position';

	/// en: 'Summoner spells'
	String get spellsLabel => 'Summoner spells';

	/// en: 'Spell 1'
	String get spell1Label => 'Spell 1';

	/// en: 'Spell 2'
	String get spell2Label => 'Spell 2';

	/// en: 'Unavailable'
	String get unavailable => 'Unavailable';

	/// en: 'No champion selected'
	String get noChampion => 'No champion selected';

	/// en: 'None'
	String get none => 'None';

	/// en: 'Favorites'
	String get favorites => 'Favorites';

	/// en: 'Recent'
	String get recent => 'Recent';

	/// en: 'Champions'
	String get champions => 'Champions';

	late final Translations$championSelect$status$en status = Translations$championSelect$status$en._(_root);
	late final Translations$championSelect$position$en position = Translations$championSelect$position$en._(_root);
}

// Path: lobbyRolePreferences
class Translations$lobbyRolePreferences$en {
	Translations$lobbyRolePreferences$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Role Preferences'
	String get title => 'Role Preferences';

	/// en: 'Select roles'
	String get selectRolesLabel => 'Select roles';

	/// en: 'Primary'
	String get primaryLabel => 'Primary';

	/// en: 'Secondary'
	String get secondaryLabel => 'Secondary';

	/// en: 'Select Primary Role'
	String get primarySelectionTitle => 'Select Primary Role';

	/// en: 'Select Secondary Role'
	String get secondarySelectionTitle => 'Select Secondary Role';

	/// en: 'Choose your preferred role for this game.'
	String get selectionDescription => 'Choose your preferred role for this game.';
}

// Path: gameError
class Translations$gameError$en {
	Translations$gameError$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Unable to connect'
	String get unableToConnectTitle => 'Unable to connect';

	/// en: 'The game client could not be reached. Make sure that it is running to interact with the game.'
	String get unableToConnectDescription => 'The game client could not be reached. Make sure that it is running to interact with the game.';

	/// en: 'Unknown game state'
	String get unknownTitle => 'Unknown game state';

	/// en: 'The game's state could not be accessed due to an unexpected error.'
	String get unknownDescription => 'The game\'s state could not be accessed due to an unexpected error.';
}

// Path: gameQueue
class Translations$gameQueue$en {
	Translations$gameQueue$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Unknown'
	String get unknownPlaceholder => 'Unknown';

	/// en: 'Select Game Queue'
	String get selectButton => 'Select Game Queue';

	/// en: 'Available Queues'
	String get selectionTitle => 'Available Queues';

	/// en: 'CO-OP vs. AI'
	String get selectionAiTitle => 'CO-OP vs. AI';

	late final Translations$gameQueue$groupLabel$en groupLabel = Translations$gameQueue$groupLabel$en._(_root);
}

// Path: connection
class Translations$connection$en {
	Translations$connection$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Connected'
	String get statusReady => 'Connected';

	/// en: 'Connecting…'
	String get statusConnecting => 'Connecting…';

	/// en: 'Unavailable'
	String get statusUnavailable => 'Unavailable';

	/// en: 'Connecting...'
	String get connectingTitle => 'Connecting...';

	/// en: 'Looking for Remote Rift Desktop on your local network.'
	String get connectingDescription => 'Looking for Remote Rift Desktop on your local network.';

	/// en: 'Checking game state...'
	String get loadingTitle => 'Checking game state...';

	/// en: 'Reading the current League Client session.'
	String get loadingDescription => 'Reading the current League Client session.';

	/// en: 'League Client is unavailable'
	String get unavailableGameClientTitle => 'League Client is unavailable';

	/// en: 'Open Riot Client on your desktop, then select Play to start League.'
	String get unavailableGameClientDescription => 'Open Riot Client on your desktop, then select Play to start League.';

	/// en: 'Riot Client is opening on your desktop. Select Play there to start League.'
	String get startingGameClientDescription => 'Riot Client is opening on your desktop. Select Play there to start League.';

	/// en: 'Couldn't open Riot Client. Check that it is installed, then try again.'
	String get gameClientLaunchFailedDescription => 'Couldn\'t open Riot Client. Check that it is installed, then try again.';

	/// en: 'Open Riot Client'
	String get openRiotClient => 'Open Riot Client';

	/// en: 'Update required'
	String get incompatibleTitle => 'Update required';

	/// en: 'Your desktop application is out of date and isn't compatible anymore. Please update it to continue.'
	String get incompatibleDescription => 'Your desktop application is out of date and isn\'t compatible anymore. Please update it to continue.';

	/// en: 'Refresh'
	String get incompatibleRetry => 'Refresh';

	/// en: 'Connection error'
	String get errorTitle => 'Connection error';

	/// en: 'Remote Rift Desktop could not be reached. Make sure it is running and both devices can communicate on the same local network.'
	String get errorUnableToConnectDescription => 'Remote Rift Desktop could not be reached. Make sure it is running and both devices can communicate on the same local network.';

	/// en: 'Remote Rift Desktop could not be reached.'
	String get errorUnknownDescription => 'Remote Rift Desktop could not be reached.';

	/// en: 'Reconnect'
	String get errorRetry => 'Reconnect';
}

// Path: home
class Translations$home$en {
	Translations$home$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Game Mode'
	String get gameModeLabel => 'Game Mode';

	/// en: 'Game State'
	String get gameStateLabel => 'Game State';

	/// en: 'Create Lobby'
	String get createLobbyButton => 'Create Lobby';

	/// en: 'Search Game'
	String get searchGameButton => 'Search Game';

	/// en: 'Leave Lobby'
	String get leaveLobbyButton => 'Leave Lobby';

	/// en: 'Cancel Search'
	String get cancelSearchButton => 'Cancel Search';

	/// en: 'Accept Game'
	String get acceptGameButton => 'Accept Game';

	/// en: 'Decline Game'
	String get declineGameButton => 'Decline Game';
}

// Path: settings
class Translations$settings$en {
	Translations$settings$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Settings'
	String get title => 'Settings';

	/// en: 'About'
	String get about => 'About';

	/// en: 'Privacy policy'
	String get privacyPolicy => 'Privacy policy';

	/// en: 'Couldn't open the privacy policy.'
	String get privacyPolicyOpenFailed => 'Couldn\'t open the privacy policy.';
}

// Path: diagnostics
class Translations$diagnostics$en {
	Translations$diagnostics$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Diagnostics'
	String get title => 'Diagnostics';

	/// en: 'Diagnostic logging'
	String get logging => 'Diagnostic logging';

	/// en: 'Logs stay on this device until you share them. Turning logging off keeps existing logs within the retention limits.'
	String get privacy => 'Logs stay on this device until you share them. Turning logging off keeps existing logs within the retention limits.';

	/// en: 'Couldn't load the logging preference.'
	String get settingUnavailable => 'Couldn\'t load the logging preference.';

	/// en: 'Couldn't save the logging preference. Try again.'
	String get settingFailed => 'Couldn\'t save the logging preference. Try again.';

	/// en: 'Log storage is unavailable. Check that the device has free space.'
	String get storageUnavailable => 'Log storage is unavailable. Check that the device has free space.';

	/// en: 'Share logs'
	String get share => 'Share logs';

	/// en: 'Logs shared.'
	String get shared => 'Logs shared.';

	/// en: 'Sharing logs…'
	String get sharing => 'Sharing logs…';

	/// en: 'There are no logs to share.'
	String get shareEmpty => 'There are no logs to share.';

	/// en: 'Sharing cancelled.'
	String get shareCancelled => 'Sharing cancelled.';

	/// en: 'Couldn't prepare logs for sharing. Try again.'
	String get sharePreparationFailed => 'Couldn\'t prepare logs for sharing. Try again.';

	/// en: 'Couldn't share logs. Try again.'
	String get shareFailed => 'Couldn\'t share logs. Try again.';

	/// en: 'Clear logs'
	String get clear => 'Clear logs';

	/// en: 'Clearing logs…'
	String get clearing => 'Clearing logs…';

	/// en: 'Logs cleared.'
	String get cleared => 'Logs cleared.';

	/// en: 'Couldn't clear logs. Try again.'
	String get clearFailed => 'Couldn\'t clear logs. Try again.';
}

// Path: championSelect.status
class Translations$championSelect$status$en {
	Translations$championSelect$status$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Declare your pick intent'
	String get planning => 'Declare your pick intent';

	/// en: 'Ban a champion'
	String get playerBan => 'Ban a champion';

	/// en: 'Pick a champion'
	String get playerPick => 'Pick a champion';

	/// en: 'Your team is banning'
	String get teammateBan => 'Your team is banning';

	/// en: 'Your team is picking'
	String get teammatePick => 'Your team is picking';

	/// en: 'Enemy team is banning'
	String get enemyBan => 'Enemy team is banning';

	/// en: 'Both teams are banning'
	String get bothTeamsBan => 'Both teams are banning';

	/// en: 'Enemy team is picking'
	String get enemyPick => 'Enemy team is picking';

	/// en: 'Waiting for the next turn'
	String get waitingForTurn => 'Waiting for the next turn';

	/// en: 'Prepare your loadout'
	String get finalization => 'Prepare your loadout';

	/// en: 'Game is starting'
	String get gameStarting => 'Game is starting';
}

// Path: championSelect.position
class Translations$championSelect$position$en {
	Translations$championSelect$position$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Top'
	String get top => 'Top';

	/// en: 'Jungle'
	String get jungle => 'Jungle';

	/// en: 'Middle'
	String get middle => 'Middle';

	/// en: 'Bottom'
	String get bottom => 'Bottom';

	/// en: 'Support'
	String get support => 'Support';
}

// Path: gameQueue.groupLabel
class Translations$gameQueue$groupLabel$en {
	Translations$gameQueue$groupLabel$en._(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// en: 'Summoner's Rift'
	String get summonersRift => 'Summoner\'s Rift';

	/// en: 'ARAM'
	String get aram => 'ARAM';

	/// en: 'Alternative'
	String get alternative => 'Alternative';

	/// en: 'Other'
	String get other => 'Other';
}

/// The flat map containing all translations for locale <en>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'app.title' => 'Remote Rift',
			'gameState.preGameTitle' => 'Ready to queue',
			'gameState.preGameDescription' => 'Choose a queue, then create a lobby.',
			'gameState.lobbyIdleTitle' => 'In lobby',
			'gameState.lobbyIdleDescription' => 'Start matchmaking to search for a game.',
			'gameState.lobbySearchingTitle' => 'Searching for a match',
			'gameState.lobbySearchingDescription' => 'Matchmaking is looking for a game.',
			'gameState.foundPendingTitle' => 'Game found',
			'gameState.foundPendingDescription' => 'Accept the ready check before time runs out.',
			'gameState.foundPendingTimeLeft' => 'Time left',
			'gameState.foundAcceptedTitle' => 'Game accepted',
			'gameState.foundAcceptedDescription' => 'Waiting for other players to join before starting the game.',
			'gameState.foundDeclinedTitle' => 'Game declined',
			'gameState.foundDeclinedDescription' => 'Waiting for the game to cancel before returning to the lobby.',
			'gameState.inGameTitle' => 'Game in progress',
			'gameState.inGameDescription' => 'Wait for the current game to finish before queueing again.',
			'gameState.statisticsTitle' => 'Statistics',
			'gameState.statisticsDescription' => 'The game has ended. Return to the lobby when you\'re ready.',
			'gameState.playAgainButton' => 'Play Again',
			'gameState.unknownTitle' => 'Unknown game state',
			'gameState.unknownDescription' => 'The game is running, but its current state cannot be identified. Restart the League Client and Remote Rift Desktop, or join manually this time.',
			'gameState.actionFailed' => 'Action not completed',
			'gameState.actionRecoveryDescription' => 'Review the current game state, then try again if the action is still available.',
			'honor.title' => 'Honor',
			'honor.cardLabel' => 'Honors',
			'honor.description' => 'Tap a teammate to give them an honor.',
			'honor.remainingVotes' => 'Left to give',
			'honor.noEligibleTeammates' => 'There are no eligible teammates left to honor.',
			'honor.receivedTitle' => 'Received',
			'honor.receivedLoading' => 'Checking for honors from teammates…',
			'honor.receivedUnavailable' => 'Couldn\'t check for honors from teammates.',
			'honor.loadFailed' => 'Couldn\'t load the Honor ballot.',
			'honor.voteFailed' => 'Couldn\'t confirm the honor.',
			'honor.continueFailed' => 'Couldn\'t continue to Statistics. Try again.',
			'honor.retry' => 'Retry',
			'honor.continueButton' => 'Continue',
			'runes.label' => 'Runes',
			'runes.noSelection' => '-',
			'runes.pickerTitle' => 'Choose runes',
			'runes.pickerGuidance' => 'Select a rune set to use in this match.',
			'runes.recommended' => 'Recommended',
			'runes.saved' => 'Saved',
			'picker.search' => 'Search choices',
			'picker.searchLabel' => 'Search',
			'picker.noSearchResults' => 'No matching choices',
			'championSelect.swapsLabel' => 'Swap requests',
			'championSelect.swapPickOrder' => 'Pick order',
			'championSelect.swapRole' => 'Role',
			'championSelect.swapSender' => ({required Object sender}) => '${sender} wants to swap',
			'championSelect.swapPicks' => ({required Object current, required Object proposed}) => 'Pick #${current} → Pick #${proposed}',
			'championSelect.swapAccept' => 'Accept',
			'championSelect.swapDecline' => 'Decline',
			'championSelect.swapFailed' => 'Couldn’t send your response. Try again.',
			'championSelect.title' => 'Champion select',
			'championSelect.description' => 'Review your current champion-select choices.',
			'championSelect.pickTitle' => 'Choose champion',
			'championSelect.preferredTitle' => 'Choose Pick Intent',
			'championSelect.banTitle' => 'Choose champion to ban',
			'championSelect.pickGuidance' => 'Choose a champion for your turn.',
			'championSelect.preferredGuidance' => 'Choose a champion to declare your intent to your team.',
			'championSelect.banGuidance' => 'Choose a champion to ban for your turn.',
			'championSelect.spell1Title' => 'Choose Spell 1',
			'championSelect.spell2Title' => 'Choose Spell 2',
			'championSelect.spellGuidance' => 'Choose a summoner spell for this slot.',
			'championSelect.cancel' => 'Cancel',
			'championSelect.pickAction' => 'Pick champion',
			'championSelect.preferredAction' => 'Pick Intent',
			'championSelect.banAction' => 'Ban champion',
			'championSelect.lockInAction' => 'Lock In',
			'championSelect.retry' => 'Retry',
			'championSelect.actionFailed' => 'Couldn\'t send that action. Try again.',
			'championSelect.catalogFailed' => 'Couldn\'t load choices. Check your connection and retry.',
			'championSelect.catalogFailureTitle' => 'Choices unavailable',
			'championSelect.championLabel' => 'Champion',
			'championSelect.positionLabel' => 'Position',
			'championSelect.spellsLabel' => 'Summoner spells',
			'championSelect.spell1Label' => 'Spell 1',
			'championSelect.spell2Label' => 'Spell 2',
			'championSelect.unavailable' => 'Unavailable',
			'championSelect.noChampion' => 'No champion selected',
			'championSelect.none' => 'None',
			'championSelect.favorites' => 'Favorites',
			'championSelect.recent' => 'Recent',
			'championSelect.champions' => 'Champions',
			'championSelect.status.planning' => 'Declare your pick intent',
			'championSelect.status.playerBan' => 'Ban a champion',
			'championSelect.status.playerPick' => 'Pick a champion',
			'championSelect.status.teammateBan' => 'Your team is banning',
			'championSelect.status.teammatePick' => 'Your team is picking',
			'championSelect.status.enemyBan' => 'Enemy team is banning',
			'championSelect.status.bothTeamsBan' => 'Both teams are banning',
			'championSelect.status.enemyPick' => 'Enemy team is picking',
			'championSelect.status.waitingForTurn' => 'Waiting for the next turn',
			'championSelect.status.finalization' => 'Prepare your loadout',
			'championSelect.status.gameStarting' => 'Game is starting',
			'championSelect.position.top' => 'Top',
			'championSelect.position.jungle' => 'Jungle',
			'championSelect.position.middle' => 'Middle',
			'championSelect.position.bottom' => 'Bottom',
			'championSelect.position.support' => 'Support',
			'lobbyRolePreferences.title' => 'Role Preferences',
			'lobbyRolePreferences.selectRolesLabel' => 'Select roles',
			'lobbyRolePreferences.primaryLabel' => 'Primary',
			'lobbyRolePreferences.secondaryLabel' => 'Secondary',
			'lobbyRolePreferences.primarySelectionTitle' => 'Select Primary Role',
			'lobbyRolePreferences.secondarySelectionTitle' => 'Select Secondary Role',
			'lobbyRolePreferences.selectionDescription' => 'Choose your preferred role for this game.',
			'gameError.unableToConnectTitle' => 'Unable to connect',
			'gameError.unableToConnectDescription' => 'The game client could not be reached. Make sure that it is running to interact with the game.',
			'gameError.unknownTitle' => 'Unknown game state',
			'gameError.unknownDescription' => 'The game\'s state could not be accessed due to an unexpected error.',
			'gameQueue.unknownPlaceholder' => 'Unknown',
			'gameQueue.selectButton' => 'Select Game Queue',
			'gameQueue.selectionTitle' => 'Available Queues',
			'gameQueue.selectionAiTitle' => 'CO-OP vs. AI',
			'gameQueue.groupLabel.summonersRift' => 'Summoner\'s Rift',
			'gameQueue.groupLabel.aram' => 'ARAM',
			'gameQueue.groupLabel.alternative' => 'Alternative',
			'gameQueue.groupLabel.other' => 'Other',
			'connection.statusReady' => 'Connected',
			'connection.statusConnecting' => 'Connecting…',
			'connection.statusUnavailable' => 'Unavailable',
			'connection.connectingTitle' => 'Connecting...',
			'connection.connectingDescription' => 'Looking for Remote Rift Desktop on your local network.',
			'connection.loadingTitle' => 'Checking game state...',
			'connection.loadingDescription' => 'Reading the current League Client session.',
			'connection.unavailableGameClientTitle' => 'League Client is unavailable',
			'connection.unavailableGameClientDescription' => 'Open Riot Client on your desktop, then select Play to start League.',
			'connection.startingGameClientDescription' => 'Riot Client is opening on your desktop. Select Play there to start League.',
			'connection.gameClientLaunchFailedDescription' => 'Couldn\'t open Riot Client. Check that it is installed, then try again.',
			'connection.openRiotClient' => 'Open Riot Client',
			'connection.incompatibleTitle' => 'Update required',
			'connection.incompatibleDescription' => 'Your desktop application is out of date and isn\'t compatible anymore. Please update it to continue.',
			'connection.incompatibleRetry' => 'Refresh',
			'connection.errorTitle' => 'Connection error',
			'connection.errorUnableToConnectDescription' => 'Remote Rift Desktop could not be reached. Make sure it is running and both devices can communicate on the same local network.',
			'connection.errorUnknownDescription' => 'Remote Rift Desktop could not be reached.',
			'connection.errorRetry' => 'Reconnect',
			'home.gameModeLabel' => 'Game Mode',
			'home.gameStateLabel' => 'Game State',
			'home.createLobbyButton' => 'Create Lobby',
			'home.searchGameButton' => 'Search Game',
			'home.leaveLobbyButton' => 'Leave Lobby',
			'home.cancelSearchButton' => 'Cancel Search',
			'home.acceptGameButton' => 'Accept Game',
			'home.declineGameButton' => 'Decline Game',
			'settings.title' => 'Settings',
			'settings.about' => 'About',
			'settings.privacyPolicy' => 'Privacy policy',
			'settings.privacyPolicyOpenFailed' => 'Couldn\'t open the privacy policy.',
			'diagnostics.title' => 'Diagnostics',
			'diagnostics.logging' => 'Diagnostic logging',
			'diagnostics.privacy' => 'Logs stay on this device until you share them. Turning logging off keeps existing logs within the retention limits.',
			'diagnostics.settingUnavailable' => 'Couldn\'t load the logging preference.',
			'diagnostics.settingFailed' => 'Couldn\'t save the logging preference. Try again.',
			'diagnostics.storageUnavailable' => 'Log storage is unavailable. Check that the device has free space.',
			'diagnostics.share' => 'Share logs',
			'diagnostics.shared' => 'Logs shared.',
			'diagnostics.sharing' => 'Sharing logs…',
			'diagnostics.shareEmpty' => 'There are no logs to share.',
			'diagnostics.shareCancelled' => 'Sharing cancelled.',
			'diagnostics.sharePreparationFailed' => 'Couldn\'t prepare logs for sharing. Try again.',
			'diagnostics.shareFailed' => 'Couldn\'t share logs. Try again.',
			'diagnostics.clear' => 'Clear logs',
			'diagnostics.clearing' => 'Clearing logs…',
			'diagnostics.cleared' => 'Logs cleared.',
			'diagnostics.clearFailed' => 'Couldn\'t clear logs. Try again.',
			_ => null,
		};
	}
}
