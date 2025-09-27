part of 'favorites_bloc.dart';

abstract class FavoritesState extends Equatable {
  const FavoritesState();

  @override
  List<Object?> get props => [];
}

class FavoritesInitial extends FavoritesState {
  const FavoritesInitial();
}

class FavoritesLoading extends FavoritesState {
  const FavoritesLoading();
}

class FavoritesLoaded extends FavoritesState {
  final Set<String> favoriteAnalyses;
  final Map<String, Set<String>> favoriteAnalysisPoints;

  const FavoritesLoaded({
    required this.favoriteAnalyses,
    required this.favoriteAnalysisPoints,
  });

  @override
  List<Object> get props => [favoriteAnalyses, favoriteAnalysisPoints];

  bool isAnalysisFavorite(String analysisId) {
    return favoriteAnalyses.contains(analysisId);
  }

  bool isAnalysisPointFavorite(String analysisId, String pointId) {
    return favoriteAnalysisPoints[analysisId]?.contains(pointId) ?? false;
  }

  FavoritesLoaded copyWith({
    Set<String>? favoriteAnalyses,
    Map<String, Set<String>>? favoriteAnalysisPoints,
  }) {
    return FavoritesLoaded(
      favoriteAnalyses: favoriteAnalyses ?? this.favoriteAnalyses,
      favoriteAnalysisPoints: favoriteAnalysisPoints ?? this.favoriteAnalysisPoints,
    );
  }
}

class FavoritesError extends FavoritesState {
  final String message;

  const FavoritesError(this.message);

  @override
  List<Object> get props => [message];
}