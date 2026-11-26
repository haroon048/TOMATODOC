const Map<String, String> psTranslations = {
  // App Title
  'app_title': 'ټماټو ډاک (TomatoDoc)',
  'app_sub_title': 'د رومیانو د ناروغیو د تشخیص نظام',

  // Common Navigation
  'nav_home': 'کور',
  'nav_scan': 'سکین',
  'step_detect': 'تشخیص',
  'step_treat': 'درملنه',
  'step_scanning': 'سکین کېږي...',
  'nav_library': 'د ناروغیو لارښود',
  'nav_history': 'تاریخچه',
  'nav_settings': 'تنظیمات',

  // Auth Screens
  'login_title': 'ښه راغلاست',
  'login_subtitle': 'د رومیانو د پاڼو د ارزونې او ریکارډ لپاره ننوځئ',
  'email_label': 'برېښنالیک پته',
  'email_hint': 'enter@email.com',
  'password_label': 'پټنوم (پاسورډ)',
  'password_hint': '••••••••',
  'confirm_password_label': 'پټنوم تایید کړئ',
  'confirm_password_hint': '••••••••',
  'full_name_label': 'بشپړ نوم',
  'full_name_hint': 'لکه: علی خان',
  'btn_login': 'ننوتل',
  'btn_register': 'حساب جوړول',
  'no_account_prompt': 'حساب نه لرئ؟',
  'have_account_prompt': 'مخکې حساب لرئ؟',

  // Validation
  'err_email_required': 'برېښنالیک اړین دی',
  'err_email_invalid': 'سم برېښنالیک داخل کړئ',
  'err_password_required': 'پاسورډ اړین دی',
  'err_password_min': 'پاسورډ باید لږترلږه ۶ توری وی',
  'err_password_mismatch': 'پاسورډونه سره سمون نه خوری',
  'err_name_required': 'بشپړ نوم اړین دی',

  // Home Dashboard
  'home_greeting': 'سلامونه،',
  'home_welcome': 'ټماټو ډاک ته ښه راغلاست',
  'home_hero_title': 'د رومیانو د پاڼو ناروغی معلومه کړئ',
  'home_hero_subtitle': 'د AI په مرسته پاڼې وارزوئ او سمدستی درملنه ترلاسه کړئ.',
  'btn_start_diagnosis': 'ناروغی وګورئ',
  'quick_action_camera': 'کیمره',
  'quick_action_gallery': 'ګالری',
  'recent_diagnosis_title': 'وروستۍ کتل شوې پاڼې',
  'btn_view_all': 'ټول وګورئ',
  'no_recent_diagnoses': 'تر اوسه کوم ریکارډ نشته.',
  'sample_leaves_title': 'د نمونې پاڼې (د ازموینې لپاره لمس کړئ):',

  // Scan Screen
  'scan_title': 'د رومیانو پاڼه سکین کړئ',
  'scan_instructions': 'د یوې پاڼې روښانه انځور واخلئ یا له ګالری څخه غوره کړئ.',
  'btn_take_photo': 'انځور واخلئ (Camera)',
  'btn_upload_gallery': 'له ګالری غوره کړئ',
  'btn_change_image': 'انځور بدل کړئ',
  'btn_analyze_leaf': 'پاڼه وڅېړئ (AI)',
  'supported_formats': 'فارمیټ: JPG, PNG, WEBP',
  'quality_tip_title': 'د غوره پایلې لپاره:',
  'quality_tip_1': 'لمر یا رڼا باید کافی وی',
  'quality_tip_2': 'په ناروغه برخه تمرکز وکړئ',
  'quality_tip_3': 'له تت او تیاره انځور څخه ډډه وکړئ',

  // Analysis State
  'analyzing_title': 'AI ارزونه کوی...',
  'analyzing_step_1': 'انځور پورته کېږی...',
  'analyzing_step_2': 'AI موډل نښې څېړی...',
  'analyzing_step_3': 'درملنه چمتو کېږی...',
  'please_wait': 'مهربانی وکړئ لږ انتظار وکړئ',

  // Result Screen
  'result_title': 'د تشخیص پایله',
  'detected_disease': 'پېژندل شوې ناروغی',
  'ai_confidence': 'د AI باور (Confidence)',
  'severity_label': 'د ناروغۍ شدت',
  'disease_overview': 'د ناروغۍ تفصیل',
  'symptoms_heading': 'مهمې نښې',
  'causes_heading': 'لاملونه',
  'btn_view_treatment': 'د درملنې لارښود وګورئ',
  'btn_save_result': 'ریکارډ خوندی کړئ',
  'btn_scan_another': 'بله پاڼه وګورئ',
  'top_predictions': 'نورې احتمالی ناروغۍ',
  'btn_listen_audio': 'په غږ کې واورئ 🔊',

  // Treatment Screen
  'treatment_title': 'د درملنې او مخنیوی لارې',
  'chemical_treatment': 'کیمیاوی درملنه',
  'organic_treatment': 'طبیعی / عضوی درملنه',
  'dosage_instructions': 'د درملو اندازه او طریقه',
  'safety_precautions': 'حفاظتی تدابیر',
  'prevention_heading': 'د مخنیوی لارښوونې',
  'recommended_action': 'وړاندیز شوی عمل',

  // History Screen
  'history_title': 'د تشخیص تاریخچه',
  'search_history_hint': 'پلټنه وکړئ...',
  'filter_all': 'ټول',
  'today_group': 'نن',
  'yesterday_group': 'پرون',
  'earlier_group': 'مخکې',
  'empty_history': 'کوم ریکارډ ونه موندل شو.',
  'empty_history_sub': 'خپله لومړۍ پاڼه سکین کړئ.',

  // Report Generation
  'report_title': 'د تشخیص راپور',
  'btn_generate_report': 'راپور جوړ کړئ',
  'btn_download_report': 'PDF ډاونلوډ کړئ',
  'btn_share_report': 'شریک کړئ',
  'report_date': 'نېټه',
  'report_patient': 'د بزګر پروفایل',

  // Settings
  'settings_title': 'تنظیمات',
  'account_section': 'حساب',
  'profile_label': 'پروفایل',
  'logout_label': 'وتل',
  'language_section': 'ژبه (Language)',
  'current_language': 'پښتو',
  'switch_language': 'ژبه غوره کړئ',
  'app_info_section': 'د اپلیکیشن په اړه',
  'version_label': 'نسخه',
  'about_label': 'د ټماټو ډاک په اړه',
  'data_section': 'د معلوماتو مدیریت',
  'clear_history_label': 'تاریخچه پاکه کړئ',
  'confirm_clear_title': 'ریکارډ پاک کړئ؟',
  'confirm_clear_body': 'ایا تاسو باوری یاست چې ټول ریکارډونه ړنګ کړئ؟',
  'btn_cancel': 'لغوه کول',
  'btn_clear': 'پاکول',

  // Dialogs & Messages
  'success_save': 'ریکارډ په بریالیتوب سره خوندی شو!',
  'error_network': 'له سرور سره اړیکه ونه شوه.',
  'error_invalid_image': 'مهربانی وکړئ سم انځور وټاکئ.',
  'error_general': 'ناڅاپی تېروتنه رامنځته شوه.',

  // Voice Assistant
  'assistant_title': 'غږیز مرستیال',
  'assistant_input_hint': 'خپله پوښتنه ولیکئ یا ووایاست…',
  'assistant_listening': 'اورېدلم… ووایاست',
  'assistant_empty': 'د روميانو د پاڼو د ناروغيو په اړه پوښتنه وکړئ — مایک کېکاږئ او ووایاست، یا لاندې ولیکئ.',
  'assistant_mic_unavailable': 'په دې آله کې مایک نشته.',
};
