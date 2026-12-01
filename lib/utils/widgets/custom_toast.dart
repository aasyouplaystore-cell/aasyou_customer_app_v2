import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_styled_toast/flutter_styled_toast.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/config/theme.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/utils/widgets/custom_button.dart';
import 'package:aasyou/l10n/app_localizations.dart';

enum ToastType { success, error, warning, info, authGuard }

class ToastManager {
  static void show({
    required BuildContext context,
    required String message,
    bool fromAuthGuard = false,
    ToastType? type,
    bool showIcon = true,
    Color? backgroundColor,
    Color? textColor,
    double fontSize = 16.0,
    double borderRadius = 12.0,
    EdgeInsets padding =
        const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
    StyledToastPosition position = StyledToastPosition.bottom,
    Duration duration = const Duration(seconds: 3),
  }) {
    backgroundColor ??= _getBackgroundColor(type);
    textColor ??= _getTextColor(type);
    final icon = showIcon ? _getIcon(type, textColor) : null;

    final router = GoRouter.of(context);

    // customer-app-05: screen readers must hear the toast. The overlay is a
    // live region (TalkBack); iOS VoiceOver does not announce newly inserted
    // live regions, so announce there explicitly.
    final textDirection =
        Directionality.maybeOf(context) ?? TextDirection.ltr;
    final accessibleNavigation =
        MediaQuery.maybeOf(context)?.accessibleNavigation ?? false;
    if (accessibleNavigation && defaultTargetPlatform == TargetPlatform.iOS) {
      SemanticsService.announce(message, textDirection);
    }

    showToastWidget(
      Semantics(
        container: true,
        liveRegion: true,
        child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(borderRadius),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  icon,
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    message,
                    style: TextStyle(color: textColor, fontSize: fontSize),
                  ),
                ),
                if (fromAuthGuard) ...[
                  CustomButton(
                      onPressed: () {
                        router.go(AppRoutes.login);
                      },
                      child: Text(
                        AppLocalizations.of(context)!.signIn,
                        style: const TextStyle(color: Colors.white),
                      ))
                ]
              ],
            ),
          ),
        ),
      ),
      ),
      context: context,
      position: position,
      // customer-app-05: a screen-reader user needs time to reach the
      // "Sign In" action; only lengthened while TalkBack/VoiceOver is on.
      duration: fromAuthGuard && accessibleNavigation
          ? const Duration(seconds: 15)
          : type == ToastType.error
              ? const Duration(seconds: 5)
              : duration,
      animation: StyledToastAnimation.fade,
      reverseAnimation: StyledToastAnimation.fade,
      animDuration: Duration(milliseconds: fromAuthGuard ? 400 : 200),
      curve: Curves.easeIn,
      reverseCurve: Curves.easeOut,
      isIgnoring: false,
    );
  }

  // customer-app-05: same hues, darkened only until white 16sp text reaches
  // 4.5:1 (success #28A745 3.1:1 -> 4.52:1, info #17A2B8 3.0:1 -> 4.53:1).
  static const Color successBackground = Color(0xFF218838);
  static const Color infoBackground = Color(0xFF128293);

  static Color _getBackgroundColor(ToastType? type) {
    switch (type) {
      case ToastType.success:
        return successBackground;
      case ToastType.error:
        return const Color(0xFFDC3545);
      case ToastType.warning:
        return const Color(0xFFFFC107);
      case ToastType.info:
        return infoBackground;
      case ToastType.authGuard:
        // customer-app-04: white text on the auth-guard toast.
        return AppTheme.primaryColorAA;
      default:
        return const Color(0xCC333333);
    }
  }

  static Color _getTextColor(ToastType? type) {
    switch (type) {
      case ToastType.warning:
        return Colors.black;
      default:
        return Colors.white;
    }
  }

  static Icon? _getIcon(ToastType? type, Color color) {
    switch (type) {
      case ToastType.success:
        return Icon(Icons.check_circle_outline, color: color, size: 20);
      case ToastType.error:
        return Icon(Icons.error, color: color, size: 20);
      case ToastType.warning:
        return Icon(Icons.warning, color: color, size: 20);
      case ToastType.info:
        return Icon(Icons.info, color: color, size: 20);
      default:
        return null;
    }
  }
}
