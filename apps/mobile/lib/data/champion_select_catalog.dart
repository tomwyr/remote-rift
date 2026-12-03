import 'package:equatable/equatable.dart';
import 'package:remote_rift_core/remote_rift_core.dart';

import 'champion_history.dart';

class ChampionCatalog({
  required final List<ChampionSelectCatalogChampion> champions,
  required final ChampionHistory history,
}) extends Equatable {
  factory sorted({
    required List<ChampionSelectCatalogChampion> champions,
    required ChampionHistory history,
  }) {
    final sortedChampions = [...champions]
      ..sort((first, second) {
        if (first.isFavorite != second.isFavorite) {
          return first.isFavorite ? -1 : 1;
        }
        return first.name.compareTo(second.name);
      });

    return ChampionCatalog(champions: sortedChampions, history: history);
  }

  @override
  List<Object?> get props => [champions, history];
}

class SummonerSpellCatalog({
  required final List<ChampionSelectCatalogSummonerSpell> spells,
}) extends Equatable {
  factory sorted({required List<ChampionSelectCatalogSummonerSpell> spells}) {
    final sortedSpells = [...spells]..sort((first, second) => first.name.compareTo(second.name));

    return SummonerSpellCatalog(spells: sortedSpells);
  }

  @override
  List<Object?> get props => [spells];
}
