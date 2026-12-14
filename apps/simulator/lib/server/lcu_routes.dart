/// League Client API paths served by the simulator.
class LcuRoutes {
  static const applicationName = '/riotclient/app-name';
  static const gameflowPhase = '/lol-gameflow/v1/gameflow-phase';
  static const gameflowSession = '/lol-gameflow/v1/session';
  static const queues = '/lol-game-queues/v1/queues';

  static const lobby = '/lol-lobby/v2/lobby';
  static const lobbyPositionPreferences = '$lobby/members/localMember/position-preferences';
  static const matchmakingSearch = '$lobby/matchmaking/search';
  static const matchmakingSearchState = '$matchmakingSearch-state';
  static const readyCheck = '/lol-matchmaking/v1/ready-check';
  static const acceptReadyCheck = '$readyCheck/accept';
  static const declineReadyCheck = '$readyCheck/decline';

  static const currentSequenceEvent = '/lol-pre-end-of-game/v1/currentSequenceEvent';
  static const honorBallot = '/lol-honor-v2/v1/ballot';
  static const honorRecognition = '/lol-honor-v2/v1/recognition';
  static const endOfGameStats = '/lol-end-of-game/v1/eog-stats-block';
  static const honorPlayer = '/lol-honor/v1/honor';
  static const submitHonorBallot = '/lol-honor/v1/ballot';
  static const playAgain = '/lol-lobby/v2/play-again';

  static const _championSelect = '/lol-champ-select/v1';
  static const championSelectSession = '$_championSelect/session';
  static const pickOrderSwaps = '$championSelectSession/pick-order-swaps/<id>';
  static const positionSwaps = '$championSelectSession/position-swaps/<id>';
  static const championSelectActions = '$championSelectSession/actions';
  static const championSelectLocalSelection = '$championSelectSession/my-selection';
  static const championGrid = '$_championSelect/all-grid-champions';
  static const summonerSpells = '/lol-game-data/assets/v1/summoner-spells.json';

  static const _perks = '/lol-perks/v1';
  static const perkPages = '$_perks/pages';
  static const currentPerkPage = '$_perks/currentpage';
  static const recommendedPagesPosition = '$_perks/recommended-pages-position/champion/<id>';
  static const recommendedPages =
      '$_perks/recommended-pages/champion/<id>/position/<position>/map/<mapId>';
}
