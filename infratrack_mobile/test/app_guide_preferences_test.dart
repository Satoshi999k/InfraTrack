import 'package:flutter_test/flutter_test.dart';
import 'package:infatrack/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'infra_localized_test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'first-launch guide is shown once and stays dismissed after updates',
    () async {
      SharedPreferences.setMockInitialValues({});

      expect(await AppGuidePreferences.shouldShowFirstLaunchGuide(), isTrue);

      await AppGuidePreferences.markGuideCompleted();

      expect(await AppGuidePreferences.shouldShowFirstLaunchGuide(), isFalse);
    },
  );

  testWidgets('guide advances by tapping without a Next button', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(infraLocalizedTestApp(home: const MainShell()));
    await tester.pump(const Duration(milliseconds: 750));
    await tester.pump();

    expect(find.text('STEP 1 OF 6'), findsOneWidget);
    expect(find.text('Next'), findsNothing);

    await tester.tap(find.text('Tap anywhere to continue'));
    await tester.pump();

    expect(find.text('STEP 2 OF 6'), findsOneWidget);
    expect(find.text('Explore the infrastructure map'), findsOneWidget);
  });
}
