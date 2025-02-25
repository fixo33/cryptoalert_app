import 'package:crypto_alert/features/pairs/domain/models/pair.dart';

abstract class AbstractPairApi {
  Future<List<Pair>> findAllPairs();
  Future<Pair> findPairById(String id);
  Future<Pair> findPairByPair(String pairValue);
  String getAssetImageByName(String assetName);
}
