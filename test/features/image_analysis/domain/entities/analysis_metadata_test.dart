import 'package:flutter_test/flutter_test.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/analysis_metadata.dart';

void main() {
  test('AnalysisMetadata fromJson and toJson roundtrip', () {
    final json = {
      'processingTimeMs': 123,
      'quotaConsumed': 5,
      'modelVersion': 'v1.0',
      'additionalData': {'foo': 'bar'},
    };

    final meta = AnalysisMetadata.fromJson(json);

    expect(meta.processingTimeMs, 123);
    expect(meta.quotaConsumed, 5);
    expect(meta.modelVersion, 'v1.0');
    expect(meta.additionalData?['foo'], 'bar');

    final out = meta.toJson();
    expect(out['processingTimeMs'], 123);
    expect(out['quotaConsumed'], 5);
    expect(out['modelVersion'], 'v1.0');
    expect(out['additionalData']['foo'], 'bar');
  });
}
