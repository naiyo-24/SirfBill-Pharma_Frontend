import 'package:flutter/material.dart';
import '../../../services/subscription_service.dart';

// --- Subscription Pop-up Dialogs ---
class SubscriptionDialogs {
  SubscriptionDialogs._();

  /// Shows a Payment Successful dialog with Invoice # and Download button.
  static Future<void> showPaymentSuccess(
    BuildContext context, {
    required SubscriptionInvoiceModel invoice,
    required VoidCallback onDownloadInvoice,
  }) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: const Icon(
          Icons.check_circle_rounded,
          color: Color(0xFF166534),
          size: 48,
        ),
        title: const Text(
          'Payment Successful!',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${invoice.planName} is now active.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text('Invoice #: ${invoice.invoiceNo}'),
            Text('Amount Paid: ₹${invoice.totalAmount.toStringAsFixed(0)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Done'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(ctx).pop();
              onDownloadInvoice();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF166534),
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.picture_as_pdf_rounded, size: 16),
            label: const Text('Download Invoice'),
          ),
        ],
      ),
    );
  }

  /// Shows a Payment Failed dialog with Retry and Close actions.
  static Future<void> showPaymentFailed(
    BuildContext context, {
    required String error,
    required VoidCallback onRetry,
  }) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: const Icon(
          Icons.error_rounded,
          color: Color(0xFFDC2626),
          size: 48,
        ),
        title: const Text(
          'Payment Failed',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: Text(
          error,
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              onRetry();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  /// Shows a non-blocking renewal reminder with Later & Pay buttons.
  static Future<void> showRenewalReminder(
    BuildContext context, {
    required VoidCallback onPay,
  }) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: const Icon(
          Icons.workspace_premium_rounded,
          color: Color(0xFFD97706),
          size: 44,
        ),
        title: const Text(
          'Subscription Renewal Reminder',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        content: const Text(
          'Your SirfBill Pharma Subscription Is Due For Renewal. Please Renew To Keep Enjoying Uninterrupted Service.',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Later'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              onPay();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF166534),
              foregroundColor: Colors.white,
            ),
            child: const Text('Pay'),
          ),
        ],
      ),
    );
  }

  /// Shows an "Online Payment Coming Soon" dialog until gateway is finalized.
  static Future<void> showPaymentComingSoon(
    BuildContext context, {
    required String planLabel,
    required String priceLabel,
    required VoidCallback onWhatsApp,
  }) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: const Icon(
          Icons.lock_clock_rounded,
          color: Color(0xFF166534),
          size: 44,
        ),
        title: const Text(
          'Online Payment Coming Soon',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        content: Text(
          'Online payment integration is currently being finalized. To activate or renew your $planLabel ($priceLabel) plan, please contact our SirfBill Support Desk.',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(ctx).pop();
              onWhatsApp();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF16A34A),
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.chat_rounded, size: 16),
            label: const Text('WhatsApp Support'),
          ),
        ],
      ),
    );
  }
}
