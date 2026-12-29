import 'dart:async';
import 'package:flutter/material.dart';

OverlayEntry? _activeTopSnackBar;
Timer? _activeTopSnackBarTimer;

void showTopSnackBar(
  BuildContext context,
  String message, {
  bool isError = false,
  bool isSuccess = false,
  Color? backgroundColor,
  Duration duration = const Duration(seconds: 3),
}) {
  _activeTopSnackBarTimer?.cancel();
  _activeTopSnackBar?.remove();
  _activeTopSnackBar = null;

  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;

  final isDark = Theme.of(context).brightness == Brightness.dark;
  final Color bg = backgroundColor ??
      (isError
          ? const Color(0xFFDC2626)
          : isSuccess
              ? const Color(0xFF16A34A)
              : (isDark ? const Color(0xFF1E293B) : const Color(0xFF0F172A)));
  final Color borderColor = isDark
      ? Colors.white.withValues(alpha: 0.16)
      : Colors.black.withValues(alpha: 0.08);
  final IconData icon = isError
      ? Icons.error_outline_rounded
      : isSuccess
          ? Icons.check_circle_outline_rounded
          : Icons.info_outline_rounded;

  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (ctx) => Positioned(
      top: MediaQuery.of(ctx).padding.top + 16,
      left: 16,
      right: 16,
      child: IgnorePointer(
        ignoring: false,
        child: Center(
          child: Material(
            color: Colors.transparent,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: borderColor),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.18),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        message,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () {
                        _activeTopSnackBarTimer?.cancel();
                        entry.remove();
                        if (_activeTopSnackBar == entry) {
                          _activeTopSnackBar = null;
                        }
                      },
                      child: Icon(
                        Icons.close_rounded,
                        color: Colors.white.withValues(alpha: 0.8),
                        size: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  _activeTopSnackBar = entry;
  overlay.insert(entry);
  _activeTopSnackBarTimer = Timer(duration, () {
    if (_activeTopSnackBar == entry) {
      entry.remove();
      _activeTopSnackBar = null;
    }
  });
}
