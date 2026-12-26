import 'package:flutter/material.dart';
import '../../../../models/lab_models.dart';

// --- Lab Create Template Form ---
class LabCreateTemplateForm extends StatelessWidget {
  final TextEditingController nameCtrl;
  final TextEditingController testNameCtrl;
  final TextEditingController categoryCtrl;
  final TextEditingController descCtrl;
  final TextEditingController remarksCtrl;
  final bool isActive;
  final ValueChanged<bool> onActiveChanged;
  final List<TemplateField> fields;
  final VoidCallback onAddField;
  final ValueChanged<int> onRemoveField;
  final void Function(int index, TemplateField updated) onUpdateField;

  const LabCreateTemplateForm({
    super.key,
    required this.nameCtrl,
    required this.testNameCtrl,
    required this.categoryCtrl,
    required this.descCtrl,
    required this.remarksCtrl,
    required this.isActive,
    required this.onActiveChanged,
    required this.fields,
    required this.onAddField,
    required this.onRemoveField,
    required this.onUpdateField,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
          Text(
            'Template Details',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF1E293B)),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: nameCtrl,
            decoration: const InputDecoration(
              labelText: 'Template Name',
              isDense: true,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: testNameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Test Name',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: categoryCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: descCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Description',
              isDense: true,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: remarksCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Default Remarks',
              isDense: true,
              border: OutlineInputBorder(),
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Active Template', style: TextStyle(fontSize: 14)),
            value: isActive,
            onChanged: onActiveChanged,
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Parameters / Fields',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF1E293B)),
              ),
              ElevatedButton.icon(
                onPressed: onAddField,
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Add Field'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEA580C),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (fields.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text('No parameters added yet', style: TextStyle(color: Color(0xFF64748B))),
              ),
            )
          else
            ...List.generate(fields.length, (i) {
              final f = fields[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextFormField(
                        initialValue: f.name,
                        decoration: const InputDecoration(labelText: 'Parameter', isDense: true, border: OutlineInputBorder()),
                        onChanged: (v) => onUpdateField(i, TemplateField(name: v, unit: f.unit, normalRange: f.normalRange)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        initialValue: f.unit,
                        decoration: const InputDecoration(labelText: 'Unit', isDense: true, border: OutlineInputBorder()),
                        onChanged: (v) => onUpdateField(i, TemplateField(name: f.name, unit: v, normalRange: f.normalRange)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        initialValue: f.normalRange,
                        decoration: const InputDecoration(labelText: 'Normal Range', isDense: true, border: OutlineInputBorder()),
                        onChanged: (v) => onUpdateField(i, TemplateField(name: f.name, unit: f.unit, normalRange: v)),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                      onPressed: () => onRemoveField(i),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
