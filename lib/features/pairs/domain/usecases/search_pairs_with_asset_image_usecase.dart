import 'package:dartz/dartz.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/features/pairs/domain/dto/pair_with_asset_image_dto.dart';
import 'package:tradevigil/features/pairs/domain/repositories/abstract_pair_repository.dart';
import 'package:tradevigil/shared/domain/models/data_request_params.dart';

class SearchPairsWithAssetImageUseCase
    implements
        UseCase<PageListResponseDto<PairWithAssetImageDto>,
            PairSearchQueryDto> {
  final AbstractPairRepository repository;

  SearchPairsWithAssetImageUseCase(this.repository);

  @override
  Future<Either<Failure, PageListResponseDto<PairWithAssetImageDto>>> call(
      PairSearchQueryDto params) async {
    final pairsResult = await repository.searchPairs(params);
    return await pairsResult.fold((failure) async => Left(failure),
        (pageData) async {
      final dtos = <PairWithAssetImageDto>[];
      for (final pair in pageData.data) {
        final imageResult =
            await repository.getAssetImageByName(pair.baseAsset.symbol);
        if (imageResult.isLeft()) {
          return Left(imageResult.fold((l) => l, (_) => null)!);
        }
        final imageUrl = imageResult.getOrElse(() => '');
        dtos.add(
            PairWithAssetImageDto(pair: pair, baseAssetImageUrl: imageUrl));
      }
      final newPageData = PageListResponseDto<PairWithAssetImageDto>(
        data: dtos,
        totalPages: pageData.totalPages,
        page: pageData.page,
        limit: pageData.limit,
        total: pageData.total,
      );
      return Right(newPageData);
    });
  }
}
