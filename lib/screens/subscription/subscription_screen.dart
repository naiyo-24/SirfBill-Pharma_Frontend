import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../config/api_client.dart';
import '../../providers/theme_provider.dart';
import '../../services/inventory_service.dart';
import '../../services/subscription_service.dart';
import '../../utils/server_time_helper.dart';
import '../../utils/subscription_invoice_pdf.dart';
import 'widgets/subscription_app_bar.dart';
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
  List<SubscriptionPlan> _livePlans = [];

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

  void _showTopSnackBar(String message, {bool isError = false}) {
    final topMargin = MediaQuery.of(context).size.height - 150;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? const Color(0xFFDC2626) : const Color(0xFF166534),
        behavior: SnackBarBehavior.floating,
        showCloseIcon: true,
        closeIconColor: Colors.white,
        margin: EdgeInsets.only(
          bottom: topMargin > 80 ? topMargin : 80,
          left: 20,
          right: 20,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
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
      _showTopSnackBar(
        'Activated ${plan.durationLabel} • Invoice ${invoice.invoiceNo} generated!',
      );
    } catch (e) {
      if (!mounted) return;
      _showTopSnackBar('Checkout failed: $e', isError: true);
    }
  }

  Future<void> _handleRefresh() async {
    setState(() => _isRefreshing = true);
    try {
      final results = await Future.wait([
        SubscriptionService.getStatus(),
        SubscriptionService.getPlans(),
      ]);
      if (!mounted) return;
      final status = results[0] as SubscriptionStatusResult;
      final plans = results[1] as List<SubscriptionPlanModel>;
      setState(() {
        _subscription = status.subscription;
        _liveInvoices = status.invoices;
        _livePlans = plans.map(_mapPlanModel).toList();
      });
    } catch (_) {
      // Keep existing UI state if offline
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  SubscriptionPlan _mapPlanModel(SubscriptionPlanModel m) {
    final id = 'plan_${m.code.toLowerCase()}';
    final badge = m.discountPercent > 0
        ? (m.code == '12M'
            ? '${m.discountPercent.toInt()}% OFF • BEST VALUE'
            : '${m.discountPercent.toInt()}% OFF')
        : null;
    return SubscriptionPlan(
      id: id,
      durationLabel: m.name,
      priceLabel: '₹${m.finalAmount.toStringAsFixed(0)}',
      gstNote: 'Incl. ${m.gstRate.toInt()}% GST',
      badgeText: badge,
      isHighlighted: m.code == '12M',
      features: const [
        'Full Billing Counter Access',
        'Lab Test & CRM Modules',
        'GST-Ready Invoices & Reports',
      ],
    );
  }

  Future<void> _downloadInvoice(SubscriptionInvoiceModel invoice) async {
    Map<String, dynamic>? shopDetails;
    try {
      final shopId = await InventoryService.getShopId();
      final res = await ApiClient().dio.get(
        '/api/admin/shop-settings/',
        queryParameters: {'tenant_id': shopId, 'shop_id': shopId},
      );
      if (res.data is Map) {
        shopDetails = Map<String, dynamic>.from(res.data as Map);
      }
    } catch (_) {
      // Fallback to default subscriber label if shop settings unavailable
    }
    await SubscriptionInvoicePdf.downloadOrPrint(
      invoice,
      shopDetails: shopDetails,
    );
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
      appBar: SubscriptionAppBar(
        isDark: isDark,
        isMobile: isMobileAppBar,
        isRefreshing: _isRefreshing,
        onRefresh: _handleRefresh,
        onToggleTheme: () => ref.read(themeProvider.notifier).toggleTheme(),
      ),
      body: RepaintBoundary(
        child: CustomPaint(
          painter: SubscriptionDotGridPainter(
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
                      plans: _livePlans,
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
