import 'package:dartz/dartz.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/features/alert_history/domain/models/alert_history.dart';
import 'package:tradevigil/features/alert_history/domain/models/alert_history_with_images_dto.dart';
import 'package:tradevigil/features/alert_history/domain/repositories/alert_history_repository.dart';
import 'package:tradevigil/features/alerts/domain/models/alert_with_images_dto.dart';
import 'package:tradevigil/features/pairs/domain/repositories/abstract_pair_repository.dart';
import 'package:tradevigil/shared/domain/models/data_request_params.dart';

class GetAlertHistoryPaginatedUseCase
    implements
        UseCase<PageListResponseDto<AlertHistoryWithImagesDto>,
            PaginationQueryDto> {
  final AlertHistoryRepository repository;
  final AbstractPairRepository pairRepository;

  GetAlertHistoryPaginatedUseCase(this.repository, this.pairRepository);

  @override
  Future<Either<Failure, PageListResponseDto<AlertHistoryWithImagesDto>>> call(
      PaginationQueryDto params) async {
    final historyEither = await repository.getAlertHistoryPaginated(params);

    return await historyEither.fold(
      (failure) async => Left(failure),
      (pageData) async {
        final List<AlertHistoryWithImagesDto> dtos = [];
        for (var alertHistory in pageData.data) {
          final baseImageEither = await pairRepository
              .getBaseImageByPair(alertHistory.alert.symbol);
          final quoteImageEither = await pairRepository
              .getQuoteImageByPair(alertHistory.alert.symbol);
          final baseImageUrl = baseImageEither.fold((_) => '', (url) => url);
          final quoteImageUrl = quoteImageEither.fold((_) => '', (url) => url);
          final alertWithImages = AlertWithImagesDto.fromAlert(
            alertHistory.alert,
            baseImageUrl,
            quoteImageUrl,
          );
          dtos.add(AlertHistoryWithImagesDto.fromAlertHistory(
              alertHistory, alertWithImages));
        }
        final newPageData = PageListResponseDto<AlertHistoryWithImagesDto>(
          data: dtos,
          totalPages: pageData.totalPages,
          page: pageData.page,
          limit: pageData.limit,
          total: pageData.total,
        );
        return Right(newPageData);
      },
    );
  }
}
