import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/data/disease_repository.dart';

void main() {
  group('DiseaseRepository', () {
    test('has 11 classes: 10 diseases + Healthy', () {
      expect(DiseaseRepository.classKeys.length, 11);
      expect(DiseaseRepository.classKeys, contains('Healthy'));
      expect(DiseaseRepository.classKeys, contains('Powdery_Mildew'));
    });

    test('getAllDiseases returns one entry per class with a display name', () {
      final diseases = DiseaseRepository.getAllDiseases('en');
      expect(diseases.length, 11);
      for (final disease in diseases) {
        expect(disease.displayName.isNotEmpty, true);
        expect(disease.symptoms.isNotEmpty, true);
      }
    });

    test('unknown language falls back to English content', () {
      final disease = DiseaseRepository.getDisease(0, 'xx');
      expect(disease.displayName, 'Bacterial Spot');
    });

    test('out-of-range index falls back to Healthy (index 2)', () {
      final disease = DiseaseRepository.getDisease(99, 'en');
      expect(disease.key, 'Healthy');
    });
  });
}
