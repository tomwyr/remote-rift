import 'package:remote_rift_lcu/remote_rift_lcu.dart' as lcu;

const championNamesById = {
  103: 'Ahri',
  22: 'Ashe',
  51: 'Caitlyn',
  81: 'Ezreal',
  86: 'Garen',
  43: 'Karma',
  64: 'Lee Sin',
  99: 'Lux',
  25: 'Morgana',
  267: 'Nami',
  412: 'Thresh',
  157: 'Yasuo',
};

final champions = [
  for (var MapEntry(:key, :value) in championNamesById.entries)
    lcu.TeamBuilderDirectChampGridChampion(
      id: key,
      name: value,
      positionsFavorited: switch (key) {
        103 => ['MIDDLE'],
        99 => ['MIDDLE', 'UTILITY'],
        _ => [],
      },
    ),
];

final spells = [
  lcu.SummonerSpell(id: 21, name: 'Barrier', gameModes: ['CLASSIC', 'ARAM']),
  lcu.SummonerSpell(id: 3, name: 'Exhaust', gameModes: ['CLASSIC', 'ARAM']),
  lcu.SummonerSpell(id: 4, name: 'Flash', gameModes: ['CLASSIC', 'ARAM']),
  lcu.SummonerSpell(id: 6, name: 'Ghost', gameModes: ['CLASSIC', 'ARAM']),
  lcu.SummonerSpell(id: 7, name: 'Heal', gameModes: ['CLASSIC', 'ARAM']),
  lcu.SummonerSpell(id: 14, name: 'Ignite', gameModes: ['CLASSIC', 'ARAM']),
  lcu.SummonerSpell(id: 32, name: 'Mark', gameModes: ['ARAM']),
  lcu.SummonerSpell(id: 11, name: 'Smite', gameModes: ['CLASSIC']),
  lcu.SummonerSpell(id: 12, name: 'Teleport', gameModes: ['CLASSIC']),
];

final savedPerkPages = [
  lcu.LolPerksPerkPageResource(id: 1, name: 'Assassin', isTemporary: false, isEditable: true),
  lcu.LolPerksPerkPageResource(id: 2, name: 'Marksman', isTemporary: false, isEditable: true),
];

List<lcu.LolPerksPerkUIRecommendedPage> recommendedPerkPages(int championId) {
  if (!championNamesById.containsKey(championId)) return [];

  final electrocute = lcu.LolPerksPerkUIPerk(id: 8112, name: 'Electrocute');
  final pressTheAttack = lcu.LolPerksPerkUIPerk(id: 8005, name: 'Press the Attack');
  return [
    lcu.LolPerksPerkUIRecommendedPage(
      recommendationId: '$championId-electrocute',
      keystone: electrocute,
      primaryPerkStyleId: 8100,
      secondaryPerkStyleId: 8200,
      perks: [
        electrocute,
        lcu.LolPerksPerkUIPerk(id: 8139, name: 'Taste of Blood'),
        lcu.LolPerksPerkUIPerk(id: 8140, name: 'Grisly Mementos'),
        lcu.LolPerksPerkUIPerk(id: 8106, name: 'Ultimate Hunter'),
        lcu.LolPerksPerkUIPerk(
          id: 8226,
          name: 'Manaflow Band',
          styleId: 8200,
          styleIdName: 'Sorcery',
        ),
        lcu.LolPerksPerkUIPerk(id: 8210, name: 'Transcendence'),
        lcu.LolPerksPerkUIPerk(id: 5008, name: 'Adaptive Force'),
        lcu.LolPerksPerkUIPerk(id: 5008, name: 'Adaptive Force'),
        lcu.LolPerksPerkUIPerk(id: 5001, name: 'Health Scaling'),
      ],
    ),
    lcu.LolPerksPerkUIRecommendedPage(
      recommendationId: '$championId-press-the-attack',
      keystone: pressTheAttack,
      primaryPerkStyleId: 8000,
      secondaryPerkStyleId: 8300,
      perks: [
        pressTheAttack,
        lcu.LolPerksPerkUIPerk(id: 9111, name: 'Triumph'),
        lcu.LolPerksPerkUIPerk(id: 9104, name: 'Legend: Alacrity'),
        lcu.LolPerksPerkUIPerk(id: 8014, name: 'Coup de Grace'),
        lcu.LolPerksPerkUIPerk(
          id: 8304,
          name: 'Magical Footwear',
          styleId: 8300,
          styleIdName: 'Inspiration',
        ),
        lcu.LolPerksPerkUIPerk(id: 8347, name: 'Cosmic Insight'),
        lcu.LolPerksPerkUIPerk(id: 5005, name: 'Attack Speed'),
        lcu.LolPerksPerkUIPerk(id: 5008, name: 'Adaptive Force'),
        lcu.LolPerksPerkUIPerk(id: 5001, name: 'Health Scaling'),
      ],
    ),
  ];
}
