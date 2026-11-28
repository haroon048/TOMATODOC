import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/data/disease_repository.dart';
import '../../../core/localization/app_language.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/language_selector_button.dart';
import '../../../core/widgets/theme_toggle_button.dart';
import '../../../models/diagnosis_record.dart';
import '../../../models/prediction_result.dart';
import '../../../services/storage_service.dart';
import '../../../services/voice_assistant_service.dart';
import '../../history/providers/history_provider.dart';
import '../../plants/providers/plants_provider.dart';
import '../../reports/screens/report_preview_screen.dart';
import '../../treatment/screens/treatment_screen.dart';
import '../widgets/result_header_card.dart';
import '../widgets/symptoms_causes_card.dart';
import '../widgets/top_predictions_card.dart';

class DiagnosisResultScreen extends StatefulWidget {
  final PredictionResult result;
  final File? imageFile;
  final Uint8List? imageBytes;

  const DiagnosisResultScreen({
    super.key,
    required this.result,
    this.imageFile,
    this.imageBytes,
  });

  @override
  State<DiagnosisResultScreen> createState() => _DiagnosisResultScreenState();
}

class _DiagnosisResultScreenState extends State<DiagnosisResultScreen> {
  bool _isSaved = false;
  bool _isSpeaking = false;
  bool _autoSaveDone = false;
  DiagnosisRecord? _savedRecord;
  Future<void>? _saveFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Auto-save the result to History once, so leaving the screen
    // without tapping Save does not lose the diagnosis.
    if (_autoSaveDone) return;
    _autoSaveDone = true;
    final prediction = widget.result.prediction;
    if (prediction == null || prediction.classIndex < 0) return;
    final langCode = context.read<LanguageNotifier>().locale.languageCode;
    final localizedPrediction = PredictionDetail.fromClassIndex(
      classIndex: prediction.classIndex,
      confidence: prediction.confidence,
      langCode: langCode,
    );
    _handleSaveResult(localizedPrediction, silent: true);
  }

  @override
  void dispose() {
    VoiceAssistantService.onSpeechComplete = null;
    VoiceAssistantService.stopSpeech();
    super.dispose();
  }

  Future<void> _toggleSpeech(int classIndex, String langCode) async {
    if (_isSpeaking) {
      VoiceAssistantService.stopSpeech();
      setState(() => _isSpeaking = false);
    } else {
      VoiceAssistantService.onSpeechComplete = () {
        if (mounted) setState(() => _isSpeaking = false);
      };
      final native = await VoiceAssistantService.speakDisease(
        classIndex: classIndex,
        langCode: langCode,
      );
      if (!mounted) return;
      if (!native) {
        VoiceAssistantService.onSpeechComplete = null;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).translate('voice_data_missing'),
            ),
            duration: const Duration(seconds: 5),
          ),
        );
        return;
      }
      setState(() => _isSpeaking = true);
    }
  }

  Future<void> _handleSaveResult(
    PredictionDetail currentPrediction, {
    bool silent = false,
  }) async {
    if (_isSaved) return;
    if (_saveFuture != null) {
      try {
        await _saveFuture;
      } catch (_) {
        _saveFuture = null;
        if (!silent && mounted) _showSaveFailed();
      }
      return;
    }
    _saveFuture = _performSave(currentPrediction, silent: silent);
    try {
      await _saveFuture;
    } catch (_) {
      _saveFuture = null;
      if (!silent && mounted) _showSaveFailed();
    }
  }

  void _showSaveFailed() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).translate('error_general')),
        backgroundColor: AppColors.error,
      ),
    );
  }

  Future<void> _showSaveToPlantDialog() async {
    final record = _savedRecord;
    if (record == null) return;
    final loc = AppLocalizations.of(context);
    final plantsNotifier = context.read<PlantsNotifier>();
    final nameController = TextEditingController();
    final plants = plantsNotifier.plants;
    final selectedId = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(loc.translate('save_to_plant_title')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (plants.isEmpty)
                Text(loc.translate('my_plants_empty'))
              else
                ...plants.map(
                  (plant) => ListTile(
                    leading: const Icon(Icons.eco_rounded),
                    title: Text(plant.name),
                    onTap: () =>
                        Navigator.of(dialogContext).pop(plant.id),
                  ),
                ),
              const SizedBox(height: 8),
              TextField(
                controller: nameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: loc.translate('plant_name_label'),
                  hintText: loc.translate('plant_name_hint'),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(loc.translate('btn_cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop('__new__'),
            child: Text(loc.translate('btn_add_plant')),
          ),
        ],
      ),
    );
    final newPlantName = nameController.text.trim();
    nameController.dispose();
    if (selectedId == null || !mounted) return;
    if (selectedId == '__new__') {
      if (newPlantName.isEmpty) return;
      final plant = await plantsNotifier.addPlant(newPlantName);
      await plantsNotifier.linkScans(plant.id, [record.id]);
    } else {
      await plantsNotifier.linkScans(selectedId, [record.id]);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(loc.translate('saved_to_plant')),
        backgroundColor: AppColors.success,
      ),
    );
  }

  Future<void> _handleGenerateReport(PredictionDetail currentPrediction) async {
    if (_savedRecord == null) {
      await _handleSaveResult(currentPrediction, silent: true);
    }
    if (!mounted) return;
    if (_savedRecord == null) {
      _showSaveFailed();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ReportPreviewScreen(record: _savedRecord!),
      ),
    );
  }

  Future<void> _performSave(
    PredictionDetail currentPrediction, {
    bool silent = false,
  }) async {
    final loc = AppLocalizations.of(context);
    final history = context.read<HistoryNotifier>();
    final recordId = DateTime.now().millisecondsSinceEpoch.toString();

    // Persist the photo inside the app's own storage so History keeps
    // showing it after the camera/gallery temp file is gone.
    final savedPath = await StorageService().persistHistoryPhoto(
      imageFile: widget.imageFile,
      imageBytes: widget.imageBytes,
      id: recordId,
    );

    final record = DiagnosisRecord(
      id: recordId,
      imagePath: savedPath,
      diseaseName: currentPrediction.name,
      confidence: currentPrediction.confidence,
      severity: currentPrediction.severity,
      timestamp: DateTime.now(),
      predictionDetail: currentPrediction,
      topPredictions: widget.result.topPredictions,
    );

    await history.addRecord(record);
    _savedRecord = record;

    if (!mounted) return;
    setState(() => _isSaved = true);

    if (silent) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(loc.translate('success_save')),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final currentLocale = context.watch<LanguageNotifier>().locale;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Dynamically localized prediction detail
    final rawPred = widget.result.prediction;
    if (rawPred == null || rawPred.classIndex < 0) {
      return Scaffold(
        appBar: AppBar(
          title: Text(loc.translate('result_title')),
        ),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 56,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    loc.translate('error_general'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  AppButton(
                    text: loc.translate('btn_scan_another'),
                    isOutlined: true,
                    icon: Icons.center_focus_strong_rounded,
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    final prediction = PredictionDetail.fromClassIndex(
      classIndex: rawPred.classIndex,
      confidence: rawPred.confidence,
      langCode: currentLocale.languageCode,
    );

    // Dynamically localized top predictions
    final localizedTopPredictions = widget.result.topPredictions.map((topItem) {
      final topDisease = DiseaseRepository.getDisease(topItem.classIndex, currentLocale.languageCode);
      return TopPredictionItem(
        name: topDisease.displayName,
        classIndex: topItem.classIndex,
        confidence: topItem.confidence,
      );
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          loc.translate('result_title'),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.gold : AppColors.textPrimary,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        actions: const [
          ThemeToggleButton(isCompact: true),
          LanguageSelectorButton(isCompact: true),
          SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Result Header (Image, Disease, Confidence %, Severity)
              ResultHeaderCard(
                prediction: prediction,
                imageFile: widget.imageFile,
                imageBytes: widget.imageBytes,
              ),
              const SizedBox(height: 16),

              // Voice Readout Button for Farmers
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: _isSpeaking
                        ? [AppColors.gold, AppColors.goldDark]
                        : [AppColors.primary, AppColors.primaryDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: (_isSpeaking ? AppColors.gold : AppColors.primary).withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _toggleSpeech(
                      prediction.classIndex,
                      currentLocale.languageCode,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _isSpeaking ? Icons.stop_rounded : Icons.volume_up_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              _isSpeaking
                                  ? loc.translate('speaking_stop')
                                  : loc.translate('btn_listen_audio'),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Icon(
                            _isSpeaking ? Icons.stop_circle_outlined : Icons.play_circle_fill_rounded,
                            color: Colors.white.withValues(alpha: 0.9),
                            size: 28,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Overview, Symptoms, Causes
              SymptomsCausesCard(
                description: prediction.description,
                symptoms: prediction.symptoms,
                prevention: prediction.prevention,
              ),
              const SizedBox(height: 16),

              // Top Predictions breakdown
              TopPredictionsCard(
                topPredictions: localizedTopPredictions,
              ),
              const SizedBox(height: 24),

              // Action Buttons
              AppButton(
                text: loc.translate('btn_view_treatment'),
                icon: Icons.medication_rounded,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => TreatmentScreen(
                        diseaseName: prediction.name,
                        prediction: prediction,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      text: _isSaved
                          ? loc.translate('saved_label')
                          : loc.translate('btn_save_result'),
                      isOutlined: true,
                      icon: _isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                      onPressed: () => _handleSaveResult(prediction),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppButton(
                      text: loc.translate('btn_scan_another'),
                      isOutlined: true,
                      icon: Icons.center_focus_strong_rounded,
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              AppButton(
                text: loc.translate('btn_generate_report'),
                isOutlined: true,
                icon: Icons.picture_as_pdf_rounded,
                onPressed: () => _handleGenerateReport(prediction),
              ),
              if (_savedRecord != null) ...[
                const SizedBox(height: 12),
                AppButton(
                  text: loc.translate('btn_save_to_plant'),
                  isOutlined: true,
                  icon: Icons.eco_rounded,
                  onPressed: _showSaveToPlantDialog,
                ),
              ],
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
