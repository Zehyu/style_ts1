
// Checks that the screens fit on a phone
// and on a desktop-size window.
// A layout overflow makes the test fail.

import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:style_ts1/add_outfit_sheet.dart';
import 'package:style_ts1/aesthetic_screen.dart';
import 'package:style_ts1/auth_screen.dart';
import 'package:style_ts1/models.dart';
import 'package:style_ts1/outfit_view_page.dart';
import 'package:style_ts1/theme.dart';

void main() {
  const sizes = {
    'phone': Size(412, 915),
    'desktop': Size(1280, 800),
  };

  final user = User(
    1,
    'demo@test.com',
    'rock_punk',
  );

  Future<void> show(
      WidgetTester tester,
      Size size,
      Widget screen,
      ) async {
    tester.view.physicalSize = size;

    tester.view.devicePixelRatio = 1;

    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(AppColors.brand),
        home: screen,
      ),
    );

    await tester.pumpAndSettle();
  }

  for (final entry in sizes.entries) {

    // ======================= LOGIN SCREEN TEST =======================

    testWidgets(
      'login screen fits on ${entry.key}',
          (tester) async {
        await show(
          tester,
          entry.value,
          AuthScreen(
            onLogin: (_) {},
          ),
        );

        expect(
          find.text('Log in'),
          findsWidgets,
        );

        expect(
          tester.takeException(),
          isNull,
        );
      },
    );

    // ======================= AESTHETIC SCREEN TEST =======================

    testWidgets(
      'aesthetic picker fits on ${entry.key}',
          (tester) async {
        await show(
          tester,
          entry.value,

          AestheticPickerScreen(
            user: user,
            onSaved: (_) {},
            onLogout: () {},
            onCancel: () {},
          ),
        );

        expect(
          find.text('Save my aesthetic'),
          findsOneWidget,
        );

        expect(
          tester.takeException(),
          isNull,
        );
      },
    );

    // ======================= NEW FIT SHEET TEST =======================

    testWidgets(
      'new-fit sheet fits on ${entry.key}',
          (tester) async {
        await show(
          tester,
          entry.value,

          Scaffold(
            body: AddOutfitSheet(
              user: user,
              category: 'rock_punk',
            ),
          ),
        );

        expect(
          find.text('Save outfit'),
          findsOneWidget,
        );

        expect(
          tester.takeException(),
          isNull,
        );
      },
    );

    // ======================= OUTFIT VIEWER TEST =======================

    testWidgets(
      'outfit viewer fits on ${entry.key}',
          (tester) async {
        final outfit = Outfit(
          id: 1,
          userId: 1,
          category: 'rock_punk',
          title: 'Friday gig fit',
          notes:
          'Leather jacket, band tee, silver chains and Docs',
          image: _tinyPng,
          createdAt: '2026-11-27T15:39:00.000',
        );

        await show(
          tester,
          entry.value,

          OutfitViewPage(
            outfit: outfit,
          ),
        );

        expect(
          find.text('Friday gig fit'),
          findsOneWidget,
        );

        expect(
          find.text('ROCK PUNK · 27 NOV 2026'),
          findsOneWidget,
        );

        expect(
          tester.takeException(),
          isNull,
        );
      },
    );
  }
}

/// A 1x1 pixel PNG, used as a fake outfit photo.
final _tinyPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);
