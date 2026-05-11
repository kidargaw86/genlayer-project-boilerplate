import 'package:flutter/material.dart';
import 'package:mobile/core/theme/genbo_colors.dart';

class GenboUnderlinedField extends StatelessWidget {
  const GenboUnderlinedField({
    super.key,
    required this.label,
    required this.controller,
    this.prefixIcon,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.validator,
    this.hintText,
    this.accentUnderline = false,
    this.suffixIcon,
    this.maxLength,
    this.onChanged,
    this.onFieldSubmitted,
    this.focusNode,
    this.autovalidateMode = AutovalidateMode.disabled,
  });

  final String label;
  final TextEditingController controller;
  final IconData? prefixIcon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final String? Function(String?)? validator;
  final String? hintText;
  final bool accentUnderline;
  final Widget? suffixIcon;
  final int? maxLength;
  final void Function(String)? onChanged;
  final void Function(String)? onFieldSubmitted;
  final FocusNode? focusNode;
  final AutovalidateMode autovalidateMode;

  @override
  Widget build(BuildContext context) {
    final accent = accentUnderline ? GenboColors.coral : GenboColors.dividerMuted;
    final border = UnderlineInputBorder(
      borderSide: BorderSide(color: accent, width: accentUnderline ? 2 : 1),
    );
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      obscureText: obscureText,
      validator: validator,
      autovalidateMode: autovalidateMode,
      maxLength: maxLength,
      onChanged: onChanged,
      onFieldSubmitted: onFieldSubmitted,
      style: const TextStyle(color: GenboColors.label),
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        counterText: maxLength != null ? '' : null,
        errorStyle: const TextStyle(
          color: Colors.red,
          fontSize: 13,
          height: 1.25,
        ),
        errorMaxLines: 3,
        labelStyle: const TextStyle(color: GenboColors.label),
        hintStyle: const TextStyle(color: GenboColors.hint),
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, color: GenboColors.hint, size: 22)
            : null,
        suffixIcon: suffixIcon,
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: GenboColors.coral, width: 2),
        ),
        errorBorder: border.copyWith(
          borderSide: const BorderSide(color: Colors.red, width: 1),
        ),
        focusedErrorBorder: border.copyWith(
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
      ),
    );
  }
}

class GenboUnderlinedPasswordField extends StatefulWidget {
  const GenboUnderlinedPasswordField({
    super.key,
    required this.label,
    required this.controller,
    this.validator,
    this.hintText,
    this.accentUnderline = false,
    this.textInputAction,
    this.focusNode,
    this.onFieldSubmitted,
    this.autovalidateMode = AutovalidateMode.disabled,
  });

  final String label;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final String? hintText;
  final bool accentUnderline;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final void Function(String)? onFieldSubmitted;
  final AutovalidateMode autovalidateMode;

  @override
  State<GenboUnderlinedPasswordField> createState() =>
      _GenboUnderlinedPasswordFieldState();
}

class _GenboUnderlinedPasswordFieldState
    extends State<GenboUnderlinedPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return GenboUnderlinedField(
      label: widget.label,
      controller: widget.controller,
      prefixIcon: Icons.lock_outline_rounded,
      obscureText: _obscure,
      validator: widget.validator,
      hintText: widget.hintText,
      accentUnderline: widget.accentUnderline,
      textInputAction: widget.textInputAction,
      focusNode: widget.focusNode,
      onFieldSubmitted: widget.onFieldSubmitted,
      autovalidateMode: widget.autovalidateMode,
      suffixIcon: IconButton(
        tooltip: _obscure ? 'Show password' : 'Hide password',
        onPressed: () => setState(() => _obscure = !_obscure),
        icon: Icon(
          _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          color: GenboColors.hint,
        ),
      ),
    );
  }
}
