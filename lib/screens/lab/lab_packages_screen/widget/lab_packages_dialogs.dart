import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../models/lab_models.dart';
import '../../../../services/lab_data_service.dart';

// --- Lab Packages Dialogs ---
class LabPackagesDialogs {
  static void showAddOrEditPackageDialog(
    BuildContext context,
    WidgetRef ref, {
    LabPackage? existingPackage,
    required List<LabTest> allTests,
    required VoidCallback onSaved,
  }) {
    final nameCtrl = TextEditingController(text: existingPackage?.name);
    final categoryCtrl = TextEditingController(
      text: existingPackage?.category ?? 'Wellness',
    );
    final descCtrl = TextEditingController(text: existingPackage?.description);
    final priceCtrl = TextEditingController(
      text: existingPackage?.discountedPrice.toString() ?? '',
    );
    bool isActive = existingPackage?.isActive ?? true;
    final selectedTestIds = existingPackage?.testIds.toList() ?? <String>[];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            existingPackage == null ? 'Create Package' : 'Edit Package',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Theme.of(ctx).brightness == Brightness.dark
                  ? Colors.white
                  : const Color(0xFF1E293B),
            ),
          ),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: nameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Package Name',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: categoryCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Category',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Discounted Price (₹)',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Select Included Tests:',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 180),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: allTests.length,
                      itemBuilder: (_, i) {
                        final t = allTests[i];
                        final checked = selectedTestIds.contains(t.id);
                        return CheckboxListTile(
                          dense: true,
                          value: checked,
                          title: Text('${t.name} (₹${t.price.toStringAsFixed(0)})', style: const TextStyle(fontSize: 13)),
                          onChanged: (v) {
                            setDialogState(() {
                              if (v == true) {
                                selectedTestIds.add(t.id);
                              } else {
                                selectedTestIds.remove(t.id);
                              }
                            });
                          },
                        );
                      },
                    ),
                  ),
                  SwitchListTile(
                    title: const Text('Active'),
                    value: isActive,
                    onChanged: (v) => setDialogState(() => isActive = v),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final originalTotal = allTests
                    .where((t) => selectedTestIds.contains(t.id))
                    .fold<double>(0, (sum, t) => sum + t.price);
                final discounted = double.tryParse(priceCtrl.text.trim()) ?? originalTotal;
                final pkg = LabPackage(
                  id: existingPackage?.id ?? const Uuid().v4(),
                  name: nameCtrl.text.trim(),
                  category: categoryCtrl.text.trim(),
                  description: descCtrl.text.trim(),
                  testIds: selectedTestIds,
                  discountedPrice: discounted,
                  isActive: isActive,
                );
                await LabDataService.savePackage(pkg);
                if (ctx.mounted) Navigator.pop(ctx);
                onSaved();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEA580C),
                foregroundColor: Colors.white,
              ),
              child: Text(existingPackage == null ? 'Create' : 'Save Changes'),
            ),
          ],
        ),
      ),
    );
  }
}
