class AppConstants {
  static const String appName = 'TOMATODOC';
  static const String appTagline = 'Tomato Disease Detection System';
  static const String appVersion = '1.0.0';
  
  // Storage Keys
  static const String keyAuthToken = 'auth_token';
  static const String keyUserData = 'user_data';
  static const String keyLanguage = 'selected_language';
  static const String keyDiagnosisHistory = 'diagnosis_history';
  static const String keyAssistantChatHistory = 'assistant_chat_history';
  static const String keyMyPlants = 'my_plants';
  static const String keyPlantReminders = 'plant_reminders';

  // Languages
  static const String langEnglish = 'en';
  static const String langUrdu = 'ur';
  static const String langRomanUrdu = 'ur_roman';
  static const String langSindhi = 'sd';
  static const String langPunjabi = 'pa';
  static const String langPashto = 'ps';

  // Supported Model Classes
  static const List<String> modelClasses = [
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
}
