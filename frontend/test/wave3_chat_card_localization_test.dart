import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/data/disease_repository.dart';
import 'package:frontend/core/localization/app_localizations.dart';
import 'package:frontend/features/assistant/models/assistant_disease.dart';
import 'package:frontend/features/assistant/models/chat_message.dart';
import 'package:frontend/features/assistant/widgets/chat_bubble.dart';

void main() {
  group('M22 chat disease card localization', () {
    test('English display names map to their class index', () {
      expect(DiseaseRepository.classIndexForDisplayName('Bacterial Spot'), 0);
      expect(DiseaseRepository.classIndexForDisplayName('Early Blight'), 1);
      expect(
          DiseaseRepository.classIndexForDisplayName('Healthy Tomato Leaf'), 2);
      expect(DiseaseRepository.classIndexForDisplayName('Late Blight'), 3);
      expect(DiseaseRepository.classIndexForDisplayName('Leaf Mold'), 4);
      expect(
          DiseaseRepository.classIndexForDisplayName('Powdery Mildew'), 5);
      expect(
          DiseaseRepository.classIndexForDisplayName('Septoria Leaf Spot'), 6);
      expect(DiseaseRepository.classIndexForDisplayName('Spider Mites'), 7);
      expect(DiseaseRepository.classIndexForDisplayName('Target Spot'), 8);
      expect(
          DiseaseRepository.classIndexForDisplayName('Tomato Mosaic Virus'), 9);
      expect(
          DiseaseRepository.classIndexForDisplayName(
              'Tomato Yellow Leaf Curl Virus'),
          10);
      expect(DiseaseRepository.classIndexForDisplayName('Not a disease'), -1);
      expect(DiseaseRepository.classIndexForDisplayName(''), -1);
    });

    test('AssistantDisease.fromJson derives classIndex from the English name',
        () {
      final disease = AssistantDisease.fromJson({
        'name': 'Late Blight',
        'severity': 'High',
        'description': 'English description',
        'recommendations': ['English recommendation'],
      });
      expect(disease.classIndex, 3);
      final roundTripped =
          AssistantDisease.fromJson(disease.toJson());
      expect(roundTripped.classIndex, 3);
      expect(roundTripped.name, 'Late Blight');
    });

    testWidgets('chat bubble renders the card in the current UI language',
        (tester) async {
      final urName = DiseaseRepository.getDisease(3, 'ur').displayName;
      final enName = DiseaseRepository.getDisease(3, 'en').displayName;
      expect(urName, isNot(enName));

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ur'),
          localizationsDelegates: const [
            AppLocalizationsDelegate(Locale('ur')),
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en'), Locale('ur')],
          home: Scaffold(
            body: ChatBubble(
              message: ChatMessage(
                isUser: false,
                text: 'reply',
                disease: AssistantDisease.fromJson({
                  'name': 'Late Blight',
                  'severity': 'High',
                  'description': 'English description',
                  'recommendations': ['English recommendation'],
                }),
              ),
              isDark: false,
              onSpeak: () {},
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text(urName), findsOneWidget);
      expect(find.text(enName), findsNothing);
      expect(find.text('English description'), findsNothing);
      expect(find.text('English recommendation'), findsNothing);
    });

    testWidgets('unknown disease names fall back to the backend English card',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ur'),
          localizationsDelegates: const [
            AppLocalizationsDelegate(Locale('ur')),
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en'), Locale('ur')],
          home: Scaffold(
            body: ChatBubble(
              message: ChatMessage(
                isUser: false,
                text: 'reply',
                disease: AssistantDisease.fromJson({
                  'name': 'Mystery Leaf Thing',
                  'severity': 'High',
                  'description': 'English description',
                  'recommendations': <String>[],
                }),
              ),
              isDark: false,
              onSpeak: () {},
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Mystery Leaf Thing'), findsOneWidget);
      expect(find.text('English description'), findsOneWidget);
    });
  });
}
