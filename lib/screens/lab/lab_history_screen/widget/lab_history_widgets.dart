import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../models/lab_models.dart';

// --- Lab History List ---
class LabHistoryList extends StatelessWidget {
  final List<LabActivity> activities;
  final LabActivity? selectedActivity;
  final ValueChanged<LabActivity> onSelectActivity;

  const LabHistoryList({
    super.key,
    required this.activities,
    required this.selectedActivity,
    required this.onSelectActivity,
  });

  Color _typeColor(String type) {
    switch (type) {
      case 'Booking':
        return Colors.blue;
      case 'Sample':
        return Colors.orange;
      case 'Report':
        return Colors.green;
      case 'Communication':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (activities.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
        ),
        child: const Center(
          child: Text('No activity history found', style: TextStyle(color: Color(0xFF64748B))),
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
        itemCount: activities.length,
        separatorBuilder: (_, _) => const Divider(height: 1, color: Color(0xFFE2E8F0)),
        itemBuilder: (context, index) {
          final a = activities[index];
          final isSelected = selectedActivity?.id == a.id;
          final color = _typeColor(a.type);
          return InkWell(
            onTap: () => onSelectActivity(a),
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
                        Text(a.description, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        Text(a.patientName ?? a.referenceId, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      DateFormat('dd MMM yyyy, hh:mm a').format(a.dateTime),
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
                      a.type,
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

// --- Lab History Detail Card ---
class LabHistoryDetailCard extends StatelessWidget {
  final LabActivity? activity;

  const LabHistoryDetailCard({super.key, required this.activity});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (activity == null) {
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
        ),
        child: const Center(
          child: Text('Select an activity to view details', style: TextStyle(color: Color(0xFF64748B))),
        ),
      );
    }

    final a = activity!;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(a.description, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF1E293B))),
          const SizedBox(height: 6),
          Text('Ref: ${a.referenceId}', style: const TextStyle(fontSize: 13, color: Color(0xFF475569))),
          const Divider(height: 24),
          Text('Type: ${a.type}', style: const TextStyle(fontSize: 13)),
          const SizedBox(height: 4),
          Text('Performed By: ${a.performedBy}', style: const TextStyle(fontSize: 13)),
          const SizedBox(height: 4),
          Text('Time: ${DateFormat('dd MMM yyyy, hh:mm a').format(a.dateTime)}', style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}
