import '../config/api_client.dart';
import '../utils/server_time_helper.dart';
import 'inventory_service.dart';

// --- Models ---
class SubscriptionPlanModel {
  final String code;
  final String name;
  final int durationDays;
  final int durationMonths;
  final double baseAmount;
  final double discountPercent;
  final double gstRate;
  final double finalAmount;

  const SubscriptionPlanModel({
    required this.code,
    required this.name,
    required this.durationDays,
    required this.durationMonths,
    required this.baseAmount,
    required this.discountPercent,
    required this.gstRate,
    required this.finalAmount,
  });

  factory SubscriptionPlanModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlanModel(
      code: json['code']?.toString() ?? '1M',
      name: json['name']?.toString() ?? '1 Month',
      durationDays: (json['duration_days'] as num?)?.toInt() ?? 30,
      durationMonths: (json['duration_months'] as num?)?.toInt() ?? 1,
      baseAmount: (json['base_amount'] as num?)?.toDouble() ?? 0.0,
      discountPercent: (json['discount_percent'] as num?)?.toDouble() ?? 0.0,
      gstRate: (json['gst_rate'] as num?)?.toDouble() ?? 18.0,
      finalAmount: (json['final_amount'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class ShopSubscriptionModel {
  final String status;
  final String planCode;
  final String planName;
  final DateTime startsAtIst;
  final DateTime endsAtIst;

  const ShopSubscriptionModel({
    required this.status,
    required this.planCode,
    required this.planName,
    required this.startsAtIst,
    required this.endsAtIst,
  });

  factory ShopSubscriptionModel.fromJson(Map<String, dynamic> json) {
    return ShopSubscriptionModel(
      status: json['status']?.toString() ?? 'EXPIRED',
      planCode: json['plan_code']?.toString() ?? '1M',
      planName: json['plan_name']?.toString() ?? 'SirfBill Pharma',
      startsAtIst: ServerTimeHelper.parseToIst(json['starts_at']?.toString()),
      endsAtIst: ServerTimeHelper.parseToIst(json['ends_at']?.toString()),
    );
  }
}

class SubscriptionInvoiceModel {
  final String invoiceNo;
  final String planName;
  final DateTime purchasedAtIst;
  final DateTime endsAtIst;
  final double baseAmount;
  final double discountAmount;
  final double cgstAmount;
  final double sgstAmount;
  final double gstAmount;
  final double totalAmount;
  final String paymentGateway;
  final String paymentRef;
  final String settlementStatus;
  final String companyGstin;

  const SubscriptionInvoiceModel({
    required this.invoiceNo,
    required this.planName,
    required this.purchasedAtIst,
    required this.endsAtIst,
    required this.baseAmount,
    required this.discountAmount,
    required this.cgstAmount,
    required this.sgstAmount,
    required this.gstAmount,
    required this.totalAmount,
    required this.paymentGateway,
    required this.paymentRef,
    required this.settlementStatus,
    required this.companyGstin,
  });

  factory SubscriptionInvoiceModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionInvoiceModel(
      invoiceNo: json['invoice_no']?.toString() ?? '',
      planName: json['plan_name']?.toString() ?? 'SirfBill Pharma',
      purchasedAtIst:
          ServerTimeHelper.parseToIst(json['purchased_at']?.toString()),
      endsAtIst: ServerTimeHelper.parseToIst(json['ends_at']?.toString()),
      baseAmount: (json['base_amount'] as num?)?.toDouble() ?? 0.0,
      discountAmount: (json['discount_amount'] as num?)?.toDouble() ?? 0.0,
      cgstAmount: (json['cgst_amount'] as num?)?.toDouble() ?? 0.0,
      sgstAmount: (json['sgst_amount'] as num?)?.toDouble() ?? 0.0,
      gstAmount: (json['gst_amount'] as num?)?.toDouble() ?? 0.0,
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      paymentGateway: json['payment_gateway']?.toString() ?? 'RAZORPAY',
      paymentRef: json['payment_ref']?.toString() ?? '',
      settlementStatus:
          json['settlement_status']?.toString() ?? 'SUCCESS / CLEARED',
      companyGstin:
          json['company_gstin']?.toString() ?? '19GAVPB2738B1ZL',
    );
  }
}

class SubscriptionStatusResult {
  final ShopSubscriptionModel? subscription;
  final List<SubscriptionInvoiceModel> invoices;

  const SubscriptionStatusResult({
    required this.subscription,
    required this.invoices,
  });
}

// --- Service ---
class SubscriptionService {
  SubscriptionService._();

  /// Fetches active subscription plans from backend.
  static Future<List<SubscriptionPlanModel>> getPlans() async {
    final response = await ApiClient().dio.get('/api/subscription/plans');
    final data = response.data as Map<String, dynamic>;
    ServerTimeHelper.syncFromServerString(data['server_time']?.toString());
    final rawPlans = data['plans'] as List? ?? [];
    return rawPlans
        .map((e) =>
            SubscriptionPlanModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// Temporary helper: uses logged-in shop_id, or falls back to 'test_shop_1'
  /// while testing unauthenticated (TODO: remove fallback when auth is wired).
  static Future<String> _resolveShopId() async {
    try {
      return await InventoryService.getShopId();
    } catch (_) {
      return 'test_shop_1';
    }
  }

  /// Fetches current shop subscription status and GST invoice history.
  static Future<SubscriptionStatusResult> getStatus() async {
    final shopId = await _resolveShopId();
    final response = await ApiClient().dio.get(
      '/api/subscription/status',
      queryParameters: {'shop_id': shopId},
    );
    final data = response.data as Map<String, dynamic>;
    ServerTimeHelper.syncFromServerString(data['server_time']?.toString());

    final rawSub = data['subscription'];
    final sub = rawSub is Map
        ? ShopSubscriptionModel.fromJson(Map<String, dynamic>.from(rawSub))
        : null;

    final rawInvoices = data['invoices'] as List? ?? [];
    final invoices = rawInvoices
        .map((e) =>
            SubscriptionInvoiceModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    return SubscriptionStatusResult(subscription: sub, invoices: invoices);
  }

  /// Completes subscription checkout and creates an immutable GST invoice.
  static Future<SubscriptionInvoiceModel> checkout({
    required String planCode,
    required String paymentRef,
    String paymentGateway = 'RAZORPAY',
  }) async {
    final shopId = await _resolveShopId();
    final response = await ApiClient().dio.post(
      '/api/subscription/checkout',
      data: {
        'shop_id': shopId,
        'plan_code': planCode,
        'payment_ref': paymentRef,
        'payment_gateway': paymentGateway,
      },
    );
    final data = response.data as Map<String, dynamic>;
    ServerTimeHelper.syncFromServerString(data['server_time']?.toString());
    return SubscriptionInvoiceModel.fromJson(
      Map<String, dynamic>.from(data['invoice'] as Map),
    );
  }
}
