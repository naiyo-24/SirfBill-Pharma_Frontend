import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/crm_models.dart';
import '../../../providers/crm_providers.dart';
import '../../../utils/responsive.dart';
import 'widgets/crm_orders_widgets.dart';

class CrmOrdersScreen extends ConsumerStatefulWidget {
  const CrmOrdersScreen({super.key});

  @override
  ConsumerState<CrmOrdersScreen> createState() => _CrmOrdersScreenState();
}

class _CrmOrdersScreenState extends ConsumerState<CrmOrdersScreen> {
  CrmOrder? _selectedOrder;
  String _activeTab = 'All Orders';
  String _searchQuery = '';

  static const _tabs = ['All Orders', 'Pending', 'Processing', 'Completed', 'Delivered'];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await ref.read(crmOrdersProvider.notifier).loadOrders();
  }

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(crmOrdersProvider);
    if (ordersAsync.isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF8FAFC),
        body: Center(child: CircularProgressIndicator(color: Color(0xFF7C3AED))),
      );
    }

    final orders = ordersAsync.value ?? [];
    if (orders.isNotEmpty && _selectedOrder == null) {
      _selectedOrder = orders.first;
    }

    final filtered = orders.where((o) {
      final matchesTab = _activeTab == 'All Orders' || o.status == _activeTab;
      final q = _searchQuery.toLowerCase();
      final matchesSearch = q.isEmpty ||
          o.patientName.toLowerCase().contains(q) ||
          o.id.toLowerCase().contains(q);
      return matchesTab && matchesSearch;
    }).toList();

    final isDesktop = Responsive.isDesktop(context);
    final listWidget = CrmOrdersList(
      orders: filtered,
      selectedOrder: _selectedOrder,
      onSelectOrder: (o) => setState(() => _selectedOrder = o),
    );
    final detailWidget = CrmOrderDetailCard(order: _selectedOrder);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Order Management', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
            const SizedBox(height: 4),
            const Text('Track clinic & pharmacy orders from prescription to delivery', style: TextStyle(fontSize: 14, color: Color(0xFF64748B))),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _tabs.map((tab) {
                final selected = _activeTab == tab;
                return ChoiceChip(
                  label: Text(tab),
                  selected: selected,
                  selectedColor: const Color(0xFF7C3AED),
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : const Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                  onSelected: (_) => setState(() => _activeTab = tab),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 300,
              height: 40,
              child: TextField(
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(
                  hintText: 'Search by patient or order ID...',
                  prefixIcon: const Icon(Icons.search, size: 18),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: listWidget),
                  const SizedBox(width: 24),
                  Expanded(flex: 2, child: detailWidget),
                ],
              )
            else
              Column(children: [listWidget, const SizedBox(height: 20), detailWidget]),
          ],
        ),
      ),
    );
  }
}
