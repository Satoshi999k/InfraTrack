import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:infatrack/appearance_preferences.dart';
import 'package:infatrack/main.dart';

void main() {
  testWidgets('account-created dialog confirms and offers sign in', (
    WidgetTester tester,
  ) async {
    var continued = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AccountCreatedDialog(onOk: () => continued = true),
        ),
      ),
    );

    expect(find.text('Your account is ready!'), findsOneWidget);
    expect(find.text('VERIFICATION SUBMITTED'), findsOneWidget);
    expect(find.text('OK, go to sign in'), findsOneWidget);
    final successIcon = tester.widget<Image>(
      find.byKey(const ValueKey('account-created-success-icon')),
    );
    expect(
      successIcon.image,
      isA<AssetImage>().having(
        (image) => image.assetName,
        'assetName',
        'assets/icons/account_ready_check.png',
      ),
    );

    await tester.tap(find.text('OK, go to sign in'));
    expect(continued, isTrue);
  });

  testWidgets('selfie verification does not require a manual start button', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SelfieVerificationPage(
          idImage: XFile('test-front.jpg'),
          idBackImage: XFile('test-back.jpg'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Start liveness check'), findsNothing);
    expect(find.text('Retake selfie'), findsNothing);
  });

  testWidgets('selfie camera preview spans the screen width', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_darkSelfieApp());
    await tester.pumpAndSettle();

    final viewport = find.byKey(const ValueKey('selfie-camera-viewport'));
    expect(viewport, findsOneWidget);
    expect(tester.getSize(viewport).width, 390);
    expect(tester.takeException(), isNull);
  });

  testWidgets('selfie screen uses dark colors and keeps camera guidance', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_darkSelfieApp());
    await tester.pumpAndSettle();

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    final status = tester.widget<Text>(
      find.text('Center your face in the frame.'),
    );

    expect(scaffold.backgroundColor, infraDarkBackground);
    expect(status.style?.color, infraDarkText);
    expect(
      find.text(
        'Look straight at the camera, then blink once. Your selfie will be captured automatically.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Debug:'), findsNothing);
  });
}

Widget _darkSelfieApp() => MaterialApp(
  theme: buildInfraTheme(const InfraAppearance(), Brightness.light),
  darkTheme: buildInfraTheme(
    const InfraAppearance(theme: 'dark'),
    Brightness.dark,
  ),
  themeMode: ThemeMode.dark,
  home: SelfieVerificationPage(
    idImage: XFile('test-front.jpg'),
    idBackImage: XFile('test-back.jpg'),
  ),
);
