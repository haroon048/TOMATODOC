const Map<String, String> enTranslations = {
  // App Title
  'app_title': 'TomatoDoc',
  'app_sub_title': 'Tomato Disease Detection System',

  // Common Navigation
  'nav_home': 'Home',
  'nav_scan': 'Scan',
  'nav_library': 'Disease Guide',
  'nav_library_short': 'Guide',

  // Disease Guide filters
  'cat_all': 'All',
  'cat_healthy': 'Healthy',
  'cat_fungal': 'Fungal',
  'cat_bacterial': 'Bacterial',
  'cat_viral': 'Viral',
  'cat_pest': 'Pest',
  'library_no_results': 'No diseases found',
  'library_no_results_sub': 'Try a different search or filter',
  'search_disease_hint': 'Search disease...',
  'nav_history': 'History',
  'nav_settings': 'Settings',

  // Auth Screens
  'login_title': 'Welcome Back',
  'login_subtitle': 'Sign in to analyze tomato leaves & manage health records',
  'email_label': 'Email Address',
  'email_hint': 'enter@email.com',
  'password_label': 'Password',
  'password_hint': '••••••••',
  'confirm_password_label': 'Confirm Password',
  'confirm_password_hint': '••••••••',
  'full_name_label': 'Full Name',
  'full_name_hint': 'e.g. Ali Khan',
  'btn_login': 'Login',
  'btn_register': 'Create Account',
  'no_account_prompt': "Don't have an account?",
  'have_account_prompt': 'Already have an account?',

  // Validation
  'err_email_required': 'Email is required',
  'err_email_invalid': 'Enter a valid email address',
  'err_password_required': 'Password is required',
  'err_password_min': 'Password must be at least 6 characters',
  'err_password_mismatch': 'Passwords do not match',
  'err_name_required': 'Full name is required',

  // Home Dashboard
  'home_greeting': 'Hello,',
  'home_welcome': 'Welcome to TomatoDoc',
  'home_hero_title': 'Detect Tomato Leaf Diseases',
  'home_hero_subtitle': 'Analyze leaf images with AI and receive immediate treatment guidance.',
  'btn_start_diagnosis': 'START DIAGNOSIS',
  'quick_action_camera': 'Camera',
  'quick_action_gallery': 'Gallery',
  'recent_diagnosis_title': 'Recent Diagnoses',
  'btn_view_all': 'View History',
  'no_recent_diagnoses': 'No recent diagnoses found.',

  // Scan Screen
  'scan_title': 'Scan Tomato Leaf',
  'scan_instructions': 'Take a clear, well-lit photo of a single tomato leaf or upload an image from your gallery.',
  'btn_take_photo': 'Take Photo',
  'btn_upload_gallery': 'Upload from Gallery',
  'btn_change_image': 'Change Image',
  'btn_analyze_leaf': 'ANALYZE LEAF',
  'supported_formats': 'Supported formats: JPG, PNG, WEBP',
  'quality_tip_title': 'For Best Results:',
  'quality_tip_1': 'Ensure adequate natural lighting',
  'quality_tip_2': 'Focus closely on affected leaf spots',
  'quality_tip_3': 'Avoid blurry or dark images',

  // Analysis State
  'analyzing_title': 'Analyzing Tomato Leaf...',
  'analyzing_step_1': 'Uploading leaf image...',
  'analyzing_step_2': 'AI Model evaluating visual symptoms...',
  'analyzing_step_3': 'Compiling treatment recommendations...',
  'please_wait': 'Please wait a moment',

  // Result Screen
  'result_title': 'DIAGNOSIS RESULT',
  'detected_disease': 'Detected Disease',
  'ai_confidence': 'AI Confidence',
  'severity_label': 'Disease Severity',
  'disease_overview': 'Disease Overview',
  'symptoms_heading': 'Key Symptoms',
  'causes_heading': 'Root Causes',
  'btn_view_treatment': 'VIEW TREATMENT GUIDE',
  'btn_save_result': 'SAVE RESULT',
  'btn_scan_another': 'SCAN ANOTHER LEAF',
  'top_predictions': 'Top Predictions',
  'btn_listen_audio': 'Listen Voice Guidance 🔊',

  // Treatment Screen
  'treatment_title': 'Treatment Guide',
  'about_disease': 'About this Disease',
  'chemical_treatment': 'Chemical Treatment',
  'organic_treatment': 'Organic Treatment',
  'dosage_instructions': 'Dosage & Application',
  'safety_precautions': 'Safety Precautions',
  'prevention_heading': 'Prevention & Maintenance',
  'recommended_action': 'Recommended Action Plan',

  // History Screen
  'history_title': 'Diagnosis History',
  'search_history_hint': 'Search disease or date...',
  'filter_all': 'All',
  'today_group': 'Today',
  'yesterday_group': 'Yesterday',
  'earlier_group': 'Earlier',
  'empty_history': 'No diagnosis records found.',
  'empty_history_sub': 'Scan a tomato leaf to generate your first AI diagnosis.',

  // Report Generation
  'report_title': 'Diagnosis Report',
  'btn_generate_report': 'GENERATE REPORT',
  'btn_download_report': 'Download PDF',
  'btn_share_report': 'Share Report',
  'report_date': 'Generated Date',
  'report_patient': 'User Profile',

  // Settings
  'settings_title': 'Settings',
  'account_section': 'Account',
  'profile_label': 'User Profile',
  'logout_label': 'Log Out',
  'language_section': 'Language',
  'current_language': 'English',
  'switch_language': 'Select Language',
  'app_info_section': 'Application Info',
  'version_label': 'Version',
  'about_label': 'About TomatoDoc',
  'data_section': 'Data Management',
  'clear_history_label': 'Clear Diagnosis History',
  'confirm_clear_title': 'Clear History?',
  'confirm_clear_body': 'Are you sure you want to delete all saved diagnosis records? This action cannot be undone.',
  'btn_cancel': 'Cancel',
  'btn_clear': 'Clear',

  // Dialogs & Messages
  'success_save': 'Diagnosis saved to history successfully!',
  'error_network': 'Unable to connect to AI server. Please check network connection.',
  'error_invalid_image': 'Please select a valid tomato leaf image file.',
  'error_general': 'An unexpected error occurred. Please try again.',

  // Onboarding
  'onboarding_scan_title': 'Scan Karo',
  'onboarding_scan_desc': 'Take a photo of the tomato leaf — from the camera or the gallery. A clear, bright photo gives a better result.',
  'onboarding_detect_title': 'AI Will Detect',
  'onboarding_detect_desc': 'Our AI will identify the leaf disease and tell you with confidence what happened to the leaf.',
  'onboarding_treatment_title': 'Treatment & Healthy Crop',
  'onboarding_treatment_desc': 'Get the treatment, medicine quantity and prevention tips — so your crop stays healthy.',
  'btn_skip': 'Skip',
  'btn_get_started': 'GET STARTED',
  'btn_next': 'NEXT',

  // Login gate & samples
  'login_required_title': 'Login Required',
  'login_required_body': 'Please login first to scan and detect disease. As a guest you can still explore the rest of the app.',
  'btn_login_now': 'Login Now',
  'btn_later': 'Later',
  'sample_leaves_title': 'Try a Sample Leaf',
  'sample_leaves_subtitle': "Don't have your own photo? Tap a sample to test it.",

  // Forgot password / profile / backend
  'forgot_password': 'Forgot Password?',
  'forgot_password_enter_email': 'Please enter your email address first.',
  'reset_email_sent': 'Password reset email sent. Check your inbox.',
  'edit_profile': 'Edit Profile',
  'change_password': 'Change Password',
  'change_password_sub': 'Update your account password',
  'backend_section': 'Backend / Server',
  'backend_url_label': 'Backend URL',
  'btn_save': 'Save',
  'new_password_label': 'New Password',
  'confirm_new_password_label': 'Confirm New Password',
  'profile_updated': 'Profile updated.',
  'password_changed': 'Password changed.',
  'password_min': 'Password must be at least 6 characters.',
  'password_mismatch': 'Passwords do not match.',

  // History delete
  'delete_record_title': 'Delete this record?',
  'delete_record_body': 'will be removed from history. This cannot be undone.',
  'btn_delete': 'Delete',
};
