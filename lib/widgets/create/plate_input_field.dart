import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sentinela/helpers/text_uppercase_formater.dart';

/// Campo de placa em texto único (Mercosul `ABC1D23` ou antiga `ABC1234`).
///
/// Um único [TextFormField] permite que o teclado do Android aprenda e sugira
/// placas digitadas anteriormente, o que não acontece com caixas separadas por
/// caractere.
class PlateInputField extends StatelessWidget {
  const PlateInputField({
    super.key,
    required this.controller,
    this.validator,
    this.onChanged,
    this.showCameraButton = false,
    this.onCameraTap,
    this.helperText,
  });

  final TextEditingController controller;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final bool showCameraButton;
  final VoidCallback? onCameraTap;
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      onChanged: onChanged,
      textCapitalization: TextCapitalization.characters,
      keyboardType: TextInputType.text,
      enableSuggestions: true,
      inputFormatters: [
        UpperCaseTextFormatter(),
        FilteringTextInputFormatter.allow(RegExp(r'[A-Z0-9]')),
        LengthLimitingTextInputFormatter(7),
      ],
      decoration: InputDecoration(
        hintText: 'ABC1D23',
        helperText: helperText,
        helperMaxLines: 20,
        helperStyle: const TextStyle(fontSize: 11),
        suffixIcon: showCameraButton
            ? IconButton(
                onPressed: onCameraTap,
                icon: const Icon(Icons.camera_alt),
                tooltip: 'Ler placa pela câmera',
              )
            : null,
      ),
    );
  }
}
