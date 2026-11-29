import 'package:flutter/material.dart';

import 'theme_extension.dart';
import 'theme_types.dart';

class RemoteRiftTheme {
  static ThemeData light({RemoteRiftButtonVariant buttonVariant = .medium}) {
    final colors = RemoteRiftColorScheme.light();

    final buttonMinSize = RemoteRiftThemeExtension.buttonSize(buttonVariant);
    final splashColor = colors.cyan.withValues(alpha: 0.10);
    final buttonStyle = ButtonStyle(
      overlayColor: .resolveWith((states) {
        return states.contains(WidgetState.pressed) ? splashColor : null;
      }),
    );

    return ThemeData(
      extensions: [
        RemoteRiftThemeExtension(
          buttonVariant: buttonVariant,
          appBarLeadingPadding: .only(left: 8),
          colorScheme: colors,
        ),
      ],
      colorScheme: .light(
        primary: colors.navy,
        onPrimary: colors.canvas,
        secondary: colors.gold,
        onSecondary: colors.navy,
        surface: colors.canvas,
        onSurface: colors.navy,
        error: colors.error,
      ),
      scaffoldBackgroundColor: colors.canvas,
      highlightColor: colors.cyan.withValues(alpha: 0.06),
      splashColor: splashColor,
      textTheme: Typography.material2021().black.apply(
        bodyColor: colors.navy,
        displayColor: colors.navy,
        fontFamily: 'packages/remote_rift_ui/Inter',
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.canvas,
        foregroundColor: colors.navy,
        elevation: 0,
        leadingWidth: 64,
        titleSpacing: 8,
        centerTitle: false,
        actionsPadding: .only(right: 8),
      ),
      dividerTheme: DividerThemeData(
        color: colors.gold.withValues(alpha: 0.65),
      ),
      cardTheme: CardThemeData(
        color: colors.canvas,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: .circular(16),
          side: .new(color: colors.navy.withValues(alpha: 0.12)),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: .all(.circular(8))),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.canvas,
        modalBackgroundColor: colors.canvas,
        shape: const RoundedRectangleBorder(
          borderRadius: .vertical(top: .circular(28)),
        ),
        dragHandleColor: colors.navy.withValues(alpha: 0.35),
      ),
      drawerTheme: DrawerThemeData(backgroundColor: colors.canvas),
      inputDecorationTheme: InputDecorationTheme(
        focusedBorder: UnderlineInputBorder(
          borderSide: .new(color: colors.cyan, width: 2),
        ),
        floatingLabelStyle: WidgetStateTextStyle.resolveWith((states) {
          final color = states.contains(WidgetState.focused) ? colors.cyan : Colors.grey;
          return TextStyle(color: color);
        }),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: colors.cyan),
      switchTheme: SwitchThemeData(
        materialTapTargetSize: .shrinkWrap,
        thumbColor: .resolveWith((states) {
          return states.contains(WidgetState.selected) ? colors.canvas : colors.navy;
        }),
        trackColor: .resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? colors.navy
              : colors.navy.withValues(alpha: .04);
        }),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: buttonStyle.copyWith(
          backgroundColor: ButtonStyleButton.defaultColor(colors.navy, null),
          foregroundColor: ButtonStyleButton.defaultColor(colors.canvas, null),
          minimumSize: .all(buttonMinSize),
          shape: .all(
            RoundedRectangleBorder(
              borderRadius: .circular(12),
              side: BorderSide(color: colors.navy),
            ),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: buttonStyle.copyWith(
          foregroundColor: ButtonStyleButton.defaultColor(colors.navy, null),
          minimumSize: .all(buttonMinSize),
          side: .all(BorderSide(color: colors.navy.withValues(alpha: 0.55))),
          shape: .all(RoundedRectangleBorder(borderRadius: .circular(12))),
        ),
      ),
      textButtonTheme: TextButtonThemeData(style: buttonStyle),
      iconButtonTheme: IconButtonThemeData(style: buttonStyle),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.navy,
        selectionHandleColor: colors.navy,
        selectionColor: colors.cyan.withValues(alpha: 0.2),
      ),
    );
  }

  static Widget builder({required Widget child}) {
    return Builder(
      builder: (context) {
        final theme = Theme.of(context);
        final themeExtension = RemoteRiftThemeExtension.of(context);

        final buttonTextStyle = WidgetStateProperty.all(
          RemoteRiftThemeExtension.buttonTextStyle(
            themeExtension.buttonVariant,
            theme,
          ),
        );

        final modifiedTheme = theme.copyWith(
          appBarTheme: theme.appBarTheme.copyWith(
            titleTextStyle: theme.textTheme.headlineSmall,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: theme.elevatedButtonTheme.style!.copyWith(
              textStyle: buttonTextStyle,
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: theme.outlinedButtonTheme.style!.copyWith(
              textStyle: buttonTextStyle,
            ),
          ),
        );

        return Theme(data: modifiedTheme, child: child);
      },
    );
  }
}
