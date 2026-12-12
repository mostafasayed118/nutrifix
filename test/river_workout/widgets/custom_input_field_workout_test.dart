import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/widget/custom_input_field.dart';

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
            child: CustomInputField(
              label: 'Sets',
              controller: controller,
              requireValidator: true,
              prefix: Image.asset(
                'assets/icons/weight_scale_icon.png',
                width: 24,
                height: 24,
                fit: BoxFit.contain,
              ),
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
