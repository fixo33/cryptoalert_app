import 'package:dartz/dartz.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';
import '../dto/pair_with_asset_image_dto.dart';
import '../repositories/abstract_pair_repository.dart';

class GetPairsWithAssetImageUseCase
    implements UseCase<List<PairWithAssetImageDto>, String> {
  final AbstractPairRepository repository;

  GetPairsWithAssetImageUseCase(this.repository);

  @override
  Future<Either<Failure, List<PairWithAssetImageDto>>> call(
      String value) async {
    // final pairsResult = await repository.findAllPairs();
    final pairsResult = await repository.findByBrokerAndMarket(value);
    return await pairsResult.fold((failure) async => Left(failure),
        (pairs) async {
      final dtos = <PairWithAssetImageDto>[];
      for (final pair in pairs) {
        final imageResult =
            await repository.getAssetImageByName(pair.baseAsset.symbol);
        if (imageResult.isLeft()) {
          return Left(imageResult.fold((l) => l, (_) => null)!);
        }
        final imageUrl = imageResult.getOrElse(() => '');
        dtos.add(
            PairWithAssetImageDto(pair: pair, baseAssetImageUrl: imageUrl));
      }
      return Right(dtos);
    });
  }
}
