import 'package:crypto_alert/features/pairs/domain/models/pair.dart';

class PairWithAssetImageDto {
  final Pair pair;
  final String baseAssetImageUrl;

  PairWithAssetImageDto({
    required this.pair,
    required this.baseAssetImageUrl,
  });
}
