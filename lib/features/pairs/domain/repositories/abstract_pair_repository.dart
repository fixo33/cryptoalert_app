import 'package:tradevigil/features/pairs/domain/models/pair.dart';
import 'package:dartz/dartz.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/shared/domain/models/data_request_params.dart';

abstract class AbstractPairRepository {
  Future<Either<Failure, List<Pair>>> findAllPairs();
  Future<Either<Failure, Pair>> findPairById(String id);
  Future<Either<Failure, Pair>> findPairByPair(String pairValue);
  Future<Either<Failure, String>> getAssetImageByName(String name);

  // Nuevos métodos para obtener imágenes según pair
  Future<Either<Failure, String>> getBaseImageByPair(String pair);
  Future<Either<Failure, String>> getQuoteImageByPair(String pair);

  // Nuevo método para buscar por broker y mercado
  Future<Either<Failure, PageListResponseDto<Pair>>> findByBrokerAndMarket(
      String value, PaginationQueryDto paginationQueryDto);

  Future<Either<Failure, PageListResponseDto<Pair>>> searchPairs(
      PairSearchQueryDto queryDto);
}
