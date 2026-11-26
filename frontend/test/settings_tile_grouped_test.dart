import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/app/theme/app_colors.dart';
import 'package:frontend/core/widgets/app_card.dart';
import 'package:frontend/features/settings/widgets/settings_tile.dart';

void main() {
  testWidgets('grouped SettingsTile inside AppCard throws no ListTile error',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SettingsTile(
                  grouped: true,
                  icon: Icons.person_outline,
                  title: 'Edit Profile',
                  onTap: () {},
                ),
                SettingsTile(
                  grouped: true,
                  icon: Icons.translate_rounded,
                  title: 'Language',
                  onTap: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Edit Profile'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
  });

  testWidgets('grouped SettingsTile ink splash paints on its own Material',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppCard(
            padding: EdgeInsets.zero,
            child: SettingsTile(
              grouped: true,
              icon: Icons.person_outline,
              title: 'Edit Profile',
              onTap: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    final tile =
        tester.widget<SettingsTile>(find.byType(SettingsTile));
    expect(tile.grouped, isTrue);
    final material = tester.widget<Material>(
      find
          .ancestor(
            of: find.byType(ListTile),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(material.color, AppColors.surface);
  });
}
