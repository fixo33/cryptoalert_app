import 'package:bloc/bloc.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/features/pairs/domain/dto/pair_with_asset_image_dto.dart';
import 'package:tradevigil/features/pairs/domain/usecases/get_pairs_with_asset_image_usecase.dart';
import 'package:tradevigil/features/pairs/domain/usecases/search_pairs_with_asset_image_usecase.dart';
import 'package:tradevigil/shared/domain/models/data_request_params.dart';

abstract class PairSelectOptionsState {}

class PairSelectOptionsInitial extends PairSelectOptionsState {}

class PairSelectOptionsLoading extends PairSelectOptionsState {}

class PairSelectOptionsLoaded extends PairSelectOptionsState {
  final List<PairWithAssetImageDto> pairs;
  final int currentPage;
  final int totalPages;
  final bool hasReachedMax;
  PairSelectOptionsLoaded({
    required this.pairs,
    required this.currentPage,
    required this.totalPages,
    this.hasReachedMax = false,
  });
}

class PairSelectOptionsError extends PairSelectOptionsState {
  final String message;
  PairSelectOptionsError(this.message);
}

class PairSelectOptionsCubit extends Cubit<PairSelectOptionsState> {
  final GetPairsWithAssetImageUseCase getPairsWithAssetImageUseCase;
  final SearchPairsWithAssetImageUseCase searchPairsWithAssetImageUseCase;

  PairSelectOptionsCubit({
    required this.getPairsWithAssetImageUseCase,
    required this.searchPairsWithAssetImageUseCase,
  }) : super(PairSelectOptionsInitial());

  int _page = 1;
  static const int _limit = 1000;
  String? _lastBroker;
  String? _currentFilter;
  List<PairWithAssetImageDto> _allPairs = [];
  int _totalPages = 1;

  Future<PairSelectOptionsLoaded> loadPairs(String broker,
      {String? filter, bool refresh = false}) async {
    final isNewBroker = _lastBroker != broker;
    final isNewFilter = _currentFilter != filter;
    if (refresh || isNewBroker || isNewFilter) {
      _page = 1;
      _allPairs = [];
      _lastBroker = broker;
      _currentFilter = filter;
      if (!isClosed) emit(PairSelectOptionsLoading());
    }

    if (filter != null && filter.isNotEmpty) {
      // Búsqueda con filtro
      final params = PairSearchQueryDto(
        q: filter,
        brokerMarketType: broker,
        page: _page,
        limit: _limit,
      );
      final result = await searchPairsWithAssetImageUseCase(params);
      result.fold(
        (failure) => {
          if (!isClosed)
            emit(PairSelectOptionsError(_mapFailureToMessage(failure)))
        },
        (pageData) {
          if (_page == 1) {
            _allPairs = pageData.data;
          } else {
            _allPairs.addAll(pageData.data);
          }
          _totalPages = pageData.totalPages;
          final hasReachedMax = _page >= _totalPages;
          if (!isClosed) {
            emit(PairSelectOptionsLoaded(
              pairs: _allPairs,
              currentPage: _page,
              totalPages: _totalPages,
              hasReachedMax: hasReachedMax,
            ));
          }
        },
      );
    } else {
      // Listado normal
      final params = PairsPaginatedQueryDto(
        brokerMarket: broker,
        paginationQueryDto: PaginationQueryDto(
          page: _page,
          limit: _limit,
        ),
      );
      final result = await getPairsWithAssetImageUseCase(params);
      result.fold(
        (failure) => {
          if (!isClosed)
            emit(PairSelectOptionsError(_mapFailureToMessage(failure)))
        },
        (pageData) {
          if (_page == 1) {
            _allPairs = pageData.data;
          } else {
            _allPairs.addAll(pageData.data);
          }
          _totalPages = pageData.totalPages;
          final hasReachedMax = _page >= _totalPages;
          if (!isClosed) {
            emit(PairSelectOptionsLoaded(
              pairs: _allPairs,
              currentPage: _page,
              totalPages: _totalPages,
              hasReachedMax: hasReachedMax,
            ));
          }
        },
      );
    }

    if (state is PairSelectOptionsLoaded) {
      return (state as PairSelectOptionsLoaded);
    }

    return PairSelectOptionsLoaded(
      pairs: [],
      currentPage: 1,
      totalPages: 1,
      hasReachedMax: false,
    );
  }

  Future<PairSelectOptionsLoaded> loadMorePairs() async {
    final currentState = state;
    if (currentState is PairSelectOptionsLoaded &&
        !currentState.hasReachedMax) {
      _page++;
      await loadPairs(_lastBroker ?? '',
          filter: _currentFilter, refresh: false);
      if (state is PairSelectOptionsLoaded) {
        return (state as PairSelectOptionsLoaded);
      }
    }
    return currentState as PairSelectOptionsLoaded;
  }

  String _mapFailureToMessage(Failure failure) {
    return failure.errorMessage;
  }
}
