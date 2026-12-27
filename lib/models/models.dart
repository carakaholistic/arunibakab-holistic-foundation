class StaffRoleEntry {
  final String email;
  final String role;

  const StaffRoleEntry({
    required this.email,
    required this.role,
  });

  factory StaffRoleEntry.fromJson(Map<String, dynamic> json) {
    return StaffRoleEntry(
      email: (json['email'] ?? '').toString(),
      role: (json['role'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'email': email.trim().toLowerCase(),
        'role': role.trim(),
      };
}

class CompanyModel {
  final String id;
  final String businessName;
  final String contactNumber;
  final String gstNumber;
  final String emailAddress;
  final String address;
  final String pinCode;
  final String country;
  final String logoBase64;
  final String adminEmail;
  final bool isAdmin;
  final String userRole;
  final List<StaffRoleEntry> roles;
  final String updatedAt;

  const CompanyModel({
    required this.id,
    required this.businessName,
    required this.contactNumber,
    required this.gstNumber,
    this.emailAddress = '',
    required this.address,
    required this.pinCode,
    required this.country,
    required this.logoBase64,
    required this.adminEmail,
    required this.isAdmin,
    required this.userRole,
    required this.roles,
    required this.updatedAt,
  });

  factory CompanyModel.fromJson(Map<String, dynamic> json) {
    final rawRoles =
        (json['roles'] is List) ? (json['roles'] as List) : const [];
    final List<StaffRoleEntry> parsedRoles = [];
    for (final item in rawRoles) {
      if (item is Map<String, dynamic>) {
        parsedRoles.add(StaffRoleEntry.fromJson(item));
      }
    }

    return CompanyModel(
      id: (json['id'] ?? '').toString(),
      businessName: (json['businessName'] ?? '').toString(),
      contactNumber: (json['contactNumber'] ?? '').toString(),
      gstNumber: (json['gstNumber'] ?? '').toString(),
      emailAddress: (json['emailAddress'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      pinCode: (json['pinCode'] ?? '').toString(),
      country: (json['country'] ?? '').toString(),
      logoBase64: (json['logoBase64'] ?? '').toString(),
      adminEmail: (json['adminEmail'] ?? '').toString(),
      isAdmin: json['isAdmin'] == true,
      userRole: (json['userRole'] ?? 'Staff').toString(),
      roles: parsedRoles,
      updatedAt: (json['updatedAt'] ?? '').toString(),
    );
  }
}

enum AppRouteId {
  dashboard,
  company,
  appSettings,
  accountsProfitLoss,
  accountsAiPrediction,
  dataEntryItemsServices,
  dataEntryPatronsVendors,
  fundFlowExpenses,
  fundFlowCashBank,
  labelPrint,
  prescription,
  purchasesBills,
  purchasesOrder,
  purchasesQuotation,
  salesInvoice,
  salesEstimate,
  salesReturnCreditNote,
}

class RouteMeta {
  final AppRouteId id;
  final String title;
  final String section;
  final String phaseNote;

  const RouteMeta({
    required this.id,
    required this.title,
    required this.section,
    required this.phaseNote,
  });
}

const Map<AppRouteId, RouteMeta> kRouteMeta = {
  AppRouteId.dashboard: RouteMeta(
    id: AppRouteId.dashboard,
    title: 'Dashboard',
    section: 'Home',
    phaseNote: 'Clinic overview synchronized with Google Drive.',
  ),
  AppRouteId.company: RouteMeta(
    id: AppRouteId.company,
    title: 'Company Details',
    section: 'Top Menu',
    phaseNote: 'Manage business profile, logo, and role permissions.',
  ),
  AppRouteId.appSettings: RouteMeta(
    id: AppRouteId.appSettings,
    title: 'App Settings',
    section: 'Top Menu',
    phaseNote:
        'WhatsApp invoice setup, Gemini prescription OCR key, printer format, and desktop/mobile download links will appear here in Phase 2.',
  ),
  AppRouteId.accountsProfitLoss: RouteMeta(
    id: AppRouteId.accountsProfitLoss,
    title: 'Profit / Loss',
    section: 'Accounts',
    phaseNote:
        'Automated Profit & Loss accounting reports linked to your Company database will appear here once finalized.',
  ),
  AppRouteId.accountsAiPrediction: RouteMeta(
    id: AppRouteId.accountsAiPrediction,
    title: 'AI Prediction',
    section: 'Accounts',
    phaseNote:
        'AI-driven cashflow, demand, and restock forecasting will appear here in Phase 2.',
  ),
  AppRouteId.dataEntryItemsServices: RouteMeta(
    id: AppRouteId.dataEntryItemsServices,
    title: 'Items & Services',
    section: 'Data Entry',
    phaseNote:
        'Medicine catalog, batch/expiry tracking, services, and QR code scan auto-inventory updates will appear here in Phase 2.',
  ),
  AppRouteId.dataEntryPatronsVendors: RouteMeta(
    id: AppRouteId.dataEntryPatronsVendors,
    title: 'Patrons & Vendors',
    section: 'Data Entry',
    phaseNote:
        'Patient profiles, vendor directory, and receivable/payable ledgers will appear here in Phase 2.',
  ),
  AppRouteId.fundFlowExpenses: RouteMeta(
    id: AppRouteId.fundFlowExpenses,
    title: 'Expenses',
    section: 'Fund Flow',
    phaseNote:
        'Clinic expense logging and categorization synced to Google Drive will appear here in Phase 2.',
  ),
  AppRouteId.fundFlowCashBank: RouteMeta(
    id: AppRouteId.fundFlowCashBank,
    title: 'Cash & Bank',
    section: 'Fund Flow',
    phaseNote:
        'Cash drawer, UPI, and bank account reconciliation will appear here in Phase 2.',
  ),
  AppRouteId.labelPrint: RouteMeta(
    id: AppRouteId.labelPrint,
    title: 'Label Print',
    section: 'Label Print',
    phaseNote:
        'Medicine dosage label & QR barcode sticker designer and printing module will appear here in Phase 2.',
  ),
  AppRouteId.prescription: RouteMeta(
    id: AppRouteId.prescription,
    title: 'Prescription',
    section: 'Prescription',
    phaseNote:
        'Handwriting-to-automated prescription input (with photo crop, Gemini AI OCR & pharmacist verification) will appear here in Phase 2.',
  ),
  AppRouteId.purchasesBills: RouteMeta(
    id: AppRouteId.purchasesBills,
    title: 'Purchase Bills',
    section: 'Purchases',
    phaseNote:
        'Supplier purchase entry with automatic stock addition via QR/barcode scanning will appear here in Phase 2.',
  ),
  AppRouteId.purchasesOrder: RouteMeta(
    id: AppRouteId.purchasesOrder,
    title: 'Purchase Order',
    section: 'Purchases',
    phaseNote:
        'Supplier purchase order creation and tracking will appear here in Phase 2.',
  ),
  AppRouteId.purchasesQuotation: RouteMeta(
    id: AppRouteId.purchasesQuotation,
    title: 'Purchase Quotation',
    section: 'Purchases',
    phaseNote:
        'Vendor quotation comparison and conversion to purchase orders will appear here in Phase 2.',
  ),
  AppRouteId.salesInvoice: RouteMeta(
    id: AppRouteId.salesInvoice,
    title: 'Sales Invoice',
    section: 'Sales',
    phaseNote:
        'GST sales invoice generation with synchronized inventory deduction and built-in WhatsApp invoice sharing will appear here in Phase 2.',
  ),
  AppRouteId.salesEstimate: RouteMeta(
    id: AppRouteId.salesEstimate,
    title: 'Sales Estimate',
    section: 'Sales',
    phaseNote:
        'Patient treatment/medicine estimates convertible to invoices will appear here in Phase 2.',
  ),
  AppRouteId.salesReturnCreditNote: RouteMeta(
    id: AppRouteId.salesReturnCreditNote,
    title: 'Sales Return / Credit Note',
    section: 'Sales',
    phaseNote:
        'Sales returns, stock restocking, and credit notes will appear here in Phase 2.',
  ),
};
