import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../models/lab_models.dart';

// --- Lab Reports List ---
class LabReportsList extends StatelessWidget {
  final List<LabReport> reports;
  final LabReport? selectedReport;
  final ValueChanged<LabReport> onSelectReport;

  const LabReportsList({
    super.key,
    required this.reports,
    required this.selectedReport,
    required this.onSelectReport,
  });

  Color _statusColor(String status) {
    switch (status) {
      case 'Pending':
        return Colors.red;
      case 'In Processing':
        return Colors.orange;
      case 'Ready':
        return Colors.green;
      case 'Delivered':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (reports.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
        ),
        child: const Center(
          child: Text('No reports found', style: TextStyle(color: Color(0xFF64748B))),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: reports.length,
        separatorBuilder: (_, _) => const Divider(height: 1, color: Color(0xFFE2E8F0)),
        itemBuilder: (context, index) {
          final r = reports[index];
          final isSelected = selectedReport?.id == r.id;
          final color = _statusColor(r.status);
          return InkWell(
            onTap: () => onSelectReport(r),
            child: Container(
              color: isSelected ? const Color(0xFFFFF7ED) : null,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.patientName,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                        Text(
                          'ID: ${r.id.length > 8 ? r.id.substring(0, 8).toUpperCase() : r.id}',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      DateFormat('dd MMM yyyy').format(r.reportDate),
                      style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      r.status,
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
                    ),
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
