import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/app_palette.dart';

class FieldLabel extends StatelessWidget {
  const FieldLabel(
    this.label, {
    super.key,
    this.required = false,
    this.color,
    this.bottomSpacing = 8,
  });

  final String label;
  final bool required;
  final Color? color;
  final double bottomSpacing;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: bottomSpacing),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: GoogleFonts.oswald(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color ?? palette.onSurfaceVariant,
            ),
          ),
          if (required)
            Text(
              ' *',
              style: GoogleFonts.oswald(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: BrandColors.pink,
              ),
            ),
        ],
      ),
    );
  }
}

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.prefixIcon,
    this.suffix,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.maxLines = 1,
    this.minLines,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.readOnly = false,
    this.onTap,
    this.inputFormatters,
    this.autofillHints,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.textCapitalization = TextCapitalization.sentences,
    this.autofocus = false,
    this.focusNode,
    this.fillColor,
    this.contentPadding,
    this.textStyle,
    this.labelColor,
    this.labelGap = 8,
    this.underline = false,
    this.hintFontSize,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final IconData? prefixIcon;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final int maxLines;
  final int? minLines;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final bool readOnly;
  final VoidCallback? onTap;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final bool autocorrect;
  final bool enableSuggestions;
  final TextCapitalization textCapitalization;
  final bool autofocus;
  final FocusNode? focusNode;
  final Color? fillColor;
  final EdgeInsets? contentPadding;
  final TextStyle? textStyle;
  final Color? labelColor;
  final double labelGap;
  final bool underline;
  final double? hintFontSize;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null)
          FieldLabel(label!, color: labelColor, bottomSpacing: labelGap),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          obscureText: obscureText,
          maxLines: maxLines,
          minLines: minLines,
          validator: validator,
          onChanged: onChanged,
          onFieldSubmitted: onFieldSubmitted,
          readOnly: readOnly,
          onTap: onTap,
          inputFormatters: inputFormatters,
          autofillHints: autofillHints,
          autocorrect: autocorrect,
          enableSuggestions: enableSuggestions,
          textCapitalization: textCapitalization,
          autofocus: autofocus,
          focusNode: focusNode,
          style:
              textStyle ??
              GoogleFonts.oswald(fontSize: 15, color: palette.onSurface),
          decoration: InputDecoration(
            hintText: hint,
            isDense: underline,
            suffixIconConstraints: underline
                ? const BoxConstraints.tightFor(width: 36, height: 36)
                : null,
            hintStyle: hintFontSize == null
                ? null
                : GoogleFonts.oswald(
                    fontSize: hintFontSize,
                    color: palette.outline,
                  ),
            prefixIcon: prefixIcon == null ? null : Icon(prefixIcon, size: 20),
            suffixIcon: suffix,
            filled: underline ? false : null,
            fillColor: underline ? Colors.transparent : fillColor,
            contentPadding: contentPadding,
            border: underline
                ? UnderlineInputBorder(
                    borderSide: BorderSide(color: palette.outlineVariant),
                  )
                : null,
            enabledBorder: underline
                ? UnderlineInputBorder(
                    borderSide: BorderSide(color: palette.outlineVariant),
                  )
                : null,
            focusedBorder: underline
                ? UnderlineInputBorder(
                    borderSide: BorderSide(color: palette.primary),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

class AppDropdownField<T> extends StatelessWidget {
  const AppDropdownField({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.label,
    this.hint,
  });

  final T value;
  final List<T> items;
  final ValueChanged<T?> onChanged;
  final String? label;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) FieldLabel(label!),
        DropdownButtonFormField<T>(
          initialValue: value,
          isExpanded: true,
          items: items
              .map(
                (item) => DropdownMenuItem<T>(
                  value: item,
                  child: Text(
                    item.toString(),
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.oswald(
                      fontSize: 15,
                      color: palette.onSurface,
                    ),
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
          hint: hint == null ? null : Text(hint!),
          style: GoogleFonts.oswald(fontSize: 15, color: palette.onSurface),
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 20,
            color: palette.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
