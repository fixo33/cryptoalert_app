import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

part 'favorites_event.dart';
part 'favorites_state.dart';

class FavoritesBloc extends Bloc<FavoritesEvent, FavoritesState> {
  static const String _favoritesKey = 'analysis_favorites';
  static const String _favoritePointsKey = 'analysis_points_favorites';

  FavoritesBloc() : super(const FavoritesInitial()) {
    on<LoadFavorites>(_onLoadFavorites);
    on<ToggleFavoriteAnalysis>(_onToggleFavoriteAnalysis);
    on<ToggleFavoriteAnalysisPoint>(_onToggleFavoriteAnalysisPoint);
    on<ClearFavorites>(_onClearFavorites);
  }

  Future<void> _onLoadFavorites(
    LoadFavorites event,
    Emitter<FavoritesState> emit,
  ) async {
    try {
      emit(const FavoritesLoading());

      final prefs = await SharedPreferences.getInstance();

      // Load favorite analyses
      final favoriteAnalysesJson = prefs.getStringList(_favoritesKey) ?? [];
      final favoriteAnalyses = favoriteAnalysesJson.toSet();

      // Load favorite analysis points
      final favoritePointsJson = prefs.getString(_favoritePointsKey) ?? '{}';
      final favoritePointsMap = json.decode(favoritePointsJson) as Map<String, dynamic>;

      final favoriteAnalysisPoints = <String, Set<String>>{};
      favoritePointsMap.forEach((analysisId, pointIds) {
        favoriteAnalysisPoints[analysisId] = Set<String>.from(pointIds as List);
      });

      emit(FavoritesLoaded(
        favoriteAnalyses: favoriteAnalyses,
        favoriteAnalysisPoints: favoriteAnalysisPoints,
      ));
    } catch (e) {
      emit(FavoritesError('Error loading favorites: $e'));
    }
  }

  Future<void> _onToggleFavoriteAnalysis(
    ToggleFavoriteAnalysis event,
    Emitter<FavoritesState> emit,
  ) async {
    if (state is FavoritesLoaded) {
      try {
        final currentState = state as FavoritesLoaded;
        final newFavoriteAnalyses = Set<String>.from(currentState.favoriteAnalyses);

        if (newFavoriteAnalyses.contains(event.analysisId)) {
          newFavoriteAnalyses.remove(event.analysisId);
        } else {
          newFavoriteAnalyses.add(event.analysisId);
        }

        // Save to SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList(_favoritesKey, newFavoriteAnalyses.toList());

        emit(currentState.copyWith(favoriteAnalyses: newFavoriteAnalyses));
      } catch (e) {
        emit(FavoritesError('Error toggling favorite analysis: $e'));
      }
    }
  }

  Future<void> _onToggleFavoriteAnalysisPoint(
    ToggleFavoriteAnalysisPoint event,
    Emitter<FavoritesState> emit,
  ) async {
    if (state is FavoritesLoaded) {
      try {
        final currentState = state as FavoritesLoaded;
        final newFavoriteAnalysisPoints = Map<String, Set<String>>.from(
          currentState.favoriteAnalysisPoints,
        );

        // Ensure analysis entry exists
        newFavoriteAnalysisPoints[event.analysisId] ??= <String>{};

        final analysisPoints = Set<String>.from(
          newFavoriteAnalysisPoints[event.analysisId]!,
        );

        if (analysisPoints.contains(event.pointId)) {
          analysisPoints.remove(event.pointId);
        } else {
          analysisPoints.add(event.pointId);
        }

        // Update or remove entry
        if (analysisPoints.isEmpty) {
          newFavoriteAnalysisPoints.remove(event.analysisId);
        } else {
          newFavoriteAnalysisPoints[event.analysisId] = analysisPoints;
        }

        // Save to SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        final favoritePointsMap = <String, List<String>>{};
        newFavoriteAnalysisPoints.forEach((analysisId, pointIds) {
          favoritePointsMap[analysisId] = pointIds.toList();
        });

        await prefs.setString(
          _favoritePointsKey,
          json.encode(favoritePointsMap),
        );

        emit(currentState.copyWith(
          favoriteAnalysisPoints: newFavoriteAnalysisPoints,
        ));
      } catch (e) {
        emit(FavoritesError('Error toggling favorite analysis point: $e'));
      }
    }
  }

  Future<void> _onClearFavorites(
    ClearFavorites event,
    Emitter<FavoritesState> emit,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_favoritesKey);
      await prefs.remove(_favoritePointsKey);

      emit(const FavoritesLoaded(
        favoriteAnalyses: <String>{},
        favoriteAnalysisPoints: <String, Set<String>>{},
      ));
    } catch (e) {
      emit(FavoritesError('Error clearing favorites: $e'));
    }
  }

  // Helper methods for easy access
  bool isAnalysisFavorite(String analysisId) {
    if (state is FavoritesLoaded) {
      return (state as FavoritesLoaded).isAnalysisFavorite(analysisId);
    }
    return false;
  }

  bool isAnalysisPointFavorite(String analysisId, String pointId) {
    if (state is FavoritesLoaded) {
      return (state as FavoritesLoaded).isAnalysisPointFavorite(analysisId, pointId);
    }
    return false;
  }
}