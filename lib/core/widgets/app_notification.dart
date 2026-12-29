
import 'dart:async';
import 'package:flutter/material.dart';

enum NotificationType {
  success,
  error,
  congratulations,
  warning,
}

class AppNotification {
  static OverlayEntry? _currentEntry;
  static Timer? _dismissTimer;

  static void show(
    BuildContext context, {
    required String message,
    NotificationType type = NotificationType.success,
    Duration duration = const Duration(seconds: 2),
  }) {
    _dismissTimer?.cancel();
    _currentEntry?.remove();
    _currentEntry = null;

    final overlay = Overlay.of(context, rootOverlay: true);

    late final OverlayEntry entry;

    entry = OverlayEntry(
      builder: (context) => _NotificationPopup(
        message: message,
        type: type,
      ),
    );

    _currentEntry = entry;
    overlay.insert(entry);

    _dismissTimer = Timer(duration, () {
      if (entry.mounted) {
        entry.remove();
      }

      if (identical(_currentEntry, entry)) {
        _currentEntry = null;
      }
    });
  }
}

class _NotificationPopup extends StatelessWidget {
  final String message;
  final NotificationType type;

  const _NotificationPopup({
    required this.message,
    required this.type,
  });

  Color get accentColor {
    switch (type) {
      case NotificationType.success:
        return const Color(0xFF16A34A);
      case NotificationType.error:
        return const Color(0xFFDC2626);
      case NotificationType.congratulations:
        return const Color(0xFF7C3AED);
      case NotificationType.warning:
        return const Color(0xFFD97706);
    }
  }

  IconData get notificationIcon {
    switch (type) {
      case NotificationType.success:
        return Icons.check_circle_rounded;
      case NotificationType.error:
        return Icons.error_rounded;
      case NotificationType.congratulations:
        return Icons.emoji_events_rounded;
      case NotificationType.warning:
        return Icons.warning_rounded;
    }
  }

  String get heading {
    switch (type) {
      case NotificationType.success:
        return 'Success!';
      case NotificationType.error:
        return 'Oops!';
      case NotificationType.congratulations:
        return 'Congratulations!';
      case NotificationType.warning:
        return 'Attention!';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Material(
          color: Colors.transparent,
          child: Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutBack,
              builder: (context, value, child) {
                return Opacity(
                  opacity: value.clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(0, 20 * (1 - value)),
                    child: Transform.scale(
                      scale: 0.92 + (0.08 * value),
                      child: child,
                    ),
                  ),
                );
              },
              child: Container(
                constraints: const BoxConstraints(maxWidth: 350),
                margin: const EdgeInsets.symmetric(horizontal: 28),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.15),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.13),
                      blurRadius: 30,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      height: 55,
                      width: 55,
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        notificationIcon,
                        color: accentColor,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            heading,
                            style: TextStyle(
                              color: accentColor,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            message,
                            style: const TextStyle(
                              color: Color(0xFF475569),
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
