import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/core/utils/usecases/usecase.dart';
import 'package:crypto_alert/features/brokers/domain/dto/broker_select_option_with_image_dto.dart';
import 'package:crypto_alert/features/brokers/domain/repositories/abstract_broker_repository.dart';
import 'package:dartz/dartz.dart';

class GetBrokerSelectOptionsUseCase
    implements UseCase<List<BrokerSelectOptionWithImageDto>, NoParams> {
  final AbstractBrokerRepository brokerRepository;

  GetBrokerSelectOptionsUseCase(this.brokerRepository);

  @override
  Future<Either<Failure, List<BrokerSelectOptionWithImageDto>>> call(
      NoParams params) async {
    final brokerSelectOptionsResult =
        await brokerRepository.getBrokerSelectOptions();

    return brokerSelectOptionsResult.fold(
      (failure) => Left(failure),
      (brokerSelectOptions) async {
        final List<BrokerSelectOptionWithImageDto>
            brokerSelectOptionsWithImage = [];

        for (var option in brokerSelectOptions) {
          final brokerName = option.value.split('_').first;
          final imageResult =
              await brokerRepository.getBrokerImageByName(brokerName);

          await imageResult.fold(
            (failure) async =>
                Left(failure), // Propagate the failure if image retrieval fails
            (imageUrl) async {
              brokerSelectOptionsWithImage.add(
                BrokerSelectOptionWithImageDto(
                  value: option.value,
                  label: option.label,
                  imageUrl: imageUrl,
                ),
              );
            },
          );
        }

        return Right(brokerSelectOptionsWithImage);
      },
    );
  }
}
