class PurchaseVendor {
  final String id;
  final String vendorCode;
  final String name;
  final String phone;
  final String email;
  final String gstin;
  final String address;
  final String category;
  final String paymentTerms;
  final String contactPerson;
  final String panNumber;
  final String bankName;
  final String accountNumber;
  final String ifscCode;
  final String notes;
  final double openingBalance;
  final double outstandingBalance;
  final bool isActive;

  const PurchaseVendor({
    required this.id,
    this.vendorCode = '',
    required this.name,
    this.phone = '',
    this.email = '',
    this.gstin = '',
    this.address = '',
    this.category = '',
    this.paymentTerms = 'Net 30',
    this.contactPerson = '',
    this.panNumber = '',
    this.bankName = '',
    this.accountNumber = '',
    this.ifscCode = '',
    this.notes = '',
    this.openingBalance = 0,
    this.outstandingBalance = 0,
    this.isActive = true,
  });

  factory PurchaseVendor.fromJson(Map<String, dynamic> j) => PurchaseVendor(
        id: (j['id'] ?? '').toString(),
        vendorCode: (j['vendor_code'] ?? '').toString(),
        name: (j['name'] ?? '').toString(),
        phone: (j['phone'] ?? '').toString(),
        email: (j['email'] ?? '').toString(),
        gstin: (j['gstin'] ?? '').toString(),
        address: (j['address'] ?? '').toString(),
        category: (j['category'] ?? '').toString(),
        paymentTerms: (j['payment_terms'] ?? 'Net 30').toString(),
        contactPerson: (j['contact_person'] ?? '').toString(),
        panNumber: (j['pan_number'] ?? '').toString(),
        bankName: (j['bank_name'] ?? '').toString(),
        accountNumber: (j['account_number'] ?? '').toString(),
        ifscCode: (j['ifsc_code'] ?? '').toString(),
        notes: (j['notes'] ?? '').toString(),
        openingBalance: (j['opening_balance'] as num?)?.toDouble() ?? 0,
        outstandingBalance: (j['outstanding_balance'] as num?)?.toDouble() ?? 0,
        isActive: j['is_active'] != false,
      );
}

class PurchaseRequisition {
  final String id;
  final String reqCode;
  final String department;
  final String? storeId;
  final String storeName;
  final String requestedBy;
  final String priority;
  final String status;
  final List<Map<String, dynamic>> items;
  final String notes;
  final String createdAt;

  const PurchaseRequisition({
    required this.id,
    this.reqCode = '',
    this.department = 'Housekeeping',
    this.storeId,
    this.storeName = '',
    this.requestedBy = '',
    this.priority = 'Medium',
    this.status = 'Pending',
    this.items = const [],
    this.notes = '',
    this.createdAt = '',
  });

  factory PurchaseRequisition.fromJson(Map<String, dynamic> j) => PurchaseRequisition(
        id: (j['id'] ?? '').toString(),
        reqCode: (j['requisition_code'] ?? j['req_code'] ?? '').toString(),
        department: (j['department'] ?? 'Housekeeping').toString(),
        storeId: j['store_id']?.toString(),
        storeName: (j['store_name'] ?? '').toString(),
        requestedBy: (j['requested_by'] ?? '').toString(),
        priority: (j['priority'] ?? 'Medium').toString(),
        status: (j['status'] ?? 'Pending').toString(),
        items: (j['items'] is List) ? (j['items'] as List).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() : const [],
        notes: (j['notes'] ?? '').toString(),
        createdAt: (j['created_at'] ?? '').toString().split('T').first,
      );
}

class PurchaseOrder {
  final String id;
  final String poNumber;
  final String vendorId;
  final String vendorName;
  final String? storeId;
  final String storeName;
  final String orderDate;
  final String? expectedDate;
  final String category;
  final String? pdfUrl;
  final bool emailSent;
  final String? emailSentAt;
  final double totalAmount;
  final String status;
  final List<Map<String, dynamic>> items;

  const PurchaseOrder({
    required this.id,
    this.poNumber = '',
    required this.vendorId,
    this.vendorName = '',
    this.storeId,
    this.storeName = '',
    this.orderDate = '',
    this.expectedDate,
    this.category = '',
    this.pdfUrl,
    this.emailSent = false,
    this.emailSentAt,
    this.totalAmount = 0,
    this.status = 'Draft',
    this.items = const [],
  });

  factory PurchaseOrder.fromJson(Map<String, dynamic> j) => PurchaseOrder(
        id: (j['id'] ?? '').toString(),
        poNumber: (j['po_number'] ?? j['po_code'] ?? '').toString(),
        vendorId: (j['vendor_id'] ?? '').toString(),
        vendorName: (j['vendor_name'] ?? '').toString(),
        storeId: j['store_id']?.toString(),
        storeName: (j['store_name'] ?? '').toString(),
        orderDate: (j['order_date'] ?? '').toString().split('T').first,
        expectedDate: j['expected_date']?.toString().split('T').first,
        category: (j['category'] ?? '').toString(),
        pdfUrl: j['pdf_url']?.toString(),
        emailSent: j['email_sent'] == true,
        emailSentAt: j['email_sent_at']?.toString(),
        totalAmount: (j['total_amount'] as num?)?.toDouble() ?? 0,
        status: (j['status'] ?? 'Draft').toString(),
        items: (j['items'] is List) ? (j['items'] as List).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() : const [],
      );
}

class PurchaseInvoice {
  final String id;
  final String vendorId;
  final String vendorName;
  final String invoiceNumber;
  final String invoiceDate;
  final String? dueDate;
  final double subtotal;
  final double taxAmount;
  final double totalAmount;
  final double paidAmount;
  final double balanceDue;
  final String paymentStatus;

  const PurchaseInvoice({
    required this.id,
    required this.vendorId,
    this.vendorName = '',
    required this.invoiceNumber,
    this.invoiceDate = '',
    this.dueDate,
    this.subtotal = 0,
    this.taxAmount = 0,
    this.totalAmount = 0,
    this.paidAmount = 0,
    this.balanceDue = 0,
    this.paymentStatus = 'Unpaid',
  });

  factory PurchaseInvoice.fromJson(Map<String, dynamic> j) => PurchaseInvoice(
        id: (j['id'] ?? '').toString(),
        vendorId: (j['vendor_id'] ?? '').toString(),
        vendorName: (j['vendor_name'] ?? '').toString(),
        invoiceNumber: (j['invoice_number'] ?? '').toString(),
        invoiceDate: (j['invoice_date'] ?? '').toString().split('T').first,
        dueDate: j['due_date']?.toString().split('T').first,
        subtotal: (j['subtotal'] as num?)?.toDouble() ?? 0,
        taxAmount: (j['tax_amount'] as num?)?.toDouble() ?? 0,
        totalAmount: (j['total_amount'] as num?)?.toDouble() ?? 0,
        paidAmount: (j['paid_amount'] as num?)?.toDouble() ?? 0,
        balanceDue: (j['balance_due'] as num?)?.toDouble() ?? 0,
        paymentStatus: (j['payment_status'] ?? 'Unpaid').toString(),
      );
}

class PurchaseAnalyticsSummary {
  final List<Map<String, dynamic>> monthlySpend;
  final List<Map<String, dynamic>> topVendors;
  final List<Map<String, dynamic>> categorySpend;
  final int pendingPos;
  final int pendingGrns;
  final double totalPayables;

  const PurchaseAnalyticsSummary({
    this.monthlySpend = const [],
    this.topVendors = const [],
    this.categorySpend = const [],
    this.pendingPos = 0,
    this.pendingGrns = 0,
    this.totalPayables = 0,
  });

  factory PurchaseAnalyticsSummary.fromJson(Map<String, dynamic> j) => PurchaseAnalyticsSummary(
        monthlySpend: (j['monthly_spend'] is List) ? (j['monthly_spend'] as List).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() : const [],
        topVendors: (j['top_vendors'] is List) ? (j['top_vendors'] as List).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() : const [],
        categorySpend: (j['category_spend'] is List) ? (j['category_spend'] as List).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() : const [],
        pendingPos: (j['pending_pos'] as num?)?.toInt() ?? 0,
        pendingGrns: (j['pending_grns'] as num?)?.toInt() ?? 0,
        totalPayables: (j['total_payables'] as num?)?.toDouble() ?? 0,
      );
}
