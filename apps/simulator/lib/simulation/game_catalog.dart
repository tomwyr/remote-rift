import 'package:remote_rift_core/lcu_protocol.dart';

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
    ChampGridChampion(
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
  SummonerSpell(id: 21, name: 'Barrier', gameModes: ['CLASSIC', 'ARAM']),
  SummonerSpell(id: 3, name: 'Exhaust', gameModes: ['CLASSIC', 'ARAM']),
  SummonerSpell(id: 4, name: 'Flash', gameModes: ['CLASSIC', 'ARAM']),
  SummonerSpell(id: 6, name: 'Ghost', gameModes: ['CLASSIC', 'ARAM']),
  SummonerSpell(id: 7, name: 'Heal', gameModes: ['CLASSIC', 'ARAM']),
  SummonerSpell(id: 14, name: 'Ignite', gameModes: ['CLASSIC', 'ARAM']),
  SummonerSpell(id: 32, name: 'Mark', gameModes: ['ARAM']),
  SummonerSpell(id: 11, name: 'Smite', gameModes: ['CLASSIC']),
  SummonerSpell(id: 12, name: 'Teleport', gameModes: ['CLASSIC']),
];

final savedPerkPages = [
  PerkPage(id: 1, name: 'Assassin', isTemporary: false, isEditable: true),
  PerkPage(id: 2, name: 'Marksman', isTemporary: false, isEditable: true),
];

List<RecommendedPerkPage> recommendedPerkPages(int championId) {
  if (!championNamesById.containsKey(championId)) return [];

  final electrocute = Perk(id: 8112, name: 'Electrocute');
  final pressTheAttack = Perk(id: 8005, name: 'Press the Attack');
  return [
    RecommendedPerkPage(
      recommendationId: '$championId-electrocute',
      keystone: electrocute,
      primaryPerkStyleId: 8100,
      secondaryPerkStyleId: 8200,
      perks: [
        electrocute,
        Perk(id: 8139, name: 'Taste of Blood'),
        Perk(id: 8140, name: 'Grisly Mementos'),
        Perk(id: 8106, name: 'Ultimate Hunter'),
        Perk(id: 8226, name: 'Manaflow Band', styleId: 8200, styleIdName: 'Sorcery'),
        Perk(id: 8210, name: 'Transcendence'),
        Perk(id: 5008, name: 'Adaptive Force'),
        Perk(id: 5008, name: 'Adaptive Force'),
        Perk(id: 5001, name: 'Health Scaling'),
      ],
    ),
    RecommendedPerkPage(
      recommendationId: '$championId-press-the-attack',
      keystone: pressTheAttack,
      primaryPerkStyleId: 8000,
      secondaryPerkStyleId: 8300,
      perks: [
        pressTheAttack,
        Perk(id: 9111, name: 'Triumph'),
        Perk(id: 9104, name: 'Legend: Alacrity'),
        Perk(id: 8014, name: 'Coup de Grace'),
        Perk(id: 8304, name: 'Magical Footwear', styleId: 8300, styleIdName: 'Inspiration'),
        Perk(id: 8347, name: 'Cosmic Insight'),
        Perk(id: 5005, name: 'Attack Speed'),
        Perk(id: 5008, name: 'Adaptive Force'),
        Perk(id: 5001, name: 'Health Scaling'),
      ],
    ),
  ];
}
