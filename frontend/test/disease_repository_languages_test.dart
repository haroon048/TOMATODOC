import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/data/disease_repository.dart';
import 'package:frontend/models/disease_info.dart';

void main() {
  group('DiseaseRepository languages', () {
    const languages = ['en', 'ur', 'ur_roman', 'sd', 'pa', 'ps'];

    for (final lang in languages) {
      test('$lang returns all 11 diseases with complete content', () {
        final diseases = DiseaseRepository.getAllDiseases(lang);
        expect(diseases.length, 11);
        for (final disease in diseases) {
          expect(disease.displayName.isNotEmpty, true,
              reason: '$lang ${disease.key} displayName');
          expect(disease.description.isNotEmpty, true,
              reason: '$lang ${disease.key} description');
          expect(disease.symptoms.isNotEmpty, true,
              reason: '$lang ${disease.key} symptoms');
          expect(
              disease.symptoms.every((s) => s.isNotEmpty), true,
              reason: '$lang ${disease.key} empty symptom');
          expect(disease.recommendations.isNotEmpty, true,
              reason: '$lang ${disease.key} recommendations');
          expect(disease.prevention.isNotEmpty, true,
              reason: '$lang ${disease.key} prevention');
          expect(disease.chemicalTreatment.isNotEmpty, true,
              reason: '$lang ${disease.key} chemicalTreatment');
          expect(disease.organicTreatment.isNotEmpty, true,
              reason: '$lang ${disease.key} organicTreatment');
          expect(disease.dosageInstructions.isNotEmpty, true,
              reason: '$lang ${disease.key} dosageInstructions');
          expect(disease.safetyPrecautions.isNotEmpty, true,
              reason: '$lang ${disease.key} safetyPrecautions');
          expect(disease.classIndex,
              DiseaseRepository.classKeys.indexOf(disease.key));
        }
      });
    }

    test('non-English languages do not fall back to English names', () {
      for (final lang in ['ur', 'ur_roman', 'sd', 'pa', 'ps']) {
        final diseases = DiseaseRepository.getAllDiseases(lang);
        final english = DiseaseRepository.getAllDiseases('en');
        for (var i = 0; i < diseases.length; i++) {
          expect(diseases[i].displayName, isNot(english[i].displayName),
              reason: '$lang ${diseases[i].key} still English');
          expect(diseases[i].description, isNot(english[i].description),
              reason: '$lang ${diseases[i].key} description still English');
        }
      }
    });

    test('Pashto content uses no Arabic Yeh or Yeh Barree', () {
      final diseases = DiseaseRepository.getAllDiseases('ps');
      var sawPashtoYeh = false;
      for (final disease in diseases) {
        final fields = [
          disease.displayName,
          disease.description,
          ...disease.symptoms,
          ...disease.recommendations,
          ...disease.prevention,
          disease.chemicalTreatment,
          disease.organicTreatment,
          disease.dosageInstructions,
          ...disease.safetyPrecautions,
        ];
        for (final field in fields) {
          expect(field.contains('\u064A'), false,
              reason: 'ps ${disease.key} has Arabic Yeh U+064A: $field');
          expect(field.contains('\u06D2'), false,
              reason: 'ps ${disease.key} has Yeh Barree U+06D2: $field');
          if (field.contains('\u06D0') || field.contains('\u06CC')) {
            sawPashtoYeh = true;
          }
        }
      }
      expect(sawPashtoYeh, true,
          reason: 'ps block should contain Pashto Yeh U+06D0/U+06CC');
    });

    test('DiseaseInfo.fromRepository matches the localized repository entry',
        () {
      final info = DiseaseInfo.fromRepository(0, 'ur');
      final disease = DiseaseRepository.getDisease(0, 'ur');
      expect(info.displayName, disease.displayName);
      expect(info.description, disease.description);
      expect(info.treatment.chemicalTreatment, disease.chemicalTreatment);
      expect(info.treatment.dosageInstructions, disease.dosageInstructions);
      expect(info.treatment.safetyPrecautions, disease.safetyPrecautions);
    });
  });
}
