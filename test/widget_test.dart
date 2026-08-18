import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shaddev/main.dart';
import 'package:shaddev/providers/app_state_provider.dart';

void main() {
  testWidgets('Shaddev Health app smoke test and initial load',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AppStateProvider()),
        ],
        child: const ShaddevApp(),
      ),
    );

    // Pump frames to render UI without waiting for infinite pulse animation to settle
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Verify patient home screen greeting is rendered
    expect(find.text('Namaste! How are you feeling?'), findsOneWidget);
    expect(find.text('Tap to speak'), findsOneWidget);
  });
}
