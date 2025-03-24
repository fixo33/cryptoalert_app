import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/core/utils/usecases/usecase.dart';
import 'package:crypto_alert/features/alerts/domain/models/alert.dart';
import 'package:crypto_alert/features/alerts/domain/repositories/abstract_alert_repository.dart';
import 'package:crypto_alert/shared/domain/models/data_request_params.dart';
import 'package:dartz/dartz.dart';

class GetUserHistoryAlertsPaginatedUseCase
    implements UseCase<PageListResponseDto<Alert>, PaginationQueryDto> {
  final AbstractAlertRepository alertRepository;

  GetUserHistoryAlertsPaginatedUseCase(this.alertRepository);

  @override
  Future<Either<Failure, PageListResponseDto<Alert>>> call(
      PaginationQueryDto params) async {
    // ...delegar al repositorio...
    return await alertRepository.getUserHistoryAlertsPaginated(params);
  }
}
