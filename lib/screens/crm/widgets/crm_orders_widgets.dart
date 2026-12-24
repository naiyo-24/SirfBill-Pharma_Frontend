import 'package:flutter/material.dart';
import '../../../models/crm_models.dart';

// --- CRM Orders List ---
class CrmOrdersList extends StatelessWidget {
  final List<CrmOrder> orders;
  final CrmOrder? selectedOrder;
  final ValueChanged<CrmOrder> onSelectOrder;

  const CrmOrdersList({
    super.key,
    required this.orders,
    required this.selectedOrder,
    required this.onSelectOrder,
  });

  Color _statusColor(String status) {
    switch (status) {
      case 'Completed':
      case 'Delivered':
        return Colors.green;
      case 'Pending':
        return Colors.orange;
      case 'Processing':
        return Colors.blue;
      case 'Cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Center(
          child: Text('No orders found', style: TextStyle(color: Color(0xFF64748B))),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: orders.length,
        separatorBuilder: (_, _) => const Divider(height: 1, color: Color(0xFFE2E8F0)),
        itemBuilder: (context, index) {
          final o = orders[index];
          final isSelected = selectedOrder?.id == o.id;
          final color = _statusColor(o.status);
          return InkWell(
            onTap: () => onSelectOrder(o),
            child: Container(
              color: isSelected ? const Color(0xFFF3E8FF).withValues(alpha: 0.4) : null,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(o.patientName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        Text('${o.id} • ${o.itemsCount} • ${o.source}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text('₹${o.total.toStringAsFixed(0)}\n${o.date}', style: const TextStyle(fontSize: 12, color: Color(0xFF1E293B))),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(o.status, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// --- CRM Order Detail Card ---
class CrmOrderDetailCard extends StatelessWidget {
  final CrmOrder? order;

  const CrmOrderDetailCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    if (order == null) {
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Center(
          child: Text('Select an order to view details', style: TextStyle(color: Color(0xFF64748B))),
        ),
      );
    }

    final o = order!;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(o.patientName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
          const SizedBox(height: 4),
          Text('${o.id} • ${o.date} ${o.time} • ${o.status}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
          const Divider(height: 24),
          const Text('Order Items', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...o.items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${item.name} (x${item.qty})', style: const TextStyle(fontSize: 13)),
                  Text('₹${item.amount.toStringAsFixed(0)}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              Text('₹${o.total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF7C3AED))),
            ],
          ),
        ],
      ),
    );
  }
}
