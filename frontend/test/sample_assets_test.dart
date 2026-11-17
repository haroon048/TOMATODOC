import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('all 11 sample leaf assets load from the bundle', () async {
    const samples = [
      'Bacterial_Spot',
      'Early_Blight',
      'Healthy',
      'Late_Blight',
      'Leaf_Mold',
      'Powdery_Mildew',
      'Septoria_Leaf_Spot',
      'Spider_Mites',
      'Target_Spot',
      'Tomato_Mosaic_Virus',
      'Tomato_Yellow_Leaf_Curl_Virus',
    ];
    for (final key in samples) {
      final data = await rootBundle.load('assets/images/samples/$key.jpg');
      expect(data.lengthInBytes, greaterThan(1000), reason: key);
    }
  });
}
