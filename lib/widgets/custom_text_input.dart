import 'package:flutter/material.dart';

class CustomTextInput extends StatelessWidget {
  final String label;
  final String? initialValue;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final bool readOnly;
  final VoidCallback? onTap;
  final IconData? icon;
  final int maxLines;

  const CustomTextInput({
    super.key,
    required this.label,
    this.initialValue,
    this.onChanged,
    this.validator,
    this.keyboardType,
    this.readOnly = false,
    this.onTap,
    this.icon,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: initialValue,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: icon != null ? Icon(icon) : null, // Show icon if provided
      ),
      onChanged: onChanged,
      validator: validator,
      keyboardType: keyboardType,
      readOnly: readOnly,
      onTap: onTap,
      maxLines: maxLines,
    );
  }
}
