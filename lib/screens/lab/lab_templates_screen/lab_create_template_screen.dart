import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../../models/lab_models.dart';
import '../../../../services/lab_data_service.dart';
import '../../../../utils/responsive.dart';
import 'widget/lab_create_template_form.dart';
import 'widget/lab_create_template_preview.dart';

class LabCreateTemplateScreen extends StatefulWidget {
  final LabTemplate? existingTemplate;
  const LabCreateTemplateScreen({super.key, this.existingTemplate});

  @override
  State<LabCreateTemplateScreen> createState() =>
      _LabCreateTemplateScreenState();
}

class _LabCreateTemplateScreenState extends State<LabCreateTemplateScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _testNameCtrl;
  late final TextEditingController _categoryCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _remarksCtrl;
  bool _isActive = true;
  late List<TemplateField> _fields;

  @override
  void initState() {
    super.initState();
    final t = widget.existingTemplate;
    _nameCtrl = TextEditingController(text: t?.name);
    _testNameCtrl = TextEditingController(text: t?.testName);
    _categoryCtrl = TextEditingController(text: t?.category ?? 'Hematology');
    _descCtrl = TextEditingController(text: t?.description);
    _remarksCtrl = TextEditingController(text: t?.defaultRemarks);
    _isActive = t?.isActive ?? true;
    _fields = List<TemplateField>.from(t?.fields ?? []);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _testNameCtrl.dispose();
    _categoryCtrl.dispose();
    _descCtrl.dispose();
    _remarksCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveTemplate() async {
    final t = LabTemplate(
      id: widget.existingTemplate?.id ?? const Uuid().v4(),
      name: _nameCtrl.text.trim(),
      testName: _testNameCtrl.text.trim(),
      category: _categoryCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      defaultRemarks: _remarksCtrl.text.trim(),
      isActive: _isActive,
      fields: _fields,
      layoutConfig: widget.existingTemplate?.layoutConfig ?? ReportLayoutConfig(),
    );
    await LabDataService.saveTemplate(t);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final form = LabCreateTemplateForm(
      nameCtrl: _nameCtrl,
      testNameCtrl: _testNameCtrl,
      categoryCtrl: _categoryCtrl,
      descCtrl: _descCtrl,
      remarksCtrl: _remarksCtrl,
      isActive: _isActive,
      onActiveChanged: (v) => setState(() => _isActive = v),
      fields: _fields,
      onAddField: () => setState(
        () => _fields.add(TemplateField(name: '', unit: '', normalRange: '')),
      ),
      onRemoveField: (i) => setState(() => _fields.removeAt(i)),
      onUpdateField: (i, updated) => setState(() => _fields[i] = updated),
    );
    final preview = LabCreateTemplatePreview(
      templateName: _nameCtrl.text,
      category: _categoryCtrl.text,
      fields: _fields,
      remarks: _remarksCtrl.text,
    );

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          widget.existingTemplate == null ? 'Create Template' : 'Edit Template',
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: ElevatedButton.icon(
              onPressed: _saveTemplate,
              icon: const Icon(Icons.save, size: 18),
              label: const Text('Save Template'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEA580C),
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: isDesktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: form),
                  const SizedBox(width: 24),
                  Expanded(flex: 2, child: preview),
                ],
              )
            : Column(children: [form, const SizedBox(height: 24), preview]),
      ),
    );
  }
}
