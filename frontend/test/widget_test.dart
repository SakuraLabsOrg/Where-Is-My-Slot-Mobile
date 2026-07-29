import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/main.dart';
import 'package:mobile/core/config/env_config.dart';
import 'package:mobile/core/di/dependency_injection.dart';

void main() {
  testWidgets('Splash Screen smoke test', (WidgetTester tester) async {
    TestWidgetsFlutterBinding.ensureInitialized();
    EnvConfig.initialize(AppEnvironment.development);
    await setupDependencyInjection();

    // Build our app and trigger a frame.
    await tester.pumpWidget(const OfferSocialApp());
    await tester.pump();

    // Verify that the splash screen renders
    expect(find.text('Where Is My Slot'), findsOneWidget);

    // Let initialization timers complete
    await tester.pump(const Duration(seconds: 4));
  });
}
