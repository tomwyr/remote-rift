import 'package:flutter/material.dart';
import 'package:remote_rift_ui/remote_rift_ui.dart';

class const AppSearchField({
  super.key,
  required final String labelText,
  required final String hintText,
  required final ValueChanged<String> onChanged,
  final bool enabled = true,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.remoteRiftTheme.colorScheme;
    final mutedNavy = colors.navy.withValues(alpha: 0.65);
    final searchBorder = OutlineInputBorder(
      borderRadius: .circular(12),
      borderSide: BorderSide(color: colors.navy.withValues(alpha: 0.24)),
    );

    return TextField(
      enabled: enabled,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: labelText,
        labelStyle: TextStyle(color: mutedNavy),
        floatingLabelStyle: WidgetStateTextStyle.resolveWith((states) {
          final color = states.contains(WidgetState.focused) ? colors.cyan : mutedNavy;
          return TextStyle(color: color);
        }),
        hintText: hintText,
        hintStyle: TextStyle(color: mutedNavy),
        prefixIcon: const Icon(Icons.search, size: 20),
        prefixIconColor: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return colors.navy.withValues(alpha: 0.38);
          }
          if (states.contains(WidgetState.focused)) {
            return colors.cyan;
          }
          return mutedNavy;
        }),
        filled: true,
        fillColor: colors.navy.withValues(alpha: 0.04),
        contentPadding: const .symmetric(horizontal: 16, vertical: 14),
        border: searchBorder,
        enabledBorder: searchBorder,
        focusedBorder: searchBorder.copyWith(
          borderSide: BorderSide(color: colors.cyan, width: 2),
        ),
        disabledBorder: searchBorder.copyWith(
          borderSide: BorderSide(color: colors.navy.withValues(alpha: 0.12)),
        ),
      ),
    );
  }
}
