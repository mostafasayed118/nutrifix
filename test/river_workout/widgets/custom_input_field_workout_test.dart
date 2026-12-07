import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/river_workout/features/widgets/custom_input_field_workout.dart';

import '../../support/pump_app.dart';

void main() {
  testWidgets('renders the label and drives the supplied validator',
      (tester) async {
    final formKey = GlobalKey<FormState>();
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpApp(
      MaterialApp(
        home: Scaffold(
          body: Form(
            key: formKey,
            child: CustomInputFieldWorkout(
              label: 'Sets',
              controller: controller,
              iconPath: 'assets/icons/weight_scale_icon.png',
              keyboardType: TextInputType.number,
              validator: (value) =>
                  (value == null || value.isEmpty) ? 'Required' : null,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Sets'), findsOneWidget);

    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Required'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '4');
    expect(formKey.currentState!.validate(), isTrue);
  });
}
