import 'package:flutter/material.dart';
import '../../../../models/lab_models.dart';

// --- Lab Create Template Live Preview ---
class LabCreateTemplatePreview extends StatelessWidget {
  final String templateName;
  final String category;
  final List<TemplateField> fields;
  final String remarks;

  const LabCreateTemplatePreview({
    super.key,
    required this.templateName,
    required this.category,
    required this.fields,
    required this.remarks,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Live Report Preview',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF1E293B)),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  templateName.isEmpty ? 'Untitled Report Template' : templateName,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Category: $category',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
                const Divider(height: 20),
                const Row(
                  children: [
                    Expanded(flex: 3, child: Text('PARAMETER', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                    Expanded(flex: 2, child: Text('UNIT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                    Expanded(flex: 2, child: Text('NORMAL RANGE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                  ],
                ),
                const SizedBox(height: 8),
                if (fields.isEmpty)
                  const Text('No parameters to preview', style: TextStyle(fontSize: 12, color: Colors.grey))
                else
                  ...fields.map(
                    (f) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(flex: 3, child: Text(f.name.isEmpty ? '-' : f.name, style: const TextStyle(fontSize: 12))),
                          Expanded(flex: 2, child: Text(f.unit.isEmpty ? '-' : f.unit, style: const TextStyle(fontSize: 12))),
                          Expanded(flex: 2, child: Text(f.normalRange.isEmpty ? '-' : f.normalRange, style: const TextStyle(fontSize: 12))),
                        ],
                      ),
                    ),
                  ),
                if (remarks.trim().isNotEmpty) ...[
                  const Divider(height: 20),
                  Text('Remarks: $remarks', style: const TextStyle(fontSize: 12, color: Color(0xFF475569))),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
