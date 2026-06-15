import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/main.dart';
import 'package:mobile/core/constants/app_strings.dart';

void main() {
  testWidgets('Splash Screen smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const OfferSocialApp());
    await tester.pump(); // trigger anim

    // Verify that the splash screen shows the App Name & Subtitle
    expect(find.text(AppStrings.appName), findsOneWidget);
    expect(find.text(AppStrings.splashSubtitle), findsOneWidget);

    // Trigger splash screen transition (2.5s) and mount HomeScreen
    await tester.pump(const Duration(seconds: 3));
    // Let the HomeBloc loading simulation timer (1s) resolve
    await tester.pump(const Duration(seconds: 2));
  });
}

