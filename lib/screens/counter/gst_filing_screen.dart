import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'widgets/gst_filing/gst_filing_header_banner.dart';
import 'widgets/gst_filing/gst_filing_history_list.dart';
import 'widgets/gst_filing/gst_filing_support_desk.dart';
import 'widgets/gst_filing/gst_filing_upload_form.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/gst_filing.dart';
import '../../providers/gst_filing_provider.dart';
import '../../services/gst_filing_service.dart';
import '../../services/shop_settings_service.dart';
import '../../utils/file_download_helper.dart';

class GstFilingScreen extends ConsumerStatefulWidget {
  const GstFilingScreen({super.key});

  @override
  ConsumerState<GstFilingScreen> createState() => _GstFilingScreenState();
}

class _GstFilingScreenState extends ConsumerState<GstFilingScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _gstNumberController = TextEditingController();
  final TextEditingController _turnoverController = TextEditingController();
  final TextEditingController _durationCustomController = TextEditingController();

  String _selectedDuration = '3 Months';

  PlatformFile? _pickedFile;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _durationCustomController.text = _selectedDuration;
    _prefillShopGst();
  }

  Future<void> _prefillShopGst() async {
    try {
      final settings = await ShopSettingsService.getSettings();
      final gst = settings['gst_number']?.toString() ?? '';
      if (gst.isNotEmpty && mounted) {
        setState(() {
          _gstNumberController.text = gst.toUpperCase();
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _gstNumberController.dispose();
    _turnoverController.dispose();
    _durationCustomController.dispose();
    super.dispose();
  }

  Future<void> _pickFile({List<String>? allowedExtensions}) async {
    try {
      FilePickerResult? result;
      if (allowedExtensions != null && allowedExtensions.isNotEmpty) {
        result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: allowedExtensions,
          withData: true,
        );
      } else {
        result = await FilePicker.platform.pickFiles(
          type: FileType.any,
          withData: true,
        );
      }

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          _pickedFile = result!.files.first;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking file: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _submitUpload() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_pickedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a bill file to upload.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    Uint8List? fileBytes = _pickedFile!.bytes;
    String? filePathOnDisk = kIsWeb ? null : _pickedFile!.path;

    setState(() {
      _isUploading = true;
    });

    try {
      final newFiling = await GstFilingService.uploadFiling(
        fileBytes: fileBytes ?? Uint8List(0),
        fileName: _pickedFile!.name,
        gstNumber: _gstNumberController.text.trim().toUpperCase(),
        turnover: _turnoverController.text.trim(),
        durationMonths: _durationCustomController.text.trim().isNotEmpty
            ? _durationCustomController.text.trim()
            : _selectedDuration,
        filePathOnDisk: filePathOnDisk,
        onSendProgress: (sent, total) {},
      );

      ref.read(gstFilingsProvider.notifier).addFiling(newFiling);

      if (mounted) {
        setState(() {
          _pickedFile = null;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bills uploaded successfully! Our finance team will review them.'),
            backgroundColor: Color(0xFF166534),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Upload failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  Future<void> _confirmDelete(GstFiling filing) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.delete_outline, color: Colors.red, size: 24),
              SizedBox(width: 8),
              Text('Delete Uploaded File?'),
            ],
          ),
          content: Text(
            'Are you sure you want to delete "${filing.fileName}"? This will permanently remove the file from storage.',
            style: const TextStyle(fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      try {
        await ref.read(gstFilingsProvider.notifier).deleteFiling(filing.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('File deleted successfully.'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete file: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _downloadFile(GstFiling filing) async {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Downloading ${filing.fileName}...')),
      );

      final bytes = await GstFilingService.downloadFilingBytes(filing.id);
      
      final ext = filing.fileName.contains('.')
          ? filing.fileName.split('.').last
          : 'bin';
      final baseName = filing.fileName.replaceAll('.$ext', '');

      final result = await FileDownloadHelper.saveFile(
        name: baseName,
        bytes: bytes,
        fileExtension: ext,
        dialogTitle: 'Save GST Filing File',
      );

      if (mounted) {
        if (result.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('File saved successfully! ${result.savedPath ?? ""}'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Save error: ${result.errorMessage ?? "Failed to save file"}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Download failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final filingsAsync = ref.watch(gstFilingsProvider);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Header & Highlight Banner
              GstFilingHeaderBanner(
                isDark: isDark,
                onRefresh: () {
                  ref.read(gstFilingsProvider.notifier).refresh();
                  _prefillShopGst();
                },
              ),
              const SizedBox(height: 20),

              // Main Upload Form Card
              GstFilingUploadForm(
                isDark: isDark,
                formKey: _formKey,
                gstController: _gstNumberController,
                turnoverController: _turnoverController,
                selectedDuration:
                    int.tryParse(_selectedDuration.split(' ').first) ?? 3,
                onDurationChanged: (m) => setState(
                  () => _selectedDuration = '$m ${m == 1 ? 'Month' : 'Months'}',
                ),
                pickedFile: _pickedFile,
                onPickFile: _pickFile,
                onClearFile: () => setState(() => _pickedFile = null),
                isUploading: _isUploading,
                onSubmit: _submitUpload,
              ),
              const SizedBox(height: 24),

              // Uploaded Filing History List
              GstFilingHistoryList(
                isDark: isDark,
                filingsAsync: filingsAsync,
                onRetry: () => ref.read(gstFilingsProvider.notifier).refresh(),
                onDownload: _downloadFile,
                onDelete: _confirmDelete,
              ),
              const SizedBox(height: 24),
              GstFilingSupportDesk(isDark: isDark),
            ],
          ),
        ),
      ),
    );
  }
}
