import 'package:flutter/material.dart';
import '../../../utils/responsive.dart';
import '../../../widgets/module_profile_menu.dart';

// --- CRM Dashboard Header ---
class CrmDashboardHeader extends StatelessWidget {
  final bool isDesktop;
  final bool isDark;
  final String? shopName;
  final int? subscriptionDaysLeft;
  final VoidCallback onMenuTap;
  final VoidCallback onSubscriptionTap;
  final Future<void> Function() onLogoutTap;

  const CrmDashboardHeader({
    super.key,
    required this.isDesktop,
    required this.isDark,
    required this.shopName,
    required this.subscriptionDaysLeft,
    required this.onMenuTap,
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
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(icon: const Icon(Icons.menu), onPressed: onMenuTap),
              SizedBox(width: isDesktop ? 16 : 8),
              Image.asset(
                isDark ? 'assets/icon.png' : 'assets/iconn.png',
                height: isDesktop ? 75 : 45,
                fit: BoxFit.contain,
                cacheHeight: 225,
              ),
            ],
          ),
          Expanded(
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 600),
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF0F172A)
                      : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.search, color: Color(0xFF64748B), size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: 'Search patients, doctors, appointments...',
                          hintStyle: TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 13,
                          ),
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          ModuleProfileMenu(
            moduleName: 'CRM',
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

// --- CRM Dashboard Sidebar ---
class CrmDashboardSidebar extends StatelessWidget {
  final int currentIndex;
  final bool isExpanded;
  final ValueChanged<int> onSelect;
  final Future<void> Function() onLogout;

  const CrmDashboardSidebar({
    super.key,
    required this.currentIndex,
    required this.isExpanded,
    required this.onSelect,
    required this.onLogout,
  });

  static const _navItems = <(IconData, String)>[
    (Icons.dashboard_rounded, 'Dashboard'),
    (Icons.people_outline, 'Patient Management'),
    (Icons.calendar_month_outlined, 'Appointment Management'),
    (Icons.edit_document, 'Prescription Generation'),
    (Icons.medical_services_outlined, 'Doctor Inventory'),
    (Icons.receipt_long, 'Payment Receipt'),
    (Icons.history, 'Payment History'),
    (Icons.science_outlined, 'Lab Test Billing'),
    (Icons.send, 'Send to Lab'),
    (Icons.shopping_cart_outlined, 'Order Management'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: isExpanded ? 260 : 80,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: SafeArea(
        top: !isDesktop,
        bottom: !isDesktop,
        child: Column(
          children: [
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
            const Divider(
              color: Color(0xFFE2E8F0),
              thickness: 1,
              indent: 16,
              endIndent: 16,
            ),
            const SizedBox(height: 8),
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
            const SizedBox(height: 24),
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
        color: isSelected ? const Color(0xFF7C3AED) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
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
                color: isSelected ? Colors.white : const Color(0xFF64748B),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 140,
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? Colors.white : const Color(0xFF64748B),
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
            color: isSelected ? Colors.white : const Color(0xFF64748B),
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
