import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../providers/counter_providers.dart';
import '../../../services/auth_service.dart';
import '../../../services/subscription_service.dart';
import '../../../utils/responsive.dart';
import '../../../utils/server_time_helper.dart';
import '../counter/widgets/auth/logout_confirmation_dialog.dart';
import 'widgets/crm_dashboard_shell.dart';

class CrmDashboard extends ConsumerStatefulWidget {
  final StatefulNavigationShell navigationShell;

  const CrmDashboard({super.key, required this.navigationShell});

  @override
  ConsumerState<CrmDashboard> createState() => _CrmDashboardState();
}

class _CrmDashboardState extends ConsumerState<CrmDashboard> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isSidebarExpanded = true;
  int? _subscriptionDaysLeft;

  @override
  void initState() {
    super.initState();
    _loadSubscriptionDays();
  }

  Future<void> _loadSubscriptionDays() async {
    try {
      final status = await SubscriptionService.getStatus();
      if (!mounted) return;
      final sub = status.subscription;
      final days = sub != null
          ? sub.endsAtIst
              .difference(ServerTimeHelper.nowIst())
              .inDays
              .clamp(0, 9999)
          : 0;
      setState(() => _subscriptionDaysLeft = sub != null ? days : null);
    } catch (_) {
      // Ignore if offline
    }
  }

  Future<void> _handleLogout() async {
    final shouldLogout = await LogoutConfirmationDialog.show(context);
    if (!shouldLogout || !mounted) return;
    await AuthService.logout();
    if (!mounted) return;
    context.go('/dashboard');
    resetAllSessionProviders(ref);
  }

  void _onNavigationItemSelected(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
    if (Responsive.isDesktop(context)) {
      setState(() => _isSidebarExpanded = false);
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final shopSettings = ref.watch(settingsProvider).asData?.value;
    final shopName =
        (shopSettings?['shop_name'] ?? shopSettings?['shopName'])?.toString();

    final sidebar = CrmDashboardSidebar(
      currentIndex: widget.navigationShell.currentIndex,
      isExpanded: _isSidebarExpanded,
      onSelect: _onNavigationItemSelected,
      onLogout: _handleLogout,
    );

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF8FAFC),
      drawer: isDesktop ? null : Drawer(child: sidebar),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            CrmDashboardHeader(
              isDesktop: isDesktop,
              isDark: isDark,
              shopName: shopName,
              subscriptionDaysLeft: _subscriptionDaysLeft,
              onMenuTap: () {
                if (isDesktop) {
                  setState(() => _isSidebarExpanded = !_isSidebarExpanded);
                } else {
                  _scaffoldKey.currentState?.openDrawer();
                }
              },
              onSubscriptionTap: () => context.go('/subscription'),
              onLogoutTap: _handleLogout,
            ),
            Expanded(
              child: Row(
                children: [
                  if (isDesktop) sidebar,
                  Expanded(child: ClipRRect(child: widget.navigationShell)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
