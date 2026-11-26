const Map<String, String> paTranslations = {
  // App Title
  'app_title': 'TomatoDoc (ٹماٹو ڈاک)',
  'app_sub_title': 'ٹماٹر دیاں بیماریاں لبھن دا نظام',

  // Common Navigation
  'nav_home': 'ہوم',
  'nav_scan': 'سکین',
  'step_detect': 'تشخیص',
  'step_treat': 'علاج',
  'step_scanning': 'سکین ہو رہیا اے...',
  'nav_library': 'بیماری گائیڈ',
  'nav_history': 'پرانا ریکارڈ',
  'nav_settings': 'سیٹنگز',

  // Auth Screens
  'login_title': 'جی آیاں نوں',
  'login_subtitle': 'ٹماٹر دے پتیاں دا تجزیہ تے ریکارڈ ویکھن لئی لاگ ان کرو',
  'email_label': 'ای میل ایڈریس',
  'email_hint': 'enter@email.com',
  'password_label': 'پاسورڈ',
  'password_hint': '••••••••',
  'confirm_password_label': 'پاسورڈ پکا کرو',
  'confirm_password_hint': '••••••••',
  'full_name_label': 'پورا ناں',
  'full_name_hint': 'جیویں: علی خان',
  'btn_login': 'لاگ ان کرو',
  'btn_register': 'کھاتا بناؤ',
  'no_account_prompt': 'کھاتا نئیں بنیا؟',
  'have_account_prompt': 'پہلاں توں کھاتا ہے؟',

  // Validation
  'err_email_required': 'ای میل ضروری اے',
  'err_email_invalid': 'صحیح ای میل لکھو',
  'err_password_required': 'پاسورڈ ضروری اے',
  'err_password_min': 'پاسورڈ گھٹو گھٹ 6 اکھراں دا ہووے',
  'err_password_mismatch': 'پاسورڈ رلدے نئیں پئے',
  'err_name_required': 'پورا ناں ضروری اے',

  // Home Dashboard
  'home_greeting': 'سلام جی،',
  'home_welcome': 'TomatoDoc وچ جی آیاں نوں',
  'home_hero_title': 'ٹماٹر دے پتیاں دیاں بیماریاں چیک کرو',
  'home_hero_subtitle': 'AI نال پتے چیک کرو تے فورا علاج پاؤ۔',
  'btn_start_diagnosis': 'بیماری چیک کرو',
  'quick_action_camera': 'کیمرہ',
  'quick_action_gallery': 'گیلری',
  'recent_diagnosis_title': 'ہنے چیک کیتے گئے پتے',
  'btn_view_all': 'سارے ویکھو',
  'no_recent_diagnoses': 'اجے تک کوئی ریکارڈ نئیں ملیا۔',
  'sample_leaves_title': 'سیمپل پتے (ٹیسٹ کرن لئی ٹچ کرو):',

  // Scan Screen
  'scan_title': 'ٹماٹر دا پتہ سکین کرو',
  'scan_instructions': 'ٹماٹر دے اک پتے دی صاف فوٹو کھچو یا گیلری توں چُنو۔',
  'btn_take_photo': 'فوٹو کھچو (Camera)',
  'btn_upload_gallery': 'گیلری چوں چُنو',
  'btn_change_image': 'فوٹو بدلو',
  'btn_analyze_leaf': 'پتہ چیک کرو (AI)',
  'supported_formats': 'فارمیٹ: JPG, PNG, WEBP',
  'quality_tip_title': 'چنگے نتیجے لئی:',
  'quality_tip_1': 'دھپ یا روشنی چنگی ہووے',
  'quality_tip_2': 'داغ والے حصے تے فوکس کرو',
  'quality_tip_3': 'دھندلی فوٹو توں بچو',

  // Analysis State
  'analyzing_title': 'AI تجزیہ کر ریا اے...',
  'analyzing_step_1': 'فوٹو اپلوڈ ہو رہی اے...',
  'analyzing_step_2': 'AI ماڈل بیماری لبھ ریا اے...',
  'analyzing_step_3': 'علاج تیار ہو ریا اے...',
  'please_wait': 'تھوڑا انتظار کرو جی',

  // Result Screen
  'result_title': 'تشخیص دا نتیجہ',
  'detected_disease': 'لبھی گئی بیماری',
  'ai_confidence': 'AI یقین (Confidence)',
  'severity_label': 'بیماری دی شدت',
  'disease_overview': 'بیماری دا ویروا',
  'symptoms_heading': 'خاص نشانیاں',
  'causes_heading': 'وجوہات',
  'btn_view_treatment': 'علاج دی گائیڈ ویکھو',
  'btn_save_result': 'ریکارڈ سانبھ لوو',
  'btn_scan_another': 'ہور پتہ چیک کرو',
  'top_predictions': 'دوجیاں امکانی بیماریاں',
  'btn_listen_audio': 'آواز چ سُنو 🔊',

  // Treatment Screen
  'treatment_title': 'علاج تے بچاؤ دے طریقے',
  'chemical_treatment': 'دوائی نال علاج',
  'organic_treatment': 'دیسی / قدرتی علاج',
  'dosage_instructions': 'دوائی دی مقدار تے طریقہ',
  'safety_precautions': 'حفاظتی تدبیراں',
  'prevention_heading': 'بچاؤ دے انتظام',
  'recommended_action': 'تجویز کیتا عمل',

  // History Screen
  'history_title': 'پرانا ریکارڈ (History)',
  'search_history_hint': 'کھوج کرو...',
  'filter_all': 'سارے',
  'today_group': 'اج',
  'yesterday_group': 'کل',
  'earlier_group': 'پہلاں دا',
  'empty_history': 'کوئی ریکارڈ نئیں ملیا۔',
  'empty_history_sub': 'پہلا پتہ چیک کرو۔',

  // Report Generation
  'report_title': 'تشخیص دی رپورٹ',
  'btn_generate_report': 'رپورٹ بناؤ',
  'btn_download_report': 'PDF ڈاؤنلوڈ کرو',
  'btn_share_report': 'شیئر کرو',
  'report_date': 'تریخ',
  'report_patient': 'کسان پروفائل',

  // Settings
  'settings_title': 'سیٹنگز',
  'account_section': 'کھاتا',
  'profile_label': 'پروفائل',
  'logout_label': 'لاگ آؤٹ',
  'language_section': 'بولی (Language)',
  'current_language': 'پنجابی',
  'switch_language': 'بولی چُنو',
  'app_info_section': 'ایپ بارے',
  'version_label': 'ورژن',
  'about_label': 'TomatoDoc بارے',
  'data_section': 'ڈیٹا مینجمنٹ',
  'clear_history_label': 'ریکارڈ صاف کرو',
  'confirm_clear_title': 'ریکارڈ مکاؤ؟',
  'confirm_clear_body': 'کی تسیں سارا ریکارڈ ڈیلیٹ کرنا چاہندے او؟',
  'btn_cancel': 'چھڈو',
  'btn_clear': 'مٹاؤ',

  // Dialogs & Messages
  'success_save': 'ریکارڈ کامیابی نال سانبھیا گیا!',
  'error_network': 'سرور نال رابطہ نئیں ہو سکیا۔',
  'error_invalid_image': 'صحیح فوٹو چُنو جی۔',
  'error_general': 'کوئی خرابی ہو گئی اے۔',

  // Voice Assistant
  'assistant_title': 'وائس اسسٹنٹ',
  'assistant_input_hint': 'اپنا سوال لکھو یا بولو…',
  'assistant_listening': 'سن رہیا ہاں… بولو',
  'assistant_empty': 'ٹماٹر دے پتیاں دیاں بیماریاں بارے پچھو — مائیک دباؤ تے بولو، یا تھلے لکھو۔',
  'assistant_mic_unavailable': 'ایس ڈیوائس تے مائیک دستیاب نہیں ہے۔',
};
