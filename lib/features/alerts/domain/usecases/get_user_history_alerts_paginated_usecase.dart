import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/core/utils/usecases/usecase.dart';
import 'package:crypto_alert/features/alerts/domain/models/alert.dart';
import 'package:crypto_alert/features/alerts/domain/models/alert_with_images_dto.dart';
import 'package:crypto_alert/features/alerts/domain/repositories/abstract_alert_repository.dart';
import 'package:crypto_alert/features/pairs/domain/repositories/abstract_pair_repository.dart';
import 'package:crypto_alert/shared/domain/models/data_request_params.dart';
import 'package:dartz/dartz.dart';

class GetUserHistoryAlertsPaginatedUseCase
    implements
        UseCase<PageListResponseDto<AlertWithImagesDto>, PaginationQueryDto> {
  final AbstractAlertRepository alertRepository;
  final AbstractPairRepository pairRepository;

  GetUserHistoryAlertsPaginatedUseCase(
      this.alertRepository, this.pairRepository);

  @override
  Future<Either<Failure, PageListResponseDto<AlertWithImagesDto>>> call(
      PaginationQueryDto params) async {
    // ...delegar al repositorio...
    final alertsEither =
        await alertRepository.getUserHistoryAlertsPaginated(params);

    return await alertsEither.fold(
      (failure) async => Left(failure),
      (pageData) async {
        final List<AlertWithImagesDto> dtos = [];
        // Para cada alerta se obtienen las urls de imagen usando el símbolo
        for (var alert in pageData.data) {
          final baseImageEither =
              await pairRepository.getBaseImageByPair(alert.symbol);
          final quoteImageEither =
              await pairRepository.getQuoteImageByPair(alert.symbol);
          final baseImageUrl = baseImageEither.fold((_) => '', (url) => url);
          final quoteImageUrl = quoteImageEither.fold((_) => '', (url) => url);
          dtos.add(
              AlertWithImagesDto.fromAlert(alert, baseImageUrl, quoteImageUrl));
        }
        final newPageData = PageListResponseDto<AlertWithImagesDto>(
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
