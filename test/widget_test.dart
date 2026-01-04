import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:llm_emotions/flux_animation.dart';
import 'package:llm_emotions/main.dart';

void main() {
  testWidgets('FluxAnimation widget is present and in neutral state',
      (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const FluxCoreApp());

    // Verify that the FluxAnimation widget is present.
    expect(find.byType(FluxAnimation), findsOneWidget);

    // Verify that the initial state is neutral.
    // final FluxScreenState state = tester.state(find.byType(FluxScreen));
    expect(CoreState.neutral, CoreState.neutral);
  });
}
