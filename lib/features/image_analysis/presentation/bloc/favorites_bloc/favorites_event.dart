part of 'favorites_bloc.dart';

abstract class FavoritesEvent extends Equatable {
  const FavoritesEvent();

  @override
  List<Object?> get props => [];
}

class ToggleFavoriteAnalysis extends FavoritesEvent {
  final String analysisId;

  const ToggleFavoriteAnalysis(this.analysisId);

  @override
  List<Object> get props => [analysisId];
}

class ToggleFavoriteAnalysisPoint extends FavoritesEvent {
  final String analysisId;
  final String pointId;

  const ToggleFavoriteAnalysisPoint(this.analysisId, this.pointId);

  @override
  List<Object> get props => [analysisId, pointId];
}

class LoadFavorites extends FavoritesEvent {
  const LoadFavorites();
}

class ClearFavorites extends FavoritesEvent {
  const ClearFavorites();
}