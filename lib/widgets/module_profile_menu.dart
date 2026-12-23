import 'package:flutter/material.dart';

// --- Reusable Header Profile Menu for Counter, Lab Test, and CRM ---
class ModuleProfileMenu extends StatelessWidget {
  final String moduleName;
  final String? shopName;
  final bool isDark;
  final bool isMobile;
  final int? subscriptionDaysLeft;
  final VoidCallback onSubscriptionTap;
  final Future<void> Function() onLogoutTap;

  const ModuleProfileMenu({
    super.key,
    required this.moduleName,
    this.shopName,
    required this.isDark,
    required this.isMobile,
    required this.subscriptionDaysLeft,
    required this.onSubscriptionTap,
    required this.onLogoutTap,
  });

  String get _displayName {
    final trimmed = shopName?.trim() ?? '';
    return trimmed.isNotEmpty ? '$trimmed $moduleName' : '$moduleName Admin';
  }

  PopupMenuItem<String> _buildSubscriptionMenuItem() {
    final days = subscriptionDaysLeft;
    final greenColor =
        isDark ? const Color(0xFF4ADE80) : const Color(0xFF166534);
    final amberColor =
        isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706);
    final Color color = days == null
        ? greenColor
        : (days == 0 ? Colors.red : (days <= 7 ? amberColor : greenColor));
    final String label = days == null
        ? 'Subscription'
        : (days == 0 ? 'Subscription (Expired)' : 'Subscription (${days}d left)');

    return PopupMenuItem<String>(
      value: 'subscription',
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.workspace_premium_rounded, size: 18, color: color),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayName = _displayName;
    final bgColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textColor = isDark ? Colors.white : const Color(0xFF1E293B);
    final subTextColor =
        isDark ? Colors.grey[400] : const Color(0xFF64748B);

    return PopupMenuButton<String>(
      offset: Offset(0, isMobile ? 45 : 52),
      color: bgColor,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: borderColor),
      ),
      onSelected: (value) async {
        if (value == 'logout') {
          await onLogoutTap();
        } else if (value == 'subscription') {
          onSubscriptionTap();
        }
      },
      itemBuilder: (context) => [
        if (isMobile) ...[
          PopupMenuItem<String>(
            enabled: false,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 200),
              child: Text(
                displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ),
          ),
          const PopupMenuDivider(height: 1),
        ],
        _buildSubscriptionMenuItem(),
        const PopupMenuItem<String>(
          value: 'logout',
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.logout, size: 18, color: Colors.red),
              SizedBox(width: 10),
              Text(
                'Logout',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.red,
                ),
              ),
            ],
          ),
        ),
      ],
      child: isMobile
          ? Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
                border: Border.all(color: borderColor),
              ),
              child: CircleAvatar(
                radius: 15,
                backgroundColor:
                    isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
                child: Icon(Icons.person, size: 18, color: textColor),
              ),
            )
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: bgColor,
                border: Border.all(color: borderColor),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 17,
                    backgroundColor: isDark
                        ? const Color(0xFF334155)
                        : const Color(0xFFF1F5F9),
                    child: Icon(Icons.person, size: 22, color: textColor),
                  ),
                  const SizedBox(width: 10),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 160),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Tooltip(
                          message: displayName,
                          child: Text(
                            displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: textColor,
                            ),
                          ),
                        ),
                        Text(
                          moduleName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11, color: subTextColor),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.keyboard_arrow_down, color: textColor, size: 18),
                ],
              ),
            ),
    );
  }
}
