import 'dart:async';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:intl/intl.dart';
import '../../../utils/responsive.dart';
import '../../../utils/server_time_helper.dart';
import '../../../widgets/module_profile_menu.dart';

// --- Lab Dashboard Header ---
class LabDashboardHeader extends StatelessWidget {
  final bool isDesktop;
  final bool isDark;
  final String? shopName;
  final int? subscriptionDaysLeft;
  final VoidCallback onMenuTap;
  final VoidCallback onRefreshTap;
  final VoidCallback onSubscriptionTap;
  final Future<void> Function() onLogoutTap;

  const LabDashboardHeader({
    super.key,
    required this.isDesktop,
    required this.isDark,
    required this.shopName,
    required this.subscriptionDaysLeft,
    required this.onMenuTap,
    required this.onRefreshTap,
    required this.onSubscriptionTap,
    required this.onLogoutTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 85,
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 24 : 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          ),
        ),
      ),
      child: Row(
        children: [
          IconButton(icon: const Icon(Icons.menu), onPressed: onMenuTap),
          SizedBox(width: isDesktop ? 12 : 4),
          SizedBox(
            width: isDesktop ? 160 : 120,
            height: 85,
            child: OverflowBox(
              minWidth: 0,
              minHeight: 0,
              maxHeight: isDesktop ? 160 : 95,
              maxWidth: isDesktop ? 200 : 130,
              alignment: Alignment.centerLeft,
              child: Image.asset(
                isDark ? 'assets/icon.png' : 'assets/iconn.png',
                height: isDesktop ? 160 : 95,
                fit: BoxFit.contain,
              ),
            ),
          ),
          const Spacer(),
          if (isDesktop) ...[
            const SizedBox(width: 8),
            _LabLiveClock(isDark: isDark),
          ],
          const SizedBox(width: 8),
          ModuleProfileMenu(
            moduleName: 'Lab Booking',
            shopName: shopName,
            isDark: isDark,
            isMobile: !isDesktop,
            subscriptionDaysLeft: subscriptionDaysLeft,
            onSubscriptionTap: onSubscriptionTap,
            onLogoutTap: onLogoutTap,
          ),
        ],
      ),
    );
  }
}

class _LabLiveClock extends StatefulWidget {
  final bool isDark;
  const _LabLiveClock({required this.isDark});

  @override
  State<_LabLiveClock> createState() => _LabLiveClockState();
}

class _LabLiveClockState extends State<_LabLiveClock> {
  late Timer _timer;
  late DateTime _now;

  @override
  void initState() {
    super.initState();
    _now = ServerTimeHelper.nowIst();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = ServerTimeHelper.nowIst());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: widget.isDark
            ? const Color(0xFF0F172A)
            : const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: widget.isDark
              ? const Color(0xFF334155)
              : const Color(0xFFFED7AA),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.calendar_today, size: 14, color: Color(0xFF0284C7)),
          const SizedBox(width: 8),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat('EEE, dd MMM yyyy').format(_now),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: widget.isDark ? Colors.white : const Color(0xFF1E293B),
                ),
              ),
              Text(
                DateFormat('hh:mm:ss a').format(_now),
                style: TextStyle(
                  fontSize: 11,
                  color: widget.isDark
                      ? Colors.grey[400]
                      : const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// --- Lab Dashboard Sidebar ---
class LabDashboardSidebar extends StatelessWidget {
  final int currentIndex;
  final bool isExpanded;
  final bool isDark;
  final ValueChanged<int> onSelect;
  final VoidCallback onToggleTheme;
  final Future<void> Function() onLogout;

  const LabDashboardSidebar({
    super.key,
    required this.currentIndex,
    required this.isExpanded,
    required this.isDark,
    required this.onSelect,
    required this.onToggleTheme,
    required this.onLogout,
  });

  static const _navItems = <(IconData, String)>[
    (Icons.calendar_today_outlined, 'New Booking'),
    (Icons.science_outlined, 'Lab Tests'),
    (Icons.description_outlined, 'Templates'),
    (Icons.inventory_2_outlined, 'Packages'),
    (Icons.track_changes_outlined, 'Sample Tracking'),
    (Icons.analytics_outlined, 'Reports'),
    (Icons.send_outlined, 'Send Reports'),
    (Icons.history_outlined, 'History'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: isExpanded ? 260 : 80,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        border: Border(
          right: BorderSide(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
          ),
        ),
      ),
      child: SafeArea(
        top: !isDesktop,
        bottom: !isDesktop,
        child: Column(
          children: [
            if (isExpanded)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const NeverScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Lab Booking Module',
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Manage Your Diagnostic Operations',
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark
                                ? const Color(0xFF94A3B8)
                                : isDark ? const Color(0xFFCBD5E1) : const Color(0xFF1E293B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 16),
                itemCount: _navItems.length,
                itemBuilder: (context, i) {
                  final (icon, title) = _navItems[i];
                  return _buildNavItem(i, icon, title);
                },
              ),
            ),
            const SizedBox(height: 16),
            Divider(
              color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
              thickness: 1,
              indent: 16,
              endIndent: 16,
            ),
            const SizedBox(height: 8),
            Tooltip(
              message: isExpanded ? '' : (isDark ? 'Light Mode' : 'Dark Mode'),
              child: InkWell(
                onTap: onToggleTheme,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  padding: EdgeInsets.symmetric(
                    horizontal: isExpanded ? 16 : 0,
                    vertical: 10,
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const NeverScrollableScrollPhysics(),
                    child: Row(
                      mainAxisAlignment: isExpanded
                          ? MainAxisAlignment.start
                          : MainAxisAlignment.center,
                      children: [
                        Icon(
                          isDark ? Icons.light_mode : Icons.dark_mode,
                          size: 20,
                          color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF1E293B),
                        ),
                        if (isExpanded) ...[
                          const SizedBox(width: 12),
                          Text(
                            isDark ? 'Light Mode' : 'Dark Mode',
                            style: const TextStyle(
                              color: Color(0xFF64748B),
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Tooltip(
              message: isExpanded ? '' : 'Logout',
              child: InkWell(
                onTap: onLogout,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: isExpanded ? 16 : 0,
                    vertical: 12,
                  ),
                  child: AnimatedCrossFade(
                    duration: const Duration(milliseconds: 200),
                    crossFadeState: isExpanded
                        ? CrossFadeState.showFirst
                        : CrossFadeState.showSecond,
                    alignment: Alignment.centerLeft,
                    firstChild: const SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: NeverScrollableScrollPhysics(),
                      child: Row(
                        children: [
                          Icon(Icons.logout, color: Colors.red, size: 20),
                          SizedBox(width: 12),
                          Text(
                            'Logout',
                            style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    secondChild: const Center(
                      child: Icon(Icons.logout, color: Colors.red, size: 20),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            FutureBuilder<PackageInfo>(
              future: PackageInfo.fromPlatform(),
              builder: (context, snapshot) {
                final version =
                    snapshot.hasData ? snapshot.data!.version : '3.0.7';
                final label = isExpanded ? 'SirfBill v$version' : 'v$version';
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark
                          ? isDark ? const Color(0xFFCBD5E1) : const Color(0xFF1E293B)
                          : const Color(0xFF94A3B8),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String title) {
    final isSelected = currentIndex == index;
    Widget content = Container(
      width: isExpanded ? 228 : 48,
      padding: EdgeInsets.symmetric(
        horizontal: isExpanded ? 16 : 0,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: isSelected
            ? const Color(0xFF0284C7).withValues(alpha: 0.12)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: isSelected
            ? Border.all(
                color: const Color(0xFF0284C7).withValues(alpha: 0.35),
              )
            : null,
      ),
      child: AnimatedCrossFade(
        duration: const Duration(milliseconds: 200),
        crossFadeState: isExpanded
            ? CrossFadeState.showFirst
            : CrossFadeState.showSecond,
        alignment: Alignment.centerLeft,
        firstChild: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: isSelected
                    ? const Color(0xFF0284C7)
                    : isDark ? const Color(0xFFCBD5E1) : const Color(0xFF1E293B),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 140,
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.w600,
                    color: isSelected
                        ? const Color(0xFF0284C7)
                        : isDark ? const Color(0xFFCBD5E1) : const Color(0xFF1E293B),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        secondChild: Center(
          child: Icon(
            icon,
            size: 20,
            color: isSelected
                ? const Color(0xFF0284C7)
                : isDark ? const Color(0xFFCBD5E1) : const Color(0xFF1E293B),
          ),
        ),
      ),
    );

    if (!isExpanded) {
      content = Tooltip(message: title, child: content);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        onTap: () => onSelect(index),
        borderRadius: BorderRadius.circular(12),
        child: content,
      ),
    );
  }
}
