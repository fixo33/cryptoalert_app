import 'package:dartz/dartz.dart';
import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/core/utils/usecases/usecase.dart';
import '../dto/pair_with_asset_image_dto.dart';
import '../repositories/abstract_pair_repository.dart';

class GetPairsWithAssetImageUseCase
    implements UseCase<List<PairWithAssetImageDto>, NoParams> {
  final AbstractPairRepository repository;

  GetPairsWithAssetImageUseCase(this.repository);

  @override
  Future<Either<Failure, List<PairWithAssetImageDto>>> call(
      NoParams params) async {
    final pairsResult = await repository.findAllPairs();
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
