import '../core/data/disease_repository.dart';

class TreatmentDetails {
  final String chemicalTreatment;
  final String organicTreatment;
  final String dosageInstructions;
  final List<String> safetyPrecautions;

  const TreatmentDetails({
    required this.chemicalTreatment,
    required this.organicTreatment,
    required this.dosageInstructions,
    required this.safetyPrecautions,
  });

  factory TreatmentDetails.fromLocalized(LocalizedDisease disease) {
    return TreatmentDetails(
      chemicalTreatment: disease.chemicalTreatment,
      organicTreatment: disease.organicTreatment,
      dosageInstructions: disease.dosageInstructions,
      safetyPrecautions: disease.safetyPrecautions,
    );
  }
}

class DiseaseInfo {
  final String key;
  final String displayName;
  final String severity;
  final String description;
  final List<String> symptoms;
  final List<String> recommendations;
  final List<String> prevention;
  final TreatmentDetails treatment;

  const DiseaseInfo({
    required this.key,
    required this.displayName,
    required this.severity,
    required this.description,
    required this.symptoms,
    required this.recommendations,
    required this.prevention,
    required this.treatment,
  });

  factory DiseaseInfo.fromLocalized(LocalizedDisease disease) {
    return DiseaseInfo(
      key: disease.key,
      displayName: disease.displayName,
      severity: disease.severity,
      description: disease.description,
      symptoms: disease.symptoms,
      recommendations: disease.recommendations,
      prevention: disease.prevention,
      treatment: TreatmentDetails.fromLocalized(disease),
    );
  }

  factory DiseaseInfo.fromRepository(int classIndex, String langCode) {
    return DiseaseInfo.fromLocalized(
      DiseaseRepository.getDisease(classIndex, langCode),
    );
  }

  static const Map<String, TreatmentDetails> defaultTreatments = {
    'Bacterial_Spot': TreatmentDetails(
      chemicalTreatment: 'Apply Copper-based bactericides (Copper Hydroxide or Copper Sulfate) early in the morning.',
      organicTreatment: 'Spray diluted Neem oil spray or garlic extract solution onto upper and lower leaf surfaces.',
      dosageInstructions: 'Copper Bactericide: 2.5g per Liter of water. Apply every 7-10 days during humid weather.',
      safetyPrecautions: [
        'Wear protective eye goggles and rubber gloves when spraying chemical bactericides.',
        'Do not apply during peak midday sun to avoid leaf scorch.',
        'Keep livestock and pets away from freshly sprayed areas.'
      ],
    ),
    'Early_Blight': TreatmentDetails(
      chemicalTreatment: 'Use Chlorothalonil, Mancozeb, or Difenoconazole fungicides.',
      organicTreatment: 'Spray Copper Fungicide or Bio-fungicides containing Bacillus subtilis.',
      dosageInstructions: 'Chlorothalonil 75% WP: 2g per Liter of water. Spray thoroughly at first sign of circular lesions.',
      safetyPrecautions: [
        'Maintain a 7-day pre-harvest interval after chemical spray.',
        'Avoid breathing in spray mist; use an N95 respirator mask.',
        'Wash hands thoroughly after handling fungicides.'
      ],
    ),
    'Healthy': TreatmentDetails(
      chemicalTreatment: 'No chemical treatment required.',
      organicTreatment: 'Maintain balanced compost tea application once a month.',
      dosageInstructions: 'Standard balanced N-P-K fertilizer according to crop growth phase.',
      safetyPrecautions: [
        'Inspect plants weekly for early signs of pest or fungal activity.',
        'Maintain proper soil drainage and weed control.'
      ],
    ),
    'Late_Blight': TreatmentDetails(
      chemicalTreatment: 'Apply Systemic Fungicides such as Metalaxyl + Mancozeb or Cymoxanil immediately.',
      organicTreatment: 'Fixed copper hydroxide sprays can reduce rate of spread if caught very early.',
      dosageInstructions: 'Metalaxyl 8% + Mancozeb 64% WP: 2.5g per Liter of water every 7 days.',
      safetyPrecautions: [
        'Highly contagious: destroy severely infected plants away from the garden.',
        'Wear full protective clothing and wash equipment after handling infected plants.',
        'Avoid working in wet fields to prevent spore dispersion.'
      ],
    ),
    'Leaf_Mold': TreatmentDetails(
      chemicalTreatment: 'Apply Copper fungicides or Sulfur-based sprays.',
      organicTreatment: 'Spray Potassium Bicarbonate or Bio-fungicide sprays.',
      dosageInstructions: 'Copper Hydroxide: 2g per Liter of water, focusing on undersides of leaves.',
      safetyPrecautions: [
        'Improve greenhouse ventilation immediately.',
        'Avoid contact with eyes when spraying sulfur preparations.'
      ],
    ),
    'Powdery_Mildew': TreatmentDetails(
      chemicalTreatment: 'Apply Myclobutanil, Penconazole, or Potassium Bicarbonate sprays.',
      organicTreatment: 'Spray 1 part Milk mixed with 9 parts Water or Neem oil emulsion.',
      dosageInstructions: 'Neem Oil: 5ml + 2ml liquid soap per Liter of water. Spray weekly.',
      safetyPrecautions: [
        'Do not combine sulfur with oil-based sprays within 30 days.',
        'Wear gloves and protective apron during application.'
      ],
    ),
    'Septoria_Leaf_Spot': TreatmentDetails(
      chemicalTreatment: 'Apply Mancozeb, Chlorothalonil, or Copper-based fungicides.',
      organicTreatment: 'Remove affected lower foliage; apply Liquid Copper spray or Baking Soda solution.',
      dosageInstructions: 'Mancozeb 75% WP: 2.5g per Liter of water. Repeat every 7 to 14 days.',
      safetyPrecautions: [
        'Prune lower 12 inches of leaves to prevent soil splash spores.',
        'Dispose of infected foliage in trash, never in compost.'
      ],
    ),
    'Spider_Mites': TreatmentDetails(
      chemicalTreatment: 'Apply Abamectin or Spiromesifen miticide formulations.',
      organicTreatment: 'Apply Insecticidal Soap, Neem Oil, or release Predatory Mites (Phytoseiulus persimilis).',
      dosageInstructions: 'Abamectin 1.8% EC: 0.5ml per Liter of water. Spray undersides of leaves.',
      safetyPrecautions: [
        'Rotate miticide classes to prevent resistance build-up.',
        'Keep out of reach of children and water supply sources.'
      ],
    ),
    'Target_Spot': TreatmentDetails(
      chemicalTreatment: 'Apply Chlorothalonil or Azoxystrobin fungicides.',
      organicTreatment: 'Apply Bio-fungicides containing Streptomyces lydicus or Copper octanoate.',
      dosageInstructions: 'Azoxystrobin 23% SC: 1ml per Liter of water every 10-14 days.',
      safetyPrecautions: [
        'Wear chemical-resistant gloves during preparation.',
        'Store fungicides in original labeled containers in a locked cabinet.'
      ],
    ),
    'Tomato_Mosaic_Virus': TreatmentDetails(
      chemicalTreatment: 'No chemical cure exists for viral plant infections.',
      organicTreatment: 'Remove and destroy infected plants immediately to prevent spread to adjacent crops.',
      dosageInstructions: 'N/A - Focus on vector management and sanitation.',
      safetyPrecautions: [
        'Wash hands and disinfect tools with 10% household bleach solution between plants.',
        'Do not smoke or use tobacco products near tomato plants as virus spreads via hands.'
      ],
    ),
    'Tomato_Yellow_Leaf_Curl_Virus': TreatmentDetails(
      chemicalTreatment: 'No direct viral cure. Spray Imidacloprid or Acetamiprid to control Whitefly vectors.',
      organicTreatment: 'Install Yellow Sticky Traps and cover plants with fine insect mesh (50-mesh net).',
      dosageInstructions: 'Imidacloprid 17.8% SL: 0.5ml per Liter of water for whitefly vector control.',
      safetyPrecautions: [
        'Protect pollinators: do not spray systemic insecticides during peak bloom.',
        'Wear face mask and gloves during application.'
      ],
    ),
  };
}
