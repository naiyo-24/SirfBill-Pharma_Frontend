import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/lab_providers.dart';
import '../../../providers/theme_provider.dart';
import 'widget/lab_booking_cart.dart';
import 'widget/lab_booking_catalog.dart';
import 'widget/lab_booking_dialogs.dart';

class LabBookingScreen extends ConsumerStatefulWidget {
  const LabBookingScreen({super.key});

  @override
  ConsumerState<LabBookingScreen> createState() => _LabBookingScreenState();
}

class _LabBookingScreenState extends ConsumerState<LabBookingScreen> {
  final List<LabBookingCatalogItem> _cartItems = [];
  int _mobileTabIndex = 0;

  void _toggleItem(LabBookingCatalogItem item) {
    setState(() {
      final idx = _cartItems.indexWhere((e) => e.id == item.id);
      if (idx >= 0) {
        _cartItems.removeAt(idx);
      } else {
        _cartItems.add(item);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(themeProvider) == ThemeMode.dark;
    final testsAsync = ref.watch(labTestsProvider);
    final packagesAsync = ref.watch(labPackagesProvider);
    final selectedIds = _cartItems.map((e) => e.id).toSet();

    final tests = testsAsync.value ?? [];
    final packages = packagesAsync.value ?? [];

    final catalog = LabBookingCatalog(
      tests: tests,
      packages: packages,
      selectedIds: selectedIds,
      onToggleItem: _toggleItem,
      isDark: isDark,
    );

    final summaryPane = LabBookingCart(
      items: _cartItems,
      isDark: isDark,
      onRemoveItem: (id) => setState(() => _cartItems.removeWhere((e) => e.id == id)),
      onClearCart: () => setState(() => _cartItems.clear()),
      onConfirmBooking: ({
        required patientName,
        required phone,
        required age,
        required gender,
        required doctor,
        required netTotal,
        required advancePaid,
        required balanceDue,
        required paymentMode,
      }) async {
        final count = _cartItems.length;
        await showBookingSuccessDialog(
          context: context,
          isDark: isDark,
          patientName: patientName,
          itemCount: count,
          netTotal: netTotal,
          advancePaid: advancePaid,
          balanceDue: balanceDue,
          paymentMode: paymentMode,
        );
        if (mounted) {
          setState(() => _cartItems.clear());
        }
      },
    );

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0284C7),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.science_rounded, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'New Lab Booking',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                        ),
                      ),
                      Text(
                        'Create A New Lab Booking, Search Tests & Add To Cart',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Refresh Catalog',
                  onPressed: () {
                    ref.invalidate(labTestsProvider);
                    ref.invalidate(labPackagesProvider);
                  },
                  icon: Icon(
                    Icons.refresh_rounded,
                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isDesktop = constraints.maxWidth >= 900;
                if (isDesktop) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(flex: 6, child: catalog),
                        const SizedBox(width: 16),
                        Expanded(flex: 4, child: summaryPane),
                      ],
                    ),
                  );
                }

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                      child: SegmentedButton<int>(
                        segments: [
                          const ButtonSegment(value: 0, label: Text('Tests')),
                          ButtonSegment(value: 1, label: Text('Summary (${_cartItems.length})')),
                        ],
                        selected: {_mobileTabIndex},
                        onSelectionChanged: (s) => setState(() => _mobileTabIndex = s.first),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                        child: _mobileTabIndex == 0 ? catalog : summaryPane,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
