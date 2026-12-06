import 'package:material_ui/material_ui.dart';

class TextForm extends StatelessWidget {
  const TextForm({
    super.key,
    this.controller,
    this.initialValue,
    this.textInputType,
    this.labelText,
    this.inputBoxWidth,
    this.inputBoxHeight,
    this.floatingLabelBehavior,
    this.onChanged,
    this.onFieldSubmitted,
    this.validator,
    this.maxLength,
    this.textCapitalization = TextCapitalization.none,
    this.autofocus = false,
    this.prefixIcon,
    this.suffixIcon,
    this.hintText,
    this.readOnly = false,
    this.onTap,
  });

  final TextEditingController? controller;
  final String? initialValue;
  final TextInputType? textInputType;
  final String? labelText;
  final double? inputBoxWidth;
  final double? inputBoxHeight;
  final FloatingLabelBehavior? floatingLabelBehavior;
  final Function(String)? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final FormFieldValidator<String>? validator;
  final int? maxLength;
  final TextCapitalization textCapitalization;
  final bool autofocus;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final String? hintText;
  final bool readOnly;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Colors.black26),
    );

    return SizedBox(
      width: inputBoxWidth,
      height: inputBoxHeight,
      child: TextFormField(
        controller: controller,
        initialValue: initialValue,
        keyboardType: textInputType,
        textCapitalization: textCapitalization,
        autofocus: autofocus,
        maxLength: maxLength,
        readOnly: readOnly,
        onTap: onTap,
        onChanged: onChanged,
        onFieldSubmitted: onFieldSubmitted,
        validator: validator,
        style: const TextStyle(fontSize: 14, color: Colors.black),
        decoration: InputDecoration(
          labelText: labelText,
          hintText: hintText,
          floatingLabelBehavior:
              floatingLabelBehavior ?? FloatingLabelBehavior.auto,
          labelStyle: const TextStyle(
            color: Colors.black54,
            fontSize: 13,
            fontWeight: FontWeight.w400,
          ),
          floatingLabelStyle: const TextStyle(
            color: Colors.black,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          prefixIcon: prefixIcon == null
              ? null
              : Icon(prefixIcon, color: Colors.black54, size: 20),
          suffixIcon: suffixIcon == null
              ? null
              : Icon(suffixIcon, color: Colors.black54, size: 20),
          hintStyle: const TextStyle(color: Colors.black38, fontSize: 14),
          isDense: true,
          filled: true,
          fillColor: Colors.black.withValues(alpha: 0.035),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
          border: outline,
          enabledBorder: outline,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.black, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.redAccent),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
          ),
          counterStyle: const TextStyle(color: Colors.black54, fontSize: 11),
        ),
      ),
    );
  }
}
