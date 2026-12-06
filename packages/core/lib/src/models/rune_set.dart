import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'rune_set.g.dart';

@JsonSerializable()
class ActiveRuneSet({
  required final String? name,
  required final int pageId,
  required final String? recommendationId,
  required final int? championId,
}) extends Equatable {
  factory fromJson(Map<String, dynamic> json) => _$ActiveRuneSetFromJson(json);

  Map<String, dynamic> toJson() => _$ActiveRuneSetToJson(this);

  bool matches(RuneSetSelection selection) {
    return switch (selection) {
      SavedRuneSetSelection(:var pageId) => this.pageId == pageId,
      RecommendedRuneSetSelection(:var recommendationId, :var championId) =>
        this.recommendationId == recommendationId && this.championId == championId,
    };
  }

  @override
  List<Object?> get props => [name, pageId, recommendationId, championId];
}

@JsonSerializable()
class RuneSetCatalog({
  required final List<RuneSetOption> recommended,
  required final List<RuneSetOption> saved,
}) extends Equatable {
  factory fromJson(Map<String, dynamic> json) => _$RuneSetCatalogFromJson(json);

  Map<String, dynamic> toJson() => _$RuneSetCatalogToJson(this);

  @override
  List<Object?> get props => [recommended, saved];
}

@JsonSerializable()
class RuneSetOption({
  required final String name,
  required final RuneSetSelection selection,
  required final String? secondaryPathName,
}) extends Equatable {
  factory fromJson(Map<String, dynamic> json) => _$RuneSetOptionFromJson(json);

  Map<String, dynamic> toJson() => _$RuneSetOptionToJson(this);

  @override
  List<Object?> get props => [name, selection, secondaryPathName];
}

sealed class RuneSetSelection() extends Equatable {
  RuneSetSelectionType get type;

  factory fromJson(Map<String, dynamic> json) {
    return switch (json['type']) {
      'saved' => SavedRuneSetSelection.fromJson(json),
      'recommended' => RecommendedRuneSetSelection.fromJson(json),
      _ => throw const FormatException('Unknown rune set selection type'),
    };
  }

  Map<String, dynamic> toJson();
}

@JsonSerializable()
class SavedRuneSetSelection(final int pageId) extends RuneSetSelection {
  @override
  @JsonKey(includeToJson: true)
  final RuneSetSelectionType type = .saved;

  factory fromJson(Map<String, dynamic> json) => _$SavedRuneSetSelectionFromJson(json);

  @override
  Map<String, dynamic> toJson() => _$SavedRuneSetSelectionToJson(this);

  @override
  List<Object?> get props => [pageId];
}

@JsonSerializable()
class RecommendedRuneSetSelection({
  required final String recommendationId,
  required final int championId,
  required final String keystoneName,
  required final int primaryStyleId,
  required final int secondaryStyleId,
  required final List<int> perkIds,
}) extends RuneSetSelection {
  @override
  @JsonKey(includeToJson: true)
  final RuneSetSelectionType type = .recommended;

  factory fromJson(Map<String, dynamic> json) => _$RecommendedRuneSetSelectionFromJson(json);

  @override
  Map<String, dynamic> toJson() => _$RecommendedRuneSetSelectionToJson(this);

  @override
  List<Object?> get props => [
    recommendationId,
    championId,
    keystoneName,
    primaryStyleId,
    secondaryStyleId,
    perkIds,
  ];
}

enum RuneSetSelectionType { saved, recommended }
