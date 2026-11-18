import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final String hintText;
  final IconData prefixIcon;
  final bool isPassword;
  final bool hasError;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;

  const CustomTextField({
    Key? key,
    required this.hintText,
    required this.prefixIcon,
    this.isPassword = false,
    this.hasError = false,
    this.controller,
    this.validator,
    this.keyboardType,
  }) : super(key: key);

  OutlineInputBorder _border(Color color, double width) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      obscureText: isPassword,
      obscuringCharacter: '*',
      style: TextStyle(
        color: hasError ? Colors.red.shade900 : Colors.black87,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: Icon(
          prefixIcon,
          color: hasError ? Colors.red : Colors.grey,
        ),
        suffixIcon: hasError
            ? const Icon(Icons.error, color: Colors.red)
            : null,
        contentPadding:
        const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        filled: true,
        fillColor: Colors.white,
        errorStyle: const TextStyle(fontSize: 12),
        enabledBorder: _border(
            hasError ? Colors.red : Colors.grey.shade300, hasError ? 1.5 : 1.0),
        focusedBorder:
        _border(hasError ? Colors.red : const Color(0xFF1565C0), 1.5),
        errorBorder: _border(Colors.red, 1.5),
        focusedErrorBorder: _border(Colors.red, 1.5),
      ),
    );
  }
}