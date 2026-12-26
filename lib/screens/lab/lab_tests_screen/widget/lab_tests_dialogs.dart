import 'dart:typed_data';
import 'package:excel/excel.dart' hide Border;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:uuid/uuid.dart';
import '../../../../models/lab_models.dart';
import '../../../../providers/lab_providers.dart';
import '../../../../services/lab_data_service.dart';
import '../../../../utils/file_download_helper.dart';

// --- Lab Tests Dialogs ---
class LabTestsDialogs {
  static void showAddOrEditTestDialog(
    BuildContext context,
    WidgetRef ref, {
    LabTest? existingTest,
    required List<String> categories,
    required List<LabTemplate> templates,
    required VoidCallback onSaved,
  }) {
    final nameCtrl = TextEditingController(text: existingTest?.name);
    final codeCtrl = TextEditingController(text: existingTest?.testCode);
    final descCtrl = TextEditingController(text: existingTest?.description);
    final priceCtrl = TextEditingController(
      text: existingTest?.price.toString() ?? '',
    );
    final sampleCtrl = TextEditingController(
      text: existingTest?.sampleType ?? 'Blood',
    );
    final timeCtrl = TextEditingController(
      text: existingTest?.reportingTime ?? '24 hours',
    );
    String selectedCategory =
        existingTest?.category ??
        (categories.isNotEmpty ? categories.first : 'Uncategorized');
    String selectedTemplate =
        existingTest?.templateId ??
        (templates.isNotEmpty ? templates.first.id : '');
    bool isActive = existingTest?.isActive ?? true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existingTest == null ? 'Add New Test' : 'Edit Test'),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: nameCtrl,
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
                          controller: codeCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Test Code',
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: categories.contains(selectedCategory)
                              ? selectedCategory
                              : null,
                          decoration: const InputDecoration(
                            labelText: 'Category',
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                          items: categories
                              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setDialogState(() => selectedCategory = v);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: priceCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Price (₹)',
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: sampleCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Sample Type',
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: timeCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Reporting Time',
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
                  const SizedBox(height: 8),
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
                final test = LabTest(
                  id: existingTest?.id ?? const Uuid().v4(),
                  name: nameCtrl.text.trim(),
                  testCode: codeCtrl.text.trim(),
                  category: selectedCategory,
                  price: double.tryParse(priceCtrl.text.trim()) ?? 0,
                  sampleType: sampleCtrl.text.trim(),
                  reportingTime: timeCtrl.text.trim(),
                  templateId: selectedTemplate,
                  description: descCtrl.text.trim(),
                  isActive: isActive,
                );
                await LabDataService.saveTest(test);
                if (ctx.mounted) Navigator.pop(ctx);
                onSaved();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0284C7),
                foregroundColor: Colors.white,
              ),
              child: Text(existingTest == null ? 'Add Test' : 'Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  static void showCategoriesDialog(
    BuildContext context,
    WidgetRef ref, {
    required List<String> categories,
    required VoidCallback onUpdated,
  }) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Manage Categories'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: ctrl,
                      decoration: const InputDecoration(
                        labelText: 'New Category',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () async {
                      final name = ctrl.text.trim();
                      if (name.isEmpty) return;
                      await ref
                          .read(labCustomCategoriesProvider.notifier)
                          .addCategory(name);
                      ctrl.clear();
                      onUpdated();
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0284C7),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Add'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 220),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: categories.length,
                  itemBuilder: (_, i) => ListTile(
                    dense: true,
                    title: Text(categories[i]),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                      onPressed: () async {
                        await ref
                            .read(labCustomCategoriesProvider.notifier)
                            .deleteCategory(categories[i]);
                        onUpdated();
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                    ),
                  ),
                ),
              ),
            ],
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

  static void showExportDialog(
    BuildContext context, {
    required List<LabTest> tests,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Export Lab Tests'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.table_chart, color: Colors.green),
              title: const Text('Export as Excel (.xlsx)'),
              onTap: () async {
                Navigator.pop(ctx);
                final excel = Excel.createExcel();
                final sheet = excel['Lab Tests'];
                sheet.appendRow([
                  TextCellValue('Name'),
                  TextCellValue('Code'),
                  TextCellValue('Category'),
                  TextCellValue('Sample'),
                  TextCellValue('Price'),
                ]);
                for (final t in tests) {
                  sheet.appendRow([
                    TextCellValue(t.name),
                    TextCellValue(t.testCode),
                    TextCellValue(t.category),
                    TextCellValue(t.sampleType),
                    DoubleCellValue(t.price),
                  ]);
                }
                final bytes = excel.encode();
                if (bytes != null) {
                  await FileDownloadHelper.saveFile(
                    bytes: Uint8List.fromList(bytes),
                    name: 'lab_tests',
                    fileExtension: 'xlsx',
                  );
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
              title: const Text('Export as PDF'),
              onTap: () async {
                Navigator.pop(ctx);
                final doc = pw.Document();
                doc.addPage(
                  pw.Page(
                    pageFormat: PdfPageFormat.a4,
                    build: (_) => pw.TableHelper.fromTextArray(
                      headers: const ['Name', 'Code', 'Category', 'Price'],
                      data: tests
                          .map((t) => [t.name, t.testCode, t.category, 'Rs.${t.price.toStringAsFixed(0)}'])
                          .toList(),
                    ),
                  ),
                );
                await FileDownloadHelper.saveFile(
                  bytes: await doc.save(),
                  name: 'lab_tests',
                  fileExtension: 'pdf',
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}
