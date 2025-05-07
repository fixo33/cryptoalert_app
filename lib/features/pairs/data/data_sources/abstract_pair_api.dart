import 'package:tradevigil/features/pairs/domain/models/pair.dart';
import 'package:tradevigil/shared/domain/models/data_request_params.dart';

abstract class AbstractPairApi {
  Future<List<Pair>> findAllPairs();
  Future<Pair> findPairById(String id);
  Future<Pair> findPairByPair(String pairValue);
  String getAssetImageByName(String assetName);

  // Nuevos métodos para los endpoints de imágenes
  Future<String> getBaseImageByPair(String pair);
  Future<String> getQuoteImageByPair(String pair);

  // Nuevo método para buscar por broker y mercado
  Future<PageListResponseDto<Pair>> findByBrokerAndMarket(
      String value, PaginationQueryDto paginationQueryDto);

  Future<PageListResponseDto<Pair>> searchPairs(PairSearchQueryDto queryDto);
}
