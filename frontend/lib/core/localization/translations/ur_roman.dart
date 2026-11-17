const Map<String, String> urRomanTranslations = {
  // App Title
  'app_title': 'TomatoDoc',
  'app_sub_title': 'Tamatar Bemari Shanakht System',

  // Common Navigation
  'nav_home': 'Home',
  'nav_scan': 'Scan',
  'nav_library': 'Bimari Guide',
  'nav_library_short': 'Guide',

  // Disease Guide filters
  'cat_all': 'Sab',
  'cat_healthy': 'Sehatmand',
  'cat_fungal': 'Fungal',
  'cat_bacterial': 'Bacterial',
  'cat_viral': 'Viral',
  'cat_pest': 'Keera',
  'library_no_results': 'Koi bimari nahi mili',
  'library_no_results_sub': 'Doosri search ya filter try karein',
  'search_disease_hint': 'Bemari talash karein...',
  'nav_history': 'Tareekh (History)',
  'nav_settings': 'Settings',

  // Auth Screens
  'login_title': 'Khush Amdeed',
  'login_subtitle': 'Tamatar ke paton ka AI tajziya aur record dekhne ke liye sign in karein',
  'email_label': 'Email Address',
  'email_hint': 'enter@email.com',
  'password_label': 'Password',
  'password_hint': '••••••••',
  'confirm_password_label': 'Confirm Password',
  'confirm_password_hint': '••••••••',
  'full_name_label': 'Poora Naam',
  'full_name_hint': 'maslan: Ali Khan',
  'btn_login': 'Login Karein',
  'btn_register': 'Account Banayein',
  'no_account_prompt': 'Account nahi hai?',
  'have_account_prompt': 'Pehle se account hai?',

  // Validation
  'err_email_required': 'Email zaroori hai',
  'err_email_invalid': 'Durust email darj karein',
  'err_password_required': 'Password zaroori hai',
  'err_password_min': 'Password kam az kam 6 huroof ka ho',
  'err_password_mismatch': 'Dono passwords match nahi kar rahe',
  'err_name_required': 'Poora naam zaroori hai',

  // Home Dashboard
  'home_greeting': 'Assalam-o-Alaikum,',
  'home_welcome': 'TomatoDoc mein khush amdeed',
  'home_hero_title': 'Tamatar Ke Paton Ki Bemari Shanakht',
  'home_hero_subtitle': 'AI se patay ki tasveer check karein aur foran behtareen ilaaj ki maloomat payein.',
  'btn_start_diagnosis': 'BEMARI CHECK KAREIN',
  'quick_action_camera': 'Camera',
  'quick_action_gallery': 'Gallery',
  'recent_diagnosis_title': 'Haaliyah Check kiye gaye Patay',
  'btn_view_all': 'Sab Dekhein',
  'no_recent_diagnoses': 'Abhi tak koi patta check nahi kiya gaya.',
  'sample_leaves_title': 'Sample Patay (Test Karne Ke Liye Tap Karein):',

  // Scan Screen
  'scan_title': 'Patta Scan Karein',
  'scan_instructions': 'Tamatar ke kisi aik patay ki saaf aur roshan tasveer lein ya gallery se upload karein.',
  'btn_take_photo': 'Tasveer Lein (Camera)',
  'btn_upload_gallery': 'Gallery Se Chunein',
  'btn_change_image': 'Tasveer Badlein',
  'btn_analyze_leaf': 'PATTA CHECK KAREIN (AI)',
  'supported_formats': 'Format: JPG, PNG, WEBP',
  'quality_tip_title': 'Behtareen Nateeja Ke Liye:',
  'quality_tip_1': 'Dhoop ya roshni achi ho',
  'quality_tip_2': 'Patay ke mutasira hissay par focus karein',
  'quality_tip_3': 'Dhundli ya andheri tasveer se bachein',

  // Analysis State
  'analyzing_title': 'AI Tajziya Kar Raha Hai...',
  'analyzing_step_1': 'Tasveer upload ho rahi hai...',
  'analyzing_step_2': 'AI Model bemari ke nishanaat check kar raha hai...',
  'analyzing_step_3': 'Ilaaj aur mashwaray tayyar ho rahe hain...',
  'please_wait': 'Barahe karam intezar farmayein',

  // Result Screen
  'result_title': 'AI NATIJA (DIAGNOSIS)',
  'detected_disease': 'Tashkheesh Shuda Bemari',
  'ai_confidence': 'AI Yaqeen (Confidence)',
  'severity_label': 'Bemari Ki Shiddat',
  'disease_overview': 'Bemari Ki Tafseel',
  'symptoms_heading': 'Ahem Alamaat (Symptoms)',
  'causes_heading': 'Wajuhaat (Causes)',
  'btn_view_treatment': 'ILAAJ KI GUIDE DEKHEIN',
  'btn_save_result': 'RECORD MEIN SAVE KAREIN',
  'btn_scan_another': 'DOOSRA PATTA CHECK KAREIN',
  'top_predictions': 'Digar Imkani Bemariyan',
  'btn_listen_audio': 'Awaaz Mein Suniye 🔊',

  // Treatment Screen
  'treatment_title': 'Ilaaj Aur Hifazati Tadabeer',
  'about_disease': 'Is Bimari ke Baare Mein',
  'chemical_treatment': 'Chemical / Dawaai Ilaaj',
  'organic_treatment': 'Desi / Qudrati Ilaaj',
  'dosage_instructions': 'Dawa Ki Miqdaar Aur Tareeqa',
  'safety_precautions': 'Zaroori Hifazati Tadabeer',
  'prevention_heading': 'Aainda Bachao Ke Tariqay',
  'recommended_action': 'Tajjweez Karda Amal',

  // History Screen
  'history_title': 'Pichla Record (History)',
  'search_history_hint': 'Bemari ya tareekh talash karein...',
  'filter_all': 'Sab',
  'today_group': 'Aaj',
  'yesterday_group': 'Kal',
  'earlier_group': 'Pehle Ka',
  'empty_history': 'Koi purana record nahi mila.',
  'empty_history_sub': 'Pehla patta scan karke record banayein.',

  // Report Generation
  'report_title': 'Diagnosis Report',
  'btn_generate_report': 'REPORT BANAYEIN',
  'btn_download_report': 'PDF Download Karein',
  'btn_share_report': 'Share Karein',
  'report_date': 'Tareekh',
  'report_patient': 'Kisaan / User Profile',

  // Settings
  'settings_title': 'Settings',
  'account_section': 'Account',
  'profile_label': 'User Profile',
  'logout_label': 'Log Out',
  'language_section': 'Zaban (Language)',
  'current_language': 'Roman Urdu',
  'switch_language': 'Zaban Muntakhib Karein',
  'app_info_section': 'App Ki Maloomat',
  'version_label': 'Version',
  'about_label': 'TomatoDoc Ke Barey Mein',
  'data_section': 'Data Management',
  'clear_history_label': 'Saara Record Khatam Karein',
  'confirm_clear_title': 'Record Delete Karein?',
  'confirm_clear_body': 'Kya aap sach mein saari tareekh delete karna chahte hain?',
  'btn_cancel': 'Mansookh (Cancel)',
  'btn_clear': 'Delete Karein',

  // Dialogs & Messages
  'success_save': 'Record kamiyabi se save ho gaya!',
  'error_network': 'AI server se rabta nahi ho saka. Connection check karein.',
  'error_invalid_image': 'Barahe karam durust patay ki tasveer chunein.',
  'error_general': 'Ghair mutawaqqo khata aai. Dobara koshish karein.',

  // Onboarding
  'onboarding_scan_title': 'Scan Karo',
  'onboarding_scan_desc': 'Tamatar ke patte ki photo lo — camera se ya gallery se. Saaf aur roshan photo behtar natija deti hai.',
  'onboarding_detect_title': 'AI Detect Karega',
  'onboarding_detect_desc': 'Hamari AI patte ki beemari pehchan kar confidence ke saath batayegi ke patte ko kya hua hai.',
  'onboarding_treatment_title': 'Ilaaj Aur Healthy Fasal',
  'onboarding_treatment_desc': 'Beemari ka ilaj, dawaai ki miqdaar aur bachao ki maloomat pao — taake fasal sehatmand rahe.',
  'btn_skip': 'Skip',
  'btn_get_started': 'SHURU KARO',
  'btn_next': 'AGLA',

  // Login gate & samples
  'login_required_title': 'Login Zaroori Hai',
  'login_required_body': 'Scan aur disease detection ke liye pehle login karo. Guest ke tor par app ki baaki cheezein dekh sakte ho.',
  'btn_login_now': 'Login Karo',
  'btn_later': 'Baad Mein',
  'sample_leaves_subtitle': 'Apni photo nahi hai? Kisi sample par tap karo aur test karo.',

  // Forgot password / profile / backend
  'forgot_password': 'Password Bhool Gaye?',
  'forgot_password_enter_email': 'Pehle apna email address likho.',
  'reset_email_sent': 'Password reset email bhej di gayi hai. Apna inbox check karo.',
  'edit_profile': 'Profile Edit Karo',
  'change_password': 'Password Badlo',
  'change_password_sub': 'Apne account ka password badlo',
  'backend_section': 'Backend / Server',
  'backend_url_label': 'Backend URL',
  'btn_save': 'Save Karo',
  'new_password_label': 'Naya Password',
  'confirm_new_password_label': 'Naya Password Dobara Likho',
  'profile_updated': 'Profile update ho gayi.',
  'password_changed': 'Password badal gaya.',
  'password_min': 'Password kam se kam 6 harf ka ho.',
  'password_mismatch': 'Password match nahi kar rahe.',

  // History delete
  'delete_record_title': 'Ye record delete kar dun?',
  'delete_record_body': 'history se delete ho jayega. Ye wapas nahi ho sakta.',
  'btn_delete': 'Delete',
};
