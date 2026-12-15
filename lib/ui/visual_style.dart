import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The few shared visual values used by PhotoTree's navigation and overlays.
/// Photo content and application state do not belong to this component.
abstract final class PhotoTreeStyle {
  static Icon disclosureChevron(ColorScheme colors) => Icon(
    Icons.chevron_right_rounded,
    size: 20,
    color: colors.onSurfaceVariant.withValues(
      alpha: colors.brightness == Brightness.dark ? .55 : .62,
    ),
  );

  static const lightBackground = Color(0xFFF2F2F7);
  static const darkBackground = Color(0xFF000000);
  static const lightSurface = Color(0xFFFFFFFF);
  static const darkSurface = Color(0xFF1E1E20);
  static const lightText = Color(0xFF1D1D1F);
  static const darkText = Color(0xFFF5F5F7);
  static const lightSecondary = Color(0xFF515156);
  static const darkSecondary = Color(0xFFC7C7CC);
  static const lightAccent = Color(0xFF005BB8);
  static const darkAccent = Color(0xFF6EB4FF);
  static const lightDanger = Color(0xFFB31924);
  static const darkDanger = Color(0xFFFF959F);
  static const tabularFigures = [ui.FontFeature.tabularFigures()];
  static const sidebarLightSecondary = Color(0xFF333338);
  static const sidebarDarkSecondary = Color(0xFFE4E4EA);
  static const lightSegmentedTrack = Color(0xFFEEEEF2);
  static const darkSegmentedTrack = Color(0xFF141416);
  static const lightSegmentedThumb = Color(0xFFFFFFFF);
  static const darkSegmentedThumb = Color(0xFF2E2E33);
  static const toolbarRadius = BorderRadius.all(Radius.circular(20));
  static const cardRadius = BorderRadius.all(Radius.circular(16));
  static const menuRadius = BorderRadius.all(Radius.circular(18));
  static const panelRadius = BorderRadius.all(Radius.circular(26));
  static const selectionRadius = BorderRadius.all(Radius.circular(12));
}

const menuHairlineDivider = PopupMenuDivider(
  height: 9,
  thickness: .5,
  indent: 14,
  endIndent: 14,
);

// Edge-to-edge uses the page's own background. Older Android navigation bars
// can sit outside that canvas, so give them the matching opaque fallback too.
SystemUiOverlayStyle photoTreeSystemUiStyle(
  Brightness brightness, {
  Color? navigationBarColor,
}) {
  final icons = brightness == Brightness.dark
      ? Brightness.light
      : Brightness.dark;
  return SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarBrightness: brightness,
    statusBarIconBrightness: icons,
    systemStatusBarContrastEnforced: false,
    systemNavigationBarColor:
        navigationBarColor ??
        (brightness == Brightness.dark
            ? PhotoTreeStyle.darkBackground
            : PhotoTreeStyle.lightBackground),
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarIconBrightness: icons,
    systemNavigationBarContrastEnforced: false,
  );
}

/// Fallback for custom navigation chrome; route-local AppBars and the viewer
/// supply their own status-bar annotation where they cover this region.
Widget photoTreeAppBuilder(BuildContext context, Widget? child) =>
    AnnotatedRegion<SystemUiOverlayStyle>(
      value: photoTreeSystemUiStyle(Theme.of(context).brightness),
      child: child ?? const SizedBox.shrink(),
    );

ThemeData photoTreeTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final surface = dark
      ? PhotoTreeStyle.darkSurface
      : PhotoTreeStyle.lightSurface;
  final text = dark ? PhotoTreeStyle.darkText : PhotoTreeStyle.lightText;
  final secondary = dark
      ? PhotoTreeStyle.darkSecondary
      : PhotoTreeStyle.lightSecondary;
  final colors =
      ColorScheme.fromSeed(
        seedColor: PhotoTreeStyle.lightAccent,
        brightness: brightness,
      ).copyWith(
        primary: dark ? PhotoTreeStyle.darkAccent : PhotoTreeStyle.lightAccent,
        onPrimary: dark ? PhotoTreeStyle.darkBackground : Colors.white,
        primaryContainer: dark
            ? const Color(0xFF1A3352)
            : const Color(0xFFE5F1FF),
        onPrimaryContainer: dark
            ? PhotoTreeStyle.darkAccent
            : PhotoTreeStyle.lightAccent,
        surface: surface,
        onSurface: text,
        onSurfaceVariant: secondary,
        error: dark ? PhotoTreeStyle.darkDanger : PhotoTreeStyle.lightDanger,
        onError: dark ? PhotoTreeStyle.darkSurface : Colors.white,
      );
  TextStyle role(double size, double line, FontWeight weight, [Color? color]) =>
      TextStyle(
        fontFamily: 'Inter',
        fontFamilyFallback: const ['Noto Sans SC'],
        fontSize: size,
        height: line / size,
        fontWeight: weight,
        letterSpacing: switch (size) {
          20 => -.4,
          18 => -.35,
          17 => -.30,
          16 || 15 => -.15,
          13 => .05,
          _ => 0,
        },
        fontFeatures: size == 12 || size == 17
            ? PhotoTreeStyle.tabularFigures
            : null,
        color: color ?? text,
      );
  final headline = role(20, 27, FontWeight.w600);
  final body = role(15, 21, FontWeight.w400);
  final auxiliary = role(12, 17, FontWeight.w400, secondary);
  final button = role(16, 22, FontWeight.w600);
  final title = role(18, 24, FontWeight.w600);
  final confirmation = role(17, 22, FontWeight.w600);
  final section = role(13, 18, FontWeight.w600, secondary);
  final base = ThemeData(
    useMaterial3: true,
    splashFactory: NoSplash.splashFactory,
    highlightColor: text.withValues(alpha: .08),
    hoverColor: text.withValues(alpha: .06),
    fontFamily: 'Inter',
    fontFamilyFallback: const ['Noto Sans SC'],
    brightness: brightness,
    colorScheme: colors,
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    scaffoldBackgroundColor: dark
        ? PhotoTreeStyle.darkBackground
        : PhotoTreeStyle.lightBackground,
  );
  const buttonShape = RoundedRectangleBorder(
    borderRadius: PhotoTreeStyle.selectionRadius,
  );
  return base.copyWith(
    switchTheme: SwitchThemeData(
      // A null glyph reserves the full M3 thumb radius without painting an icon.
      thumbIcon: const WidgetStatePropertyAll(Icon(null, size: 16)),
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? Colors.white.withValues(alpha: .8)
            : Colors.white,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      trackOutlineWidth: const WidgetStatePropertyAll(0),
      trackColor: WidgetStateProperty.resolveWith((states) {
        final active = states.contains(WidgetState.selected);
        final tint = active
            ? (dark ? const Color(0xFF289842) : const Color(0xFF248A3D))
            : (dark ? const Color(0xFF6E6E73) : const Color(0xFF8A8A90));
        return states.contains(WidgetState.disabled)
            ? tint.withValues(alpha: .5)
            : tint;
      }),
    ),
    textTheme: base.textTheme.copyWith(
      headlineSmall: headline,
      titleLarge: title,
      titleMedium: confirmation,
      titleSmall: section,
      bodyLarge: body,
      bodyMedium: body,
      bodySmall: auxiliary,
      labelLarge: button,
      labelMedium: section,
      labelSmall: auxiliary,
    ),
    cardTheme: CardThemeData(
      color: surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: PhotoTreeStyle.cardRadius,
        side: BorderSide(
          width: .5,
          color: colors.onSurface.withValues(alpha: dark ? .12 : .07),
        ),
      ),
      clipBehavior: Clip.antiAlias,
    ),
    dividerTheme: DividerThemeData(
      color: dark ? const Color(0xFF48484C) : const Color(0xFFDADADD),
      thickness: .5,
      space: .5,
    ),
    listTileTheme: ListTileThemeData(
      minTileHeight: 48,
      horizontalTitleGap: 12,
      titleTextStyle: body,
      subtitleTextStyle: auxiliary,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      contentTextStyle: body.copyWith(
        color: dark ? PhotoTreeStyle.lightText : PhotoTreeStyle.darkText,
      ),
    ),
    appBarTheme: AppBarThemeData(
      systemOverlayStyle: photoTreeSystemUiStyle(brightness),
      backgroundColor: base.scaffoldBackgroundColor,
      titleSpacing: 4,
      surfaceTintColor: Colors.transparent,
      foregroundColor: text,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: title,
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: buttonShape,
        minimumSize: const Size(48, 48),
        textStyle: button.copyWith(fontWeight: FontWeight.w500),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: buttonShape,
        minimumSize: const Size(48, 48),
        textStyle: button,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: buttonShape,
        minimumSize: const Size(48, 48),
        textStyle: button.copyWith(fontWeight: FontWeight.w500),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: PhotoTreeStyle.panelRadius,
      ),
      titleTextStyle: confirmation,
      contentTextStyle: body,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: surface,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shadowColor: dark ? const Color(0x52000000) : const Color(0x1A000000),
      shape: RoundedRectangleBorder(
        borderRadius: PhotoTreeStyle.menuRadius,
        side: BorderSide(
          width: .5,
          color: dark ? const Color(0x24FFFFFF) : const Color(0x14000000),
        ),
      ),
      textStyle: body,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: surface,
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    ),
  );
}

/// A clipped, local glass surface. Callers disable [enabled] when a second
/// overlay covers it, so overlapping surfaces need not filter the same content.
/// Disabling blur keeps the material; reduced motion and important body content
/// use an opaque surface instead. This widget never owns navigation or state.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.borderRadius,
    this.enabled = true,
    this.dark = false,
    this.highOpacity = false,
    this.opacity,
  }) : assert(opacity == null || (opacity >= 0 && opacity <= 1));

  final Widget child;
  final BorderRadius? borderRadius;
  final bool enabled;
  final bool dark;
  final bool highOpacity;

  /// Only the sidebar supplies its user preference. This changes the surface
  /// fill, never the opacity of text, icons, thumbnails or other descendants.
  final double? opacity;

  @override
  Widget build(BuildContext context) {
    final isDark = dark || Theme.of(context).brightness == Brightness.dark;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final radius = borderRadius ?? PhotoTreeStyle.toolbarRadius;
    final color = isDark
        ? PhotoTreeStyle.darkSurface
        : PhotoTreeStyle.lightSurface;
    final frostedAlpha = isDark ? .84 : .86;
    final alpha = reduced || highOpacity
        ? 1.0
        : opacity ?? (enabled ? frostedAlpha : .94);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: isDark ? const Color(0x33000000) : const Color(0x14000000),
            blurRadius: 24,
            spreadRadius: -4,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: isDark ? const Color(0x24000000) : const Color(0x0C000000),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          enabled: enabled && !reduced && !highOpacity && alpha < 1,
          filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color.withValues(alpha: alpha),
              borderRadius: radius,
              border: Border.all(
                width: .5,
                color: isDark
                    ? const Color(0x28FFFFFF)
                    : const Color(0x14000000),
              ),
            ),
            child: Material(type: MaterialType.transparency, child: child),
          ),
        ),
      ),
    );
  }
}

/// Existing secondary pages retain Android's back navigation. Measure the title
/// with the same style as rendering, so large text gets space rather than clips.
AppBar photoTreePageBar(
  BuildContext context, {
  required String title,
  Widget? leading,
  List<Widget>? actions,
}) {
  final scaler = MediaQuery.textScalerOf(context);
  final style =
      Theme.of(context).appBarTheme.titleTextStyle ??
      Theme.of(context).textTheme.titleLarge!;
  final leadingWidth = leading == null ? 56.0 : scaler.scale(16) * 2 + 32;
  final actionWidth = (actions?.length ?? 0) * (scaler.scale(16) * 4 + 32);
  final width =
      (MediaQuery.sizeOf(context).width - leadingWidth - actionWidth - 32)
          .clamp(48.0, double.infinity);
  final painter = TextPainter(
    text: TextSpan(text: title, style: style),
    textScaler: scaler,
    textDirection: Directionality.of(context),
  )..layout(maxWidth: width);
  final height = (painter.height.ceilToDouble() + 16).clamp(
    56.0,
    double.infinity,
  );
  painter.dispose();
  return AppBar(
    title: Text(
      title,
      softWrap: true,
      overflow: TextOverflow.visible,
      textScaler: scaler,
    ),
    leading:
        leading ??
        (ModalRoute.of(context)?.impliesAppBarDismissal == true
            ? IconButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => Navigator.maybePop(context),
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
              )
            : null),
    leadingWidth: leadingWidth,
    actions: actions,
    toolbarHeight: height,
  );
}

class SettingsIcon extends StatelessWidget {
  const SettingsIcon(this.icon, {super.key});
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: .11),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, size: 18, color: colors.primary),
    );
  }
}

class MediaStatusBadge extends StatelessWidget {
  const MediaStatusBadge({super.key});
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: 36,
      backgroundColor: colors.primaryContainer.withValues(alpha: .6),
      child: Icon(
        Icons.photo_library_outlined,
        size: 32,
        color: colors.primary,
      ),
    );
  }
}

class InsetHint extends StatelessWidget {
  const InsetHint(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: .05),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(text, style: Theme.of(context).textTheme.bodySmall),
  );
}

class LibraryNotice extends StatelessWidget {
  const LibraryNotice({super.key, required this.content, required this.action});
  final Widget content, action;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 2),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: PhotoTreeStyle.cardRadius,
          border: Border.all(
            width: .5,
            color: colors.onSurface.withValues(alpha: .1),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Icon(Icons.info_outline_rounded, color: colors.primary, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: DefaultTextStyle(
                  style: Theme.of(context).textTheme.bodySmall!,
                  child: content,
                ),
              ),
              const SizedBox(width: 4),
              Flexible(fit: FlexFit.loose, child: action),
            ],
          ),
        ),
      ),
    );
  }
}
