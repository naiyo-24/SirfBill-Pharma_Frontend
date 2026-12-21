import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/theme_provider.dart';
import '../../services/subscription_service.dart';
import '../../utils/server_time_helper.dart';
import '../../utils/subscription_invoice_pdf.dart';
import 'widgets/subscription_pricing_widgets.dart';
import 'widgets/subscription_status_widgets.dart';

class SubscriptionScreen extends ConsumerStatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  ConsumerState<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends ConsumerState<SubscriptionScreen> {
  String? _selectedPlanId;
  bool _isRefreshing = false;
  ShopSubscriptionModel? _subscription;
  List<SubscriptionInvoiceModel> _liveInvoices = [];

  @override
  void initState() {
    super.initState();
    _handleRefresh();
  }

  String _planCodeFromId(String id) {
    switch (id) {
      case 'plan_3m':
        return '3M';
      case 'plan_6m':
        return '6M';
      case 'plan_12m':
        return '12M';
      default:
        return '1M';
    }
  }

  Future<void> _handleSubscribe(SubscriptionPlan plan) async {
    setState(() => _selectedPlanId = plan.id);
    try {
      final invoice = await SubscriptionService.checkout(
        planCode: _planCodeFromId(plan.id),
        paymentRef: 'pay_${ServerTimeHelper.nowIst().millisecondsSinceEpoch}',
      );
      await _handleRefresh();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Activated ${plan.durationLabel} • Invoice ${invoice.invoiceNo} generated!',
          ),
          backgroundColor: const Color(0xFF166534),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Checkout failed: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _handleRefresh() async {
    setState(() => _isRefreshing = true);
    try {
      final status = await SubscriptionService.getStatus();
      if (!mounted) return;
      setState(() {
        _subscription = status.subscription;
        _liveInvoices = status.invoices;
      });
    } catch (_) {
      // Keep existing UI state if offline
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  Future<void> _downloadInvoice(SubscriptionInvoiceModel invoice) async {
    await SubscriptionInvoicePdf.downloadOrPrint(invoice);
  }

  Future<void> _openWhatsApp() async {
    final uri = Uri.parse(
      'https://wa.me/918100463128?text=${Uri.encodeComponent('Hi SirfBill Pharma Support Team, I Need Assistance With SirfBill Pharma. Please help.')}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _openDialer() async {
    await launchUrl(Uri.parse('tel:+918100463128'));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF4FBF7);
    final isMobileAppBar = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        toolbarHeight: isMobileAppBar ? 64 : 88,
        automaticallyImplyLeading: false,
        leadingWidth: isMobileAppBar ? 76 : 150,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12, top: 8, bottom: 8),
          child: OverflowBox(
            maxHeight: isMobileAppBar ? 72 : 160,
            maxWidth: isMobileAppBar ? 80 : 200,
            alignment: Alignment.centerLeft,
            child: Image.asset(
              isDark ? 'assets/icon.png' : 'assets/iconn.png',
              height: isMobileAppBar ? 72 : 160,
              fit: BoxFit.contain,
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
              fontSize: isMobileAppBar ? 17 : 22,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : const Color(0xFF1E293B),
            ),
          ),
        ),
        actions: [
          if (!isMobileAppBar) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: SubscriptionLiveClock(isDark: isDark),
            ),
            const SizedBox(width: 8),
          ],
          IconButton(
            tooltip: 'Refresh',
            onPressed: _isRefreshing ? null : _handleRefresh,
            icon: _isRefreshing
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
            onPressed: () => ref.read(themeProvider.notifier).toggleTheme(),
            icon: Icon(
              isDark ? Icons.light_mode : Icons.dark_mode,
              color: isDark ? Colors.white : const Color(0xFF1E293B),
            ),
          ),
          if (isMobileAppBar)
            IconButton(
              tooltip: 'Logout',
              onPressed: () => context.go('/dashboard'),
              icon: const Icon(Icons.logout_rounded, color: Colors.red),
            )
          else ...[
            const SizedBox(width: 6),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 22),
              child: OutlinedButton.icon(
                onPressed: () => context.go('/dashboard'),
                icon: const Icon(Icons.logout_rounded, size: 16, color: Colors.red),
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
      body: RepaintBoundary(
        child: CustomPaint(
          painter: _SubscriptionDotGridPainter(
            color: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : const Color(0xFFB5DCD1),
          ),
          child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 700;
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isCompact ? 16 : 32,
              vertical: isCompact ? 20 : 28,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: Column(
                  children: [
                    Builder(
                      builder: (context) {
                        final sub = _subscription;
                        final nowIst = ServerTimeHelper.nowIst();
                        final daysRemaining = sub != null
                            ? sub.endsAtIst
                                .difference(nowIst)
                                .inDays
                                .clamp(0, 9999)
                            : 0;
                        final validUntilStr = sub != null
                            ? '${DateFormat('dd MMM yyyy, hh:mm a').format(sub.endsAtIst)} IST'
                            : 'No Active Plan';
                        final latestInv = _liveInvoices.isNotEmpty
                            ? _liveInvoices.first
                            : null;

                        return SubscriptionLicenseBanner(
                          isDark: isDark,
                          planName: sub?.planName ?? 'SirfBill Pharma Suite',
                          validUntil: validUntilStr,
                          daysRemaining: daysRemaining,
                          latestInvoiceNo: latestInv?.invoiceNo ?? 'N/A',
                          onViewInvoice: latestInv != null
                              ? () => _downloadInvoice(latestInv)
                              : () {},
                        );
                      },
                    ),
                    const SizedBox(height: 28),
                    SubscriptionHeaderSection(
                      isDark: isDark,
                      isCompact: isCompact,
                    ),
                    const SizedBox(height: 24),
                    SubscriptionPricingGrid(
                      isDark: isDark,
                      selectedPlanId: _selectedPlanId,
                      onSubscribe: _handleSubscribe,
                    ),
                    const SizedBox(height: 20),
                    SubscriptionInvoicesTable(
                      isDark: isDark,
                      invoices: _liveInvoices
                          .map((inv) => SubscriptionInvoiceRecord(
                                invoiceNo: inv.invoiceNo,
                                date: DateFormat('dd MMM yyyy')
                                    .format(inv.purchasedAtIst),
                                planCycle: inv.planName,
                                amount:
                                    '₹${inv.totalAmount.toStringAsFixed(0)}',
                                paymentRef: inv.paymentRef,
                                status: inv.settlementStatus,
                              ))
                          .toList(),
                      onViewInvoice: (rec) {
                        final match = _liveInvoices.where(
                          (i) => i.invoiceNo == rec.invoiceNo,
                        );
                        if (match.isNotEmpty) {
                          _downloadInvoice(match.first);
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                    SubscriptionEnquiryDesk(
                      isDark: isDark,
                      onWhatsAppTap: _openWhatsApp,
                      onCallTap: _openDialer,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
          ),
        ),
      ),
    );
  }
}

class _SubscriptionDotGridPainter extends CustomPainter {
  final Color color;

  _SubscriptionDotGridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    const double spacing = 20.0;
    const double radius = 1.0;

    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SubscriptionDotGridPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
