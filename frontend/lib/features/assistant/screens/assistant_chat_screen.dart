import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/localization/app_language.dart';
import '../../../core/localization/app_localizations.dart';
import '../models/mic_issue.dart';
import '../providers/assistant_provider.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/voice_data_dialog.dart';

class AssistantChatScreen extends StatefulWidget {
  const AssistantChatScreen({super.key});

  @override
  State<AssistantChatScreen> createState() =>
      _AssistantChatScreenState();
}

class _AssistantChatScreenState extends State<AssistantChatScreen> {
  late final AssistantProvider _provider;
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  int _lastMessageCount = 0;

  @override
  void initState() {
    super.initState();
    _provider = AssistantProvider();
    _provider.addListener(_onProviderChanged);
  }

  @override
  void dispose() {
    _provider.removeListener(_onProviderChanged);
    _provider.dispose();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onProviderChanged() {
    if (_provider.isListening &&
        _provider.recognizedText.isNotEmpty &&
        _controller.text != _provider.recognizedText) {
      _controller.value = TextEditingValue(
        text: _provider.recognizedText,
        selection: TextSelection.collapsed(
          offset: _provider.recognizedText.length,
        ),
      );
    }
    if (_provider.errorMessage != null && mounted) {
      final message = _provider.errorMessage!;
      _provider.clearError();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
    if (_provider.voiceNotice && mounted) {
      _provider.clearVoiceNotice();
      _showVoiceDataDialog(speakLastReply: true);
    }
    if (_provider.micIssue != null && mounted) {
      final issue = _provider.micIssue!;
      _provider.clearMicIssue();
      final loc = AppLocalizations.of(context);
      if (issue == MicIssue.permission) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(loc.translate('mic_permission_needed')),
            duration: const Duration(seconds: 6),
            action: SnackBarAction(
              label: loc.translate('nav_settings'),
              onPressed: () => _provider.openMicSettings(),
            ),
          ),
        );
      } else if (issue == MicIssue.localeFallback) {
        _showVoiceDataDialog(speakLastReply: false);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(loc.translate('speech_recognizer_unavailable')),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
    final messageCount = _provider.messages.length;
    if (messageCount != _lastMessageCount) {
      _lastMessageCount = messageCount;
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    }
  }

  void _showVoiceDataDialog({required bool speakLastReply}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showDialog<void>(
        context: context,
        builder: (_) => VoiceDataDialog(
          onOpenSettings: () => _provider.openVoiceSettings(),
          onContinueInEnglish: () => _provider.continueWithEnglishVoice(
            speakLastReply: speakLastReply,
          ),
        ),
      );
    });
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final langCode = context.read<LanguageNotifier>().locale.languageCode;
    _controller.clear();
    _provider.sendMessage(text, langCode: langCode);
  }

  Future<void> _onMicPressed() async {
    final langCode = context.read<LanguageNotifier>().locale.languageCode;
    if (_provider.isListening) {
      await _provider.stopListening();
      final text = _provider.recognizedText.trim();
      if (text.isNotEmpty) {
        _controller.text = text;
        _send();
      }
      return;
    }
    await _provider.startListening(langCode: langCode);
  }

  Widget _buildTypingBubble(bool isDark) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.surface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomLeft: Radius.circular(4),
            bottomRight: Radius.circular(16),
          ),
          border: Border.all(
            color: isDark ? AppColors.darkCardBorder : AppColors.cardBorder,
          ),
        ),
        child: const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }

  Widget _buildSuggestions(AssistantProvider provider) {
    final suggestions = provider.suggestions;
    if (provider.isTyping || suggestions.isEmpty) {
      return const SizedBox.shrink();
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: suggestions.map((suggestion) {
          return ActionChip(
            label: Text(suggestion),
            onPressed: () => provider.sendMessage(
              suggestion,
              langCode: context.read<LanguageNotifier>().locale.languageCode,
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListenableBuilder(
      listenable: _provider,
      builder: (context, _) {
        return Scaffold(
          resizeToAvoidBottomInset: true,
          appBar: AppBar(
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.mic_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    loc.translate('assistant_title'),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                if (_provider.isListening)
                  Flexible(
                    child: Text(
                      loc.translate('assistant_listening'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: _provider.messages.isEmpty && !_provider.isTyping
                    ? MediaQuery.of(context).viewInsets.bottom > 0
                        ? const SizedBox.shrink()
                        : Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.mic_rounded,
                                    size: 56,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    loc.translate('assistant_empty'),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 15,
                                      color: isDark
                                          ? AppColors.darkTextSecondary
                                          : AppColors.textSecondary,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        itemCount: _provider.messages.length +
                            (_provider.isTyping ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index >= _provider.messages.length) {
                            return _buildTypingBubble(isDark);
                          }
                          final message = _provider.messages[index];
                          final bubble = ChatBubble(
                            message: message,
                            isDark: isDark,
                            onSpeak: () => _provider.speakMessage(
                              message,
                              langCode: context
                                  .read<LanguageNotifier>()
                                  .locale
                                  .languageCode,
                            ),
                          );
                          if (!_provider.isFailed(message)) return bubble;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              bubble,
                              Padding(
                                padding: const EdgeInsets.only(
                                  right: 8,
                                  top: 2,
                                  bottom: 4,
                                ),
                                child: InkWell(
                                  onTap: _provider.isTyping
                                      ? null
                                      : () => _provider.retryFailedMessage(
                                            message,
                                            langCode: context
                                                .read<LanguageNotifier>()
                                                .locale
                                                .languageCode,
                                          ),
                                  borderRadius: BorderRadius.circular(12),
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.refresh_rounded,
                                          size: 14,
                                          color: AppColors.error,
                                        ),
                                        SizedBox(width: 4),
                                        Text(
                                          'Not delivered — tap to retry',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.error,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
              ),
              _buildSuggestions(_provider),
              Container(
                padding: const EdgeInsets.only(
                  left: 12,
                  right: 12,
                  top: 8,
                  bottom: 12,
                ),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.surface,
                  border: Border(
                    top: BorderSide(
                      color: isDark
                          ? AppColors.darkCardBorder
                          : AppColors.cardBorder,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: _provider.isListening
                            ? AppColors.error
                            : AppColors.primaryDark,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        onPressed: _onMicPressed,
                        tooltip: _provider.isListening
                            ? loc.translate('assistant_listening')
                            : loc.translate('assistant_title'),
                        icon: Icon(
                          _provider.isListening
                              ? Icons.stop_rounded
                              : Icons.mic_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                        decoration: InputDecoration(
                          hintText:
                              loc.translate('assistant_input_hint'),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: const BoxDecoration(
                        color: AppColors.primaryDark,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        onPressed: _send,
                        tooltip: loc.translate('assistant_input_hint'),
                        icon: const Icon(
                          Icons.send_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
