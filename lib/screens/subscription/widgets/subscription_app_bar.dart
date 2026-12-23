import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../services/auth_service.dart';
import '../../counter/widgets/auth/logout_confirmation_dialog.dart';
import 'subscription_status_widgets.dart';

// --- Responsive AppBar for Subscription Screen ---
class SubscriptionAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final bool isDark;
  final bool isMobile;
  final bool isRefreshing;
  final VoidCallback onRefresh;
  final VoidCallback onToggleTheme;

  const SubscriptionAppBar({
    super.key,
    required this.isDark,
    required this.isMobile,
    required this.isRefreshing,
    required this.onRefresh,
    required this.onToggleTheme,
  });

  @override
  Size get preferredSize => Size.fromHeight(isMobile ? 64 : 88);

  Future<void> _handleLogout(BuildContext context) async {
    final shouldLogout = await LogoutConfirmationDialog.show(context);
    if (!shouldLogout || !context.mounted) return;
    await AuthService.logout();
    if (context.mounted) {
      context.go('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: isMobile ? 64 : 88,
      automaticallyImplyLeading: false,
      leadingWidth: isMobile ? 156 : 230,
      leading: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        child: SizedBox(
          height: isMobile ? 64 : 88,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              IconButton(
                tooltip: 'Back to Counter',
                padding: isMobile ? EdgeInsets.zero : const EdgeInsets.all(8),
                constraints: isMobile
                    ? const BoxConstraints(minWidth: 40, minHeight: 40)
                    : null,
                onPressed: () => context.go('/counter/billing'),
                icon: Icon(
                  Icons.arrow_back_rounded,
                  color: isDark ? Colors.white : const Color(0xFF1E293B),
                ),
              ),
              SizedBox(
                width: isMobile ? 80 : 160,
                height: isMobile ? 64 : 88,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: OverflowBox(
                    maxHeight: isMobile ? 72 : 160,
                    maxWidth: isMobile ? 80 : 200,
                    alignment: Alignment.centerLeft,
                    child: Image.asset(
                      isDark ? 'assets/icon.png' : 'assets/iconn.png',
                      height: isMobile ? 72 : 160,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      centerTitle: true,
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      elevation: 0,
      title: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          'Subscription Plans',
          style: TextStyle(
            fontSize: isMobile ? 17 : 22,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : const Color(0xFF1E293B),
          ),
        ),
      ),
      actions: [
        Flexible(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!isMobile) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: SubscriptionLiveClock(isDark: isDark),
                ),
                const SizedBox(width: 8),
              ],
              IconButton(
                tooltip: 'Refresh',
                onPressed: isRefreshing ? null : onRefresh,
                icon: isRefreshing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        Icons.refresh_rounded,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                      ),
              ),
              IconButton(
                onPressed: onToggleTheme,
                icon: Icon(
                  isDark ? Icons.light_mode : Icons.dark_mode,
                  color: isDark ? Colors.white : const Color(0xFF1E293B),
                ),
              ),
              if (isMobile)
                IconButton(
                  tooltip: 'Logout',
                  onPressed: () => _handleLogout(context),
                  icon: const Icon(Icons.logout_rounded, color: Colors.red),
                )
              else ...[
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 22),
                  child: OutlinedButton.icon(
                    onPressed: () => _handleLogout(context),
                    icon: const Icon(Icons.logout_rounded,
                        size: 16, color: Colors.red),
                    label: const Text(
                      'Logout',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.red,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
              ],
            ],
          ),
        ),
        ),
      ],
    );
  }
}
