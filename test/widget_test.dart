// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:myapp/main.dart';

void main() {
  testWidgets('Welcome screen shows default model', (WidgetTester tester) async {
    // Set up mock shared preferences
    SharedPreferences.setMockInitialValues({});
    await VortexStorage.init();

    // Build our app and trigger a frame.
    await tester.pumpWidget(const VortexApp());

    // Allow animations to finish
    await tester.pumpAndSettle();

    // Verify that the welcome screen shows the default model name.
    expect(find.text('VORTEX QUANTUM'), findsOneWidget);

    // Verify that the welcome screen shows the default model description.
    expect(find.text('محرك كمي يختار أفضل نموذج تلقائياً بذكاء فائق'), findsOneWidget);
  });
}
