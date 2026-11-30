import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sentinela/widgets/create/plate_input_field.dart';

void main() {
  testWidgets('normaliza a placa em um único campo', (tester) async {
    final controller = TextEditingController();
    String? emitted;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PlateInputField(
            controller: controller,
            onChanged: (v) => emitted = v,
          ),
        ),
      ),
    );

    expect(find.byType(TextFormField), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'abc1d23');
    await tester.pump();

    expect(controller.text, 'ABC1D23');
    expect(emitted, 'ABC1D23');
    controller.dispose();
  });

  testWidgets('limita a placa a 7 caracteres', (tester) async {
    final controller = TextEditingController();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: PlateInputField(controller: controller)),
      ),
    );

    await tester.enterText(find.byType(TextFormField), 'ABC1D23X');
    await tester.pump();

    expect(controller.text, 'ABC1D23');
    controller.dispose();
  });

  testWidgets('exibe o valor externo (câmera)', (tester) async {
    final controller = TextEditingController();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: PlateInputField(controller: controller)),
      ),
    );

    controller.text = 'ABC6D23';
    await tester.pump();

    expect(
      tester.widget<TextFormField>(find.byType(TextFormField)).controller!.text,
      'ABC6D23',
    );
    controller.dispose();
  });

  testWidgets('dispara a leitura pela câmera', (tester) async {
    final controller = TextEditingController();
    var tapped = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PlateInputField(
            controller: controller,
            showCameraButton: true,
            onCameraTap: () => tapped++,
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Ler placa pela câmera'));

    expect(tapped, 1);
    controller.dispose();
  });

  testWidgets('valida placa incompleta', (tester) async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Form(
            key: formKey,
            child: PlateInputField(
              controller: controller,
              validator: (v) =>
                  v == null || v.length < 7 ? 'Digite a placa completa' : null,
            ),
          ),
        ),
      ),
    );

    formKey.currentState!.validate();
    await tester.pump();
    expect(find.text('Digite a placa completa'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'ABC1D23');
    formKey.currentState!.validate();
    await tester.pump();
    expect(find.text('Digite a placa completa'), findsNothing);
    controller.dispose();
  });
}
