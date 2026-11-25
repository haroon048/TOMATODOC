class LocalizedDisease {
  final int classIndex;
  final String key;
  final String displayName;
  final String severity;
  final String description;
  final List<String> symptoms;
  final List<String> recommendations;
  final List<String> prevention;
  final String chemicalTreatment;
  final String organicTreatment;
  final String dosageInstructions;
  final List<String> safetyPrecautions;

  const LocalizedDisease({
    required this.classIndex,
    required this.key,
    required this.displayName,
    required this.severity,
    required this.description,
    required this.symptoms,
    required this.recommendations,
    required this.prevention,
    required this.chemicalTreatment,
    required this.organicTreatment,
    required this.dosageInstructions,
    required this.safetyPrecautions,
  });
}

class DiseaseRepository {
  static const List<String> classKeys = [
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

  static LocalizedDisease getDisease(int classIndex, String langCode) {
    final safeIndex = (classIndex >= 0 && classIndex < classKeys.length) ? classIndex : 2;
    final key = classKeys[safeIndex];
    final lang = _normalizeLang(langCode);

    final langData = _database[lang];
    if (langData != null && langData.containsKey(key)) {
      return langData[key]!;
    }
    return _database['en']![key]!;
  }

  static List<LocalizedDisease> getAllDiseases(String langCode) {
    final lang = _normalizeLang(langCode);
    final langData = _database[lang] ?? _database['en']!;
    return classKeys.map((k) => langData[k] ?? _database['en']![k]!).toList();
  }

  static String _normalizeLang(String code) {
    if (code.startsWith('ur_roman')) return 'ur_roman';
    if (code.startsWith('ur')) return 'ur';
    if (code.startsWith('sd')) return 'sd';
    if (code.startsWith('pa')) return 'pa';
    if (code.startsWith('ps')) return 'ps';
    return 'en';
  }

  static final Map<String, Map<String, LocalizedDisease>> _database = {
    // ----------------------------------------------------
    // ENGLISH (en)
    // ----------------------------------------------------
    'en': {
      'Bacterial_Spot': const LocalizedDisease(
        classIndex: 0,
        key: 'Bacterial_Spot',
        displayName: 'Bacterial Spot',
        severity: 'Medium',
        description: 'A destructive bacterial disease causing dark water-soaked spots on tomato leaves and fruits.',
        symptoms: ['Small dark circular spots', 'Yellow halos around spots', 'Premature leaf drop'],
        recommendations: ['Prune severely infected leaves', 'Avoid overhead watering', 'Apply copper bactericide'],
        prevention: ['Use certified disease-free seeds', 'Rotate crops for 2 years', 'Disinfect pruning tools'],
        chemicalTreatment: 'Apply Copper Hydroxide or Copper Oxychloride with Mancozeb.',
        organicTreatment: 'Spray pure cold-pressed Neem oil (0.5%) or Bacillus subtilis bio-fungicide.',
        dosageInstructions: 'Copper Hydroxide: 2.5g per Liter of water every 7-10 days.',
        safetyPrecautions: ['Wear gloves and goggles.', 'Do not apply in hot midday sun.'],
      ),
      'Early_Blight': const LocalizedDisease(
        classIndex: 1,
        key: 'Early_Blight',
        displayName: 'Early Blight',
        severity: 'Medium',
        description: 'A common fungal infection producing dark concentric rings on older leaves first.',
        symptoms: ['Concentric target rings', 'Yellowing around spots', 'Lower leaf drop'],
        recommendations: ['Remove infected foliage immediately', 'Mulch soil surface', 'Improve airflow'],
        prevention: ['Practice 3-year crop rotation', 'Water at soil level via drip', 'Stake plants upright'],
        chemicalTreatment: 'Apply Chlorothalonil, Mancozeb, or Difenoconazole.',
        organicTreatment: 'Spray Copper Octanoate (Copper soap) or Trichoderma harzianum.',
        dosageInstructions: 'Chlorothalonil 75% WP: 2g per Liter of water.',
        safetyPrecautions: ['Wear N95 mask.', 'Observe 7-day pre-harvest interval.'],
      ),
      'Healthy': const LocalizedDisease(
        classIndex: 2,
        key: 'Healthy',
        displayName: 'Healthy Tomato Leaf',
        severity: 'None',
        description: 'The leaf is vigorous, free of visual disease symptoms, and in optimal growing health.',
        symptoms: ['Vibrant green color', 'Undamaged edges and veins', 'Sturdy structure'],
        recommendations: ['Maintain regular watering', 'Apply balanced NPK fertilizer', 'Inspect weekly for pests'],
        prevention: ['Ensure 6-8 hours sunlight daily', 'Well-drained soil', 'Keep weeds away'],
        chemicalTreatment: 'No chemical treatment needed.',
        organicTreatment: 'Apply compost tea every 2 weeks for vigor.',
        dosageInstructions: 'Balanced NPK (20-20-20): 2g/L monthly.',
        safetyPrecautions: ['Store fertilizers away from children.'],
      ),
      'Late_Blight': const LocalizedDisease(
        classIndex: 3,
        key: 'Late_Blight',
        displayName: 'Late Blight',
        severity: 'High',
        description: 'A fast-spreading, highly destructive oomycete disease causing rapid rotting of foliage and fruits.',
        symptoms: ['Large greasy water-soaked lesions', 'White fuzzy mold under leaves', 'Rapid foliage collapse'],
        recommendations: ['Isolate and destroy infected plants', 'Do not compost infected material', 'Spray systemic fungicide'],
        prevention: ['Plant certified resistant varieties', 'Eliminate volunteer potato plants', 'Ensure wide row spacing'],
        chemicalTreatment: 'Apply Metalaxyl 8% + Mancozeb 64% WP, or Cymoxanil.',
        organicTreatment: 'Fixed Copper Hydroxide spray (preventative before rain).',
        dosageInstructions: 'Metalaxyl + Mancozeb: 2.5g per Liter of water every 7 days.',
        safetyPrecautions: ['Disinfect pruning shears.', 'Wear protective suit and gloves.'],
      ),
      'Leaf_Mold': const LocalizedDisease(
        classIndex: 4,
        key: 'Leaf_Mold',
        displayName: 'Leaf Mold',
        severity: 'Medium',
        description: 'A fungal disease common in high humidity and tunnels causing velvety mold patches.',
        symptoms: ['Yellow spots on upper leaf surface', 'Olive velvety mold on underside', 'Leaves wither and drop'],
        recommendations: ['Increase ventilation', 'Prune lower foliage', 'Avoid overhead water'],
        prevention: ['Space plants 45-60cm apart', 'Water early in the morning'],
        chemicalTreatment: 'Apply Copper Hydroxide or Difenoconazole.',
        organicTreatment: 'Spray Potassium Bicarbonate or Neem oil.',
        dosageInstructions: 'Copper Hydroxide: 2g/L water on leaf undersides.',
        safetyPrecautions: ['Wear eye protection in greenhouses.'],
      ),
      'Powdery_Mildew': const LocalizedDisease(
        classIndex: 5,
        key: 'Powdery_Mildew',
        displayName: 'Powdery Mildew',
        severity: 'Medium',
        description: 'A fungal disease producing white powder-like coating on tomato foliage.',
        symptoms: ['White powdery fungal spots', 'Yellowing and browning of leaves', 'Reduced fruit yield'],
        recommendations: ['Spray at first sign of white spots', 'Remove heavily coated leaves'],
        prevention: ['Full sunlight location', 'Avoid excess nitrogen fertilizer'],
        chemicalTreatment: 'Apply Myclobutanil or Azoxystrobin.',
        organicTreatment: 'Baking Soda (5g/L + 2ml soap) or 1:9 milk-water spray.',
        dosageInstructions: 'Neem Oil: 5ml + 2ml soap per Liter weekly.',
        safetyPrecautions: ['Do not apply sulfur above 32°C.'],
      ),
      'Septoria_Leaf_Spot': const LocalizedDisease(
        classIndex: 6,
        key: 'Septoria_Leaf_Spot',
        displayName: 'Septoria Leaf Spot',
        severity: 'High',
        description: 'A widespread fungal disease causing numerous tiny circular spots with dark borders.',
        symptoms: ['Small circular spots with grey centers and dark margins', 'Black specks in center', 'Rapid bottom-up defoliation'],
        recommendations: ['Prune bottom 1 foot of foliage after fruit set', 'Collect and burn fallen leaves'],
        prevention: ['Never work in wet plants', 'Apply mulch', '2-year crop rotation'],
        chemicalTreatment: 'Apply Mancozeb 75% WP or Chlorothalonil.',
        organicTreatment: 'Liquid Copper Octanoate spray.',
        dosageInstructions: 'Mancozeb: 2.5g per Liter every 7-10 days.',
        safetyPrecautions: ['Wear dust mask during mixing.'],
      ),
      'Spider_Mites': const LocalizedDisease(
        classIndex: 7,
        key: 'Spider_Mites',
        displayName: 'Spider Mites',
        severity: 'Medium',
        description: 'Microscopic sap-sucking pests causing yellow stippling and fine webbing.',
        symptoms: ['Tiny yellow specks (stippling)', 'Fine webbing under leaves', 'Bronze scorched leaves'],
        recommendations: ['Spray underside with water jet', 'Apply targeted miticide prompt'],
        prevention: ['Maintain humidity in dry heat', 'Scout undersides weekly'],
        chemicalTreatment: 'Apply Abamectin 1.8% EC or Spiromesifen.',
        organicTreatment: 'Insecticidal soap or pure Neem oil.',
        dosageInstructions: 'Abamectin 1.8% EC: 0.5ml per Liter of water.',
        safetyPrecautions: ['Spray only late evening to protect bees.'],
      ),
      'Target_Spot': const LocalizedDisease(
        classIndex: 8,
        key: 'Target_Spot',
        displayName: 'Target Spot',
        severity: 'Medium',
        description: 'A fungal disease producing brown lesions with concentric rings on leaves and fruits.',
        symptoms: ['Brown target-like circular lesions', 'Broad leaf blight', 'Sunken dark fruit spots'],
        recommendations: ['Improve airflow by pruning', 'Apply fungicide early'],
        prevention: ['Ensure generous spacing', 'Keep field weed-free'],
        chemicalTreatment: 'Apply Azoxystrobin 23% SC or Difenoconazole.',
        organicTreatment: 'Copper soap or Bio-fungicide Streptomyces.',
        dosageInstructions: 'Azoxystrobin: 1ml per Liter every 10-14 days.',
        safetyPrecautions: ['Store chemicals in locked cabinet.'],
      ),
      'Tomato_Mosaic_Virus': const LocalizedDisease(
        classIndex: 9,
        key: 'Tomato_Mosaic_Virus',
        displayName: 'Tomato Mosaic Virus',
        severity: 'High',
        description: 'A persistent viral disease causing mottled foliage, distortion, and stunted growth.',
        symptoms: ['Mottled light/dark green patterns', 'Fern-like shoestring leaves', 'Internal fruit browning'],
        recommendations: ['Uproot and burn infected plants immediately', 'Wash hands with soap before touching healthy plants'],
        prevention: ['Strictly prohibit tobacco smoking/chewing near crop', 'Disinfect tools in 10% bleach'],
        chemicalTreatment: 'No chemical cure exists for viral infections.',
        organicTreatment: 'Milk spray (20% skim milk) as preventative barrier.',
        dosageInstructions: 'Eradicate infected plants immediately.',
        safetyPrecautions: ['Wear disposable gloves.'],
      ),
      'Tomato_Yellow_Leaf_Curl_Virus': const LocalizedDisease(
        classIndex: 10,
        key: 'Tomato_Yellow_Leaf_Curl_Virus',
        displayName: 'Tomato Yellow Leaf Curl Virus',
        severity: 'High',
        description: 'A devastating virus spread by whiteflies causing severe leaf curling and zero fruit yield.',
        symptoms: ['Severe upward curling of leaves', 'Yellow leaf margins', 'Stunted growth and flower drop'],
        recommendations: ['Control whiteflies immediately', 'Remove infected young plants', 'Install yellow sticky traps'],
        prevention: ['Use 50-mesh insect netting', 'Plant TYLCV-resistant hybrids'],
        chemicalTreatment: 'Apply Imidacloprid 17.8% SL or Acetamiprid.',
        organicTreatment: 'Yellow Sticky Traps + Neem oil (1%) spray.',
        dosageInstructions: 'Imidacloprid: 0.5ml per Liter at first whitefly sighting.',
        safetyPrecautions: ['Do not spray during full bloom to protect honeybees.'],
      ),
    },

    // ----------------------------------------------------
    // ROMAN URDU (ur_roman)
    // ----------------------------------------------------
    'ur_roman': {
      'Bacterial_Spot': const LocalizedDisease(
        classIndex: 0,
        key: 'Bacterial_Spot',
        displayName: 'Bacterial Spot (Bacteria Ke Daagh)',
        severity: 'Medium',
        description: 'Bacteria ki bemari jis se paton aur phalon par gehre kaale dhabbe ban jatay hain.',
        symptoms: ['Paton par chotey kaale dhabbe', 'Dhabon ke gird peela daera', 'Paton ka girna'],
        recommendations: ['Ziada mutasira patay kaat dein', 'Ooper se paani na dalein', 'Copper spray karein'],
        prevention: ['Saaf beej istemal karein', 'Faslon ka her pher karein'],
        chemicalTreatment: 'Copper Hydroxide ya Copper Oxychloride spray karein.',
        organicTreatment: 'Neem oil spray (0.5%) karein.',
        dosageInstructions: 'Copper Hydroxide: 2.5g per Liter paani.',
        safetyPrecautions: ['Dastanay aur chashma pehnein.'],
      ),
      'Early_Blight': const LocalizedDisease(
        classIndex: 1,
        key: 'Early_Blight',
        displayName: 'Early Blight (Pehle Ka Jhulsaao)',
        severity: 'Medium',
        description: 'Fungus ki bemari jis mein paton par nishaney jaise halqay bante hain.',
        symptoms: ['Gol nishanedar dhabbe', 'Patay ka peela hona', 'Purane paton ka girna'],
        recommendations: ['Mutasira patay kaat kar door phenk dein', 'Mulch karein'],
        prevention: ['3 saala crop rotation karein', 'Jaron mein paani dein'],
        chemicalTreatment: 'Mancozeb 75% WP spray karein.',
        organicTreatment: 'Copper soap ya Trichoderma bio-agent.',
        dosageInstructions: 'Mancozeb: 2g per Liter paani.',
        safetyPrecautions: ['Mask pehan kar spray karein.'],
      ),
      'Healthy': const LocalizedDisease(
        classIndex: 2,
        key: 'Healthy',
        displayName: 'Healthy (Sehatmand Poda)',
        severity: 'None',
        description: 'Yeh tamatar ka patta bilkul sehatmand aur bemarion se paak hai.',
        symptoms: ['Chamakdar gehra sabz rang', 'Saaf patay', 'Behtareen sehat'],
        recommendations: ['Waqt par paani dein', 'NPK khaad dalein', 'Hafta war check karein'],
        prevention: ['Paani khara na hone dein', 'Dhoop zaroori hai'],
        chemicalTreatment: 'Kisi chemical ki zaroorat nahi hai.',
        organicTreatment: 'Compost tea har 15 din baad dalein.',
        dosageInstructions: 'NPK: 2g/L mahana.',
        safetyPrecautions: ['Khaad ko bachon se door rakhein.'],
      ),
      'Late_Blight': const LocalizedDisease(
        classIndex: 3,
        key: 'Late_Blight',
        displayName: 'Late Blight (Kala Jhulsaao)',
        severity: 'High',
        description: 'Nihayat khatarnak bemari jo dino mein poora poda aur phal gala kar kala kar deti hai.',
        symptoms: ['Geelay kaale dhabbe', 'Paton ke neechay sufaid phaphondi', 'Pode ka sookh jana'],
        recommendations: ['Mutasira pode foran jala dein', 'Baqi podon par emergency spray karein'],
        prevention: ['Resistant beej ugayein', 'Aas paas aloo ke pode na hon'],
        chemicalTreatment: 'Metalaxyl + Mancozeb (2.5g/L) foran spray karein.',
        organicTreatment: 'Fixed copper spray barish se pehle.',
        dosageInstructions: 'Metalaxyl + Mancozeb: 2.5g per Liter paani.',
        safetyPrecautions: ['Gloves pehan kar spray karein.'],
      ),
      'Leaf_Mold': const LocalizedDisease(
        classIndex: 4,
        key: 'Leaf_Mold',
        displayName: 'Leaf Mold (Paton Ka Fungal Mold)',
        severity: 'Medium',
        description: 'Ziada nami aur tunnel mein phaphondi bananay wali bemari.',
        symptoms: ['Ooper peele dhabbe', 'Neechay makhmali mold', 'Paton ka girna'],
        recommendations: ['Tunnel mein hawa ka guzar barhayein', 'Nichle patay kaat dein'],
        prevention: ['Podon mein 45-60cm fasla rakhein'],
        chemicalTreatment: 'Copper Hydroxide spray karein.',
        organicTreatment: 'Neem oil spray karein.',
        dosageInstructions: 'Copper Hydroxide: 2g per Liter.',
        safetyPrecautions: ['Chashma pehan kar spray karein.'],
      ),
      'Powdery_Mildew': const LocalizedDisease(
        classIndex: 5,
        key: 'Powdery_Mildew',
        displayName: 'Powdery Mildew (Sufaid Powder)',
        severity: 'Medium',
        description: 'Paton par sufaid aatay jaisa powder jam jata hai.',
        symptoms: ['Sufaid powder ke dhabbe', 'Paton ka peela parna', 'Phal kam banna'],
        recommendations: ['Sufaid daagh dekhte hi spray karein', 'Mutasira patay kaat dein'],
        prevention: ['Dhoop wali jagah poda lagayein'],
        chemicalTreatment: 'Myclobutanil spray karein.',
        organicTreatment: '1 hissa doodh 9 hissay paani ya Meetha Soda.',
        dosageInstructions: 'Neem Oil: 5ml + 2ml soap per Liter.',
        safetyPrecautions: ['Tez dhoop mein spray na karein.'],
      ),
      'Septoria_Leaf_Spot': const LocalizedDisease(
        classIndex: 6,
        key: 'Septoria_Leaf_Spot',
        displayName: 'Septoria Leaf Spot (Chotey Gol Daagh)',
        severity: 'High',
        description: 'Paton par beshumar chotey kaale dhabbe jo paton ko jhaar dete hain.',
        symptoms: ['Beshumar chotey dhabbe', 'Dhabon mein kaale nuqtay', 'Nichle paton ka girna'],
        recommendations: ['Pehle phal ke baad neechay ke patay kaat dein'],
        prevention: ['Geelay podon mein kaam na karein'],
        chemicalTreatment: 'Mancozeb 75% WP spray karein.',
        organicTreatment: 'Liquid copper spray.',
        dosageInstructions: 'Mancozeb: 2.5g per Liter.',
        safetyPrecautions: ['Mask zaroor pehnein.'],
      ),
      'Spider_Mites': const LocalizedDisease(
        classIndex: 7,
        key: 'Spider_Mites',
        displayName: 'Spider Mites (Laal Makrri)',
        severity: 'Medium',
        description: 'Barik keeray jo paton ka ras choostay hain aur jaala banatay hain.',
        symptoms: ['Barik peele nuqtay', 'Paton ke neechay jaala', 'Paton ka sookhna'],
        recommendations: ['Paton ke neechay paani ke pressure se dho lein', 'Miticide spray karein'],
        prevention: ['Garam mausam mein nami rakhein'],
        chemicalTreatment: 'Abamectin 1.8% EC spray karein.',
        organicTreatment: 'Neem oil spray karein.',
        dosageInstructions: 'Abamectin: 0.5ml per Liter paani.',
        safetyPrecautions: ['Shaam ko spray karein.'],
      ),
      'Target_Spot': const LocalizedDisease(
        classIndex: 8,
        key: 'Target_Spot',
        displayName: 'Target Spot (Gol Daeron Wale Daagh)',
        severity: 'Medium',
        description: 'Paton aur phalon par baray gol daeron wale dhabbe.',
        symptoms: ['Bhoorey gol dhabbe', 'Paton ka jhulasna', 'Phalon par daagh'],
        recommendations: ['Hawa ka rasta banayein', 'Fungicide spray karein'],
        prevention: ['Khula fasla rakhein'],
        chemicalTreatment: 'Azoxystrobin spray karein.',
        organicTreatment: 'Copper soap spray karein.',
        dosageInstructions: '1ml per Liter har 10-14 din baad.',
        safetyPrecautions: ['Dawa ko mehfooz jagah rakhein.'],
      ),
      'Tomato_Mosaic_Virus': const LocalizedDisease(
        classIndex: 9,
        key: 'Tomato_Mosaic_Virus',
        displayName: 'Mosaic Virus (Chitkabra Virus)',
        severity: 'High',
        description: 'Khatarnak virus jo paton ko badshakal aur qad chota kar deta hai.',
        symptoms: ['Chitkabra pattern', 'Paton ka murjana', 'Phal ka andar se kala hona'],
        recommendations: ['Mutasira pode foran ukhaar kar jala dein', 'Hath sabun se dho lein'],
        prevention: ['Khet mein tambaku noshi bilkul band karein'],
        chemicalTreatment: 'Virus ka koi chemical ilaaj nahi hai.',
        organicTreatment: 'Skim milk (20%) spray ehtiyatan karein.',
        dosageInstructions: 'Poda ukhaar kar safai rakhein.',
        safetyPrecautions: ['Gloves pehan kar mutasira poda nikalain.'],
      ),
      'Tomato_Yellow_Leaf_Curl_Virus': const LocalizedDisease(
        classIndex: 10,
        key: 'Tomato_Yellow_Leaf_Curl_Virus',
        displayName: 'Yellow Leaf Curl Virus (Pata Marorr Virus)',
        severity: 'High',
        description: 'Sufaid makhi se phailne wala virus jo paton ko ulat kar peela kar deta hai.',
        symptoms: ['Paton ka ooper pyala ban kar murna', 'Kinaron ka peela hona', 'Phal na lagna'],
        recommendations: ['Sufaid makhi (Whitefly) ko khatam karein', 'Yellow Sticky Traps lagayein'],
        prevention: ['Nursery par 50-mesh jaali lagayein'],
        chemicalTreatment: 'Imidacloprid 17.8% SL spray karein.',
        organicTreatment: 'Yellow traps + Neem oil spray.',
        dosageInstructions: 'Imidacloprid: 0.5ml per Liter paani.',
        safetyPrecautions: ['Phool khilne par spray na karein.'],
      ),
    },
  };

  static const Map<String, String> _urSpeechLines = {
    'Bacterial_Spot':
        'بیکٹیریل اسپاٹ۔ بیکٹیریا کی بیماری جس سے پتوں اور پھلوں پر گہرے کالے دھبے بن جاتے ہیں۔',
    'Early_Blight':
        'ایرلی بلائٹ۔ فنگس کی بیماری جس میں پتوں پر نشانے جیسے حلقے بنتے ہیں۔',
    'Healthy':
        'صحت مند پودا۔ یہ ٹماٹر کا پتا بالکل صحت مند اور بیماریوں سے پاک ہے۔',
    'Late_Blight':
        'لیٹ بلائٹ۔ نہایت خطرناک بیماری جو دنوں میں پورا پودا اور پھل گلا کر کالا کر دیتی ہے۔',
    'Leaf_Mold':
        'لیف مولڈ۔ زیادہ نمی اور ٹنل میں پھپھوندی بنانے والی بیماری۔',
    'Powdery_Mildew':
        'پاؤڈری ملڈیو۔ پتوں پر سفید آٹے جیسا پاؤڈر جم جاتا ہے۔',
    'Septoria_Leaf_Spot':
        'سیپٹوریا لیف اسپاٹ۔ پتوں پر بے شمار چھوٹے کالے دھبے جو پتوں کو جھاڑ دیتے ہیں۔',
    'Spider_Mites':
        'اسپائیڈر مائٹس۔ باریک کیڑے جو پتوں کا رس چوستے ہیں اور جالا بناتے ہیں۔',
    'Target_Spot':
        'ٹارگٹ اسپاٹ۔ پتوں اور پھلوں پر بڑے گول دائروں والے دھبے۔',
    'Tomato_Mosaic_Virus':
        'موزیک وائرس۔ خطرناک وائرس جو پتوں کو بدشکل اور قد چھوٹا کر دیتا ہے۔',
    'Tomato_Yellow_Leaf_Curl_Virus':
        'یلو لیف کرل وائرس۔ سفید مکھی سے پھیلنے والا وائرس جو پتوں کو الٹ کر پیلا کر دیتا ہے۔',
  };

  static String urSpeechLine(int classIndex) {
    final safeIndex =
        (classIndex >= 0 && classIndex < classKeys.length) ? classIndex : 2;
    return _urSpeechLines[classKeys[safeIndex]] ?? _urSpeechLines['Healthy']!;
  }

  static String speechText(int classIndex, String langCode) {
    if (langCode.startsWith('ur')) return urSpeechLine(classIndex);
    final disease = getDisease(classIndex, 'en');
    return '${disease.displayName}. ${disease.description}';
  }

  static String speechVoice(String langCode) {
    if (langCode.startsWith('ur')) return 'ur-PK';
    return 'en-US';
  }
}
