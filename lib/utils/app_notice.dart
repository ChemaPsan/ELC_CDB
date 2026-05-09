import 'package:flutter/material.dart';

import 'app_colors.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

enum AppNoticeType { info, success, warning, error }

class AppNotice {
  AppNotice._();

  static OverlayEntry? _currentEntry;

  static void show(
    BuildContext context,
    String message, {
    AppNoticeType type = AppNoticeType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    final overlay =
        Overlay.maybeOf(context, rootOverlay: true) ??
        appNavigatorKey.currentState?.overlay;

    if (overlay == null || message.trim().isEmpty) return;

    _currentEntry?.remove();

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _AppNoticeBanner(message: message, type: type),
    );
    _currentEntry = entry;
    overlay.insert(entry);

    Future.delayed(duration, () {
      if (_currentEntry == entry) {
        _currentEntry = null;
        entry.remove();
      }
    });
  }
}

class _AppNoticeBanner extends StatelessWidget {
  final String message;
  final AppNoticeType type;

  const _AppNoticeBanner({required this.message, required this.type});

  @override
  Widget build(BuildContext context) {
    final isDark = CdbColors.isDark(context);
    final accent = switch (type) {
      AppNoticeType.success => CdbColors.income,
      AppNoticeType.warning => CdbColors.warning,
      AppNoticeType.error => CdbColors.expense,
      AppNoticeType.info => CdbColors.brand,
    };
    final icon = switch (type) {
      AppNoticeType.success => Icons.check_circle_rounded,
      AppNoticeType.warning => Icons.info_rounded,
      AppNoticeType.error => Icons.error_rounded,
      AppNoticeType.info => Icons.notifications_rounded,
    };
    final background = isDark ? CdbColors.darkPanelSoft : CdbColors.white;
    final border = isDark ? CdbColors.darkLine : CdbColors.purpleBorder;

    return Positioned(
      left: 16,
      right: 16,
      top: MediaQuery.paddingOf(context).top + 14,
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, (1 - value) * -12),
                child: child,
              ),
            );
          },
          child: Material(
            color: Colors.transparent,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 560),
              margin: const EdgeInsets.symmetric(horizontal: 2),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: border.withValues(alpha: 0.7)),
                boxShadow: [
                  BoxShadow(
                    color: CdbColors.black.withValues(alpha: isDark ? 0.45 : 0.18),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          accent,
                          type == AppNoticeType.info
                              ? CdbColors.accentPink
                              : accent.withValues(alpha: 0.72),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: CdbColors.white, size: 19),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      message,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: CdbColors.textStrongOf(context),
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                        height: 1.25,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
