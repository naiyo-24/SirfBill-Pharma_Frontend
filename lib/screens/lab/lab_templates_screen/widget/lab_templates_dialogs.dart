import 'package:flutter/material.dart';
import '../../../../models/lab_models.dart';

// --- Lab Templates Dialogs ---
class LabTemplatesDialogs {
  static void showTemplatePreview(BuildContext context, LabTemplate template) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(template.name),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Category: ${template.category}',
                  style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Parameters / Fields:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 8),
                if (template.fields.isEmpty)
                  const Text('No fields configured', style: TextStyle(color: Colors.grey))
                else
                  ...template.fields.map(
                    (f) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(f.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                          Text(
                            '${f.unit} (${f.normalRange})',
                            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
