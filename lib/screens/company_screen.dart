import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../data/countries.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

const List<String> kStaffRoles = [
  'Physician',
  'Manager',
  'Pharmacist',
  'Attendant',
];

class CompanyScreen extends StatefulWidget {
  final AppState appState;

  const CompanyScreen({super.key, required this.appState});

  @override
  State<CompanyScreen> createState() => _CompanyScreenState();
}

class _CompanyScreenState extends State<CompanyScreen> {
  static const String _addNewCompanySentinel = '__ADD_NEW_COMPANY__';
  bool _isCreatingNew = false;

  @override
  Widget build(BuildContext context) {
    final companies = widget.appState.companies;
    final isMasterAdmin = widget.appState.isMasterAdmin;
    final activeCompany = widget.appState.activeCompany;

    final bool showingBlankNew =
        isMasterAdmin && (_isCreatingNew || companies.isEmpty);

    return SingleChildScrollView(
      padding: AppLayout.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Bar over both tiles (Prompt 1a)
          _buildCompanyTopBar(
            companies: companies,
            activeCompany: activeCompany,
            isMasterAdmin: isMasterAdmin,
            showingBlankNew: showingBlankNew,
          ),
          const SizedBox(height: 18),

          if (!isMasterAdmin && companies.isEmpty)
            Container(
              padding: const EdgeInsets.all(28),
              decoration: AppDecorations.standardCard(
                radius: AppLayout.radiusCard,
                borderWidth: 1.0,
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.domain_disabled_rounded,
                    size: 46,
                    color: AppColors.textMuted,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'No Company Assigned Yet',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Please contact the ${AppBrand.adminLabel} to assign your email to a Company.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                  ),
                ],
              ),
            )
          else if (showingBlankNew)
            _CompanyPairSection(
              key: const ValueKey('company_new_draft'),
              appState: widget.appState,
              company: null,
              isMasterAdmin: true,
              onCompanyCreated: () {
                if (mounted) {
                  setState(() => _isCreatingNew = false);
                }
              },
            )
          else if (activeCompany != null)
            _CompanyPairSection(
              key: ValueKey('company_${activeCompany.id}'),
              appState: widget.appState,
              company: activeCompany,
              isMasterAdmin: isMasterAdmin,
              onCompanyCreated: () {},
            ),
        ],
      ),
    );
  }

  Widget _buildCompanyTopBar({
    required List<CompanyModel> companies,
    required CompanyModel? activeCompany,
    required bool isMasterAdmin,
    required bool showingBlankNew,
  }) {
    final String? dropdownValue = showingBlankNew ? null : activeCompany?.id;

    final List<DropdownMenuItem<String>> items = [];
    for (final c in companies) {
      items.add(
        DropdownMenuItem<String>(
          value: c.id,
          child: Text(
            c.businessName,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textDark,
              fontWeight: FontWeight.w700,
              fontSize: 14.5,
            ),
          ),
        ),
      );
    }

    if (isMasterAdmin) {
      items.add(
        const DropdownMenuItem<String>(
          value: _addNewCompanySentinel,
          child: Row(
            children: [
              Icon(
                Icons.add_circle_outline_rounded,
                size: 18,
                color: AppColors.primaryTeal,
              ),
              SizedBox(width: 8),
              Text(
                '+ Add New Company',
                style: TextStyle(
                  color: AppColors.primaryTeal,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: AppDecorations.accentCard(),
      child: Wrap(
        spacing: 16,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 220, maxWidth: 320),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              decoration: AppDecorations.standardCard(
                radius: AppLayout.radiusSm,
                color: AppColors.white,
                borderColor: AppColors.mutedGold,
                borderWidth: 1.2,
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: dropdownValue,
                  isExpanded: true,
                  dropdownColor: AppColors.backgroundCream,
                  hint: const Text(
                    '',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 14,
                    ),
                  ),
                  icon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppColors.primaryTeal,
                  ),
                  items: items,
                  onChanged: (val) {
                    if (val == null) return;
                    if (val == _addNewCompanySentinel) {
                      setState(() => _isCreatingNew = true);
                    } else {
                      setState(() => _isCreatingNew = false);
                      widget.appState.selectCompany(val);
                    }
                  },
                ),
              ),
            ),
          ),
          const Text(
            'Each Company has its own secure Google Drive database',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _CompanyPairSection extends StatefulWidget {
  final AppState appState;
  final CompanyModel? company;
  final bool isMasterAdmin;
  final VoidCallback onCompanyCreated;

  const _CompanyPairSection({
    super.key,
    required this.appState,
    required this.company,
    required this.isMasterAdmin,
    required this.onCompanyCreated,
  });

  @override
  State<_CompanyPairSection> createState() => _CompanyPairSectionState();
}

class _CompanyPairSectionState extends State<_CompanyPairSection> {
  final ImagePicker _picker = ImagePicker();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _pinCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _gstCtrl;
  String? _selectedCountry;
  String _logoBase64 = '';
  bool _logoDirty = false;

  // Tile 2: 4 assignable staff rows (Row 1 is locked Admin email)
  late final List<TextEditingController> _staffEmailCtrls;
  late final List<String?> _staffRoles;
  late final List<bool> _hadEmailText;

  bool _savingTile1 = false;
  bool _savingTile2 = false;
  bool _deleting = false;
  bool _showMandatoryWarning = false;

  String _digitsOnlyMax(String input, int maxLen) {
    final digits = input.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length <= maxLen) return digits;
    return digits.substring(digits.length - maxLen);
  }

  @override
  void initState() {
    super.initState();
    final c = widget.company;
    _nameCtrl = TextEditingController(text: c?.businessName ?? '');
    _addressCtrl = TextEditingController(text: c?.address ?? '');
    _pinCtrl = TextEditingController(
      text: c != null ? _digitsOnlyMax(c.pinCode, 6) : '',
    );
    _phoneCtrl = TextEditingController(
      text: c != null ? _digitsOnlyMax(c.contactNumber, 10) : '',
    );
    _gstCtrl = TextEditingController(text: c?.gstNumber ?? '');
    _selectedCountry =
        (c != null && kAllCountries.contains(c.country)) ? c.country : null;
    _logoBase64 = c?.logoBase64 ?? '';

    _staffEmailCtrls = [];
    _staffRoles = [];
    _hadEmailText = [];
    for (int i = 0; i < 4; i++) {
      final existingEmail =
          (c != null && i < c.roles.length) ? c.roles[i].email : '';
      final existingRole =
          (c != null && i < c.roles.length) ? c.roles[i].role : '';
      final ctrl = TextEditingController(text: existingEmail);
      final idx = i;
      _hadEmailText.add(existingEmail.trim().isNotEmpty);
      ctrl.addListener(() {
        final nowEmpty = ctrl.text.trim().isEmpty;
        if (_hadEmailText[idx] && nowEmpty && _staffRoles[idx] != null) {
          setState(() => _staffRoles[idx] = null);
        }
        _hadEmailText[idx] = !nowEmpty;
      });
      _staffEmailCtrls.add(ctrl);
      _staffRoles.add(kStaffRoles.contains(existingRole) ? existingRole : null);
    }

    for (final ctrl in [_nameCtrl, _addressCtrl, _pinCtrl, _phoneCtrl]) {
      ctrl.addListener(_onFormChanged);
    }
  }

  @override
  void didUpdateWidget(covariant _CompanyPairSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    final updated = widget.company;
    if (updated != null &&
        (oldWidget.company == null ||
            oldWidget.company!.updatedAt != updated.updatedAt)) {
      _nameCtrl.text = updated.businessName;
      _addressCtrl.text = updated.address;
      _pinCtrl.text = _digitsOnlyMax(updated.pinCode, 6);
      _phoneCtrl.text = _digitsOnlyMax(updated.contactNumber, 10);
      _gstCtrl.text = updated.gstNumber;
      _selectedCountry =
          kAllCountries.contains(updated.country) ? updated.country : null;
      if (!_logoDirty) {
        _logoBase64 = updated.logoBase64;
      }
      for (int i = 0; i < 4; i++) {
        final e = i < updated.roles.length ? updated.roles[i].email : '';
        final r = i < updated.roles.length ? updated.roles[i].role : '';
        _staffEmailCtrls[i].text = e;
        _hadEmailText[i] = e.trim().isNotEmpty;
        _staffRoles[i] = kStaffRoles.contains(r) ? r : null;
      }
    }
  }

  void _onFormChanged() {
    if (!mounted) return;
    if (_showMandatoryWarning && _areMandatoryFieldsFilled) {
      setState(() => _showMandatoryWarning = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _pinCtrl.dispose();
    _phoneCtrl.dispose();
    _gstCtrl.dispose();
    for (final c in _staffEmailCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _areMandatoryFieldsFilled {
    return _nameCtrl.text.trim().isNotEmpty &&
        _addressCtrl.text.trim().isNotEmpty &&
        _pinCtrl.text.trim().isNotEmpty &&
        _phoneCtrl.text.trim().isNotEmpty &&
        (_selectedCountry != null && _selectedCountry!.isNotEmpty);
  }

  Future<void> _pickLogo() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (bytes.length > 1400 * 1024) {
        _showSnack(
          'Logo image is too large. Please choose an image under 1.4 MB.',
          isError: true,
        );
        return;
      }
      setState(() {
        _logoBase64 = base64Encode(bytes);
        _logoDirty = true;
      });
    } catch (_) {
      _showSnack('Could not open image picker on this device.', isError: true);
    }
  }

  Future<void> _openCountryPicker() async {
    final chosen = await showDialog<String>(
      context: context,
      builder: (ctx) => _SearchableCountryDialog(
        selectedCountry: _selectedCountry,
      ),
    );
    if (chosen != null && mounted) {
      setState(() {
        _selectedCountry = chosen;
        if (_showMandatoryWarning && _areMandatoryFieldsFilled) {
          _showMandatoryWarning = false;
        }
      });
    }
  }

  Future<void> _saveTile1() async {
    if (_savingTile1) return;
    if (!_areMandatoryFieldsFilled) {
      setState(() => _showMandatoryWarning = true);
      return;
    }

    setState(() {
      _showMandatoryWarning = false;
      _savingTile1 = true;
    });

    final wasNew = widget.company == null;
    final res = await widget.appState.saveCompany(
      id: widget.company?.id,
      businessName: _nameCtrl.text.trim(),
      contactNumber: _phoneCtrl.text.trim(),
      gstNumber: _gstCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      pinCode: _pinCtrl.text.trim(),
      country: _selectedCountry!,
      logoBase64: _logoDirty ? _logoBase64 : null,
    );

    if (!mounted) return;
    setState(() {
      _savingTile1 = false;
      if (res.ok) _logoDirty = false;
    });

    if (res.ok) {
      _showSnack(
        wasNew
            ? 'Company created & synced to Google Drive!'
            : 'Company details updated & synced to Google Drive.',
      );
      if (wasNew) {
        widget.onCompanyCreated();
      }
    } else {
      _showSnack(res.error ?? 'Failed to save company details.', isError: true);
    }
  }

  Future<void> _saveTile2Roles() async {
    final company = widget.company;
    if (company == null || !widget.isMasterAdmin || _savingTile2) return;

    final entries = <StaffRoleEntry>[];
    for (int i = 0; i < 4; i++) {
      final email = _staffEmailCtrls[i].text.trim().toLowerCase();
      final role = (_staffRoles[i] ?? '').trim();
      if (email.isEmpty && role.isEmpty) continue;
      if (email.isEmpty || !email.contains('@')) {
        _showSnack(
          'Row ${i + 2}: Please enter a valid Email Id.',
          isError: true,
        );
        return;
      }
      if (role.isEmpty) {
        _showSnack(
          'Row ${i + 2}: Please select a Role for $email.',
          isError: true,
        );
        return;
      }
      entries.add(StaffRoleEntry(email: email, role: role));
    }

    setState(() => _savingTile2 = true);
    final res = await widget.appState.assignRoles(
      companyId: company.id,
      roles: entries,
    );
    if (!mounted) return;
    setState(() => _savingTile2 = false);

    if (res.ok) {
      _showSnack('Roles assigned & synced to Google Drive.');
    } else {
      _showSnack(res.error ?? 'Could not save roles.', isError: true);
    }
  }

  Future<void> _confirmAndDeleteCompany() async {
    final company = widget.company;
    if (company == null || !widget.isMasterAdmin || _deleting) return;

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppColors.danger),
            SizedBox(width: 10),
            Text(
              'Delete Company',
              style: TextStyle(
                color: AppColors.textDark,
                fontWeight: FontWeight.w700,
                fontSize: 17,
              ),
            ),
          ],
        ),
        content: const Text(
          'Are you sure to close this business?',
          style: TextStyle(
            fontSize: 15,
            color: AppColors.textDark,
            fontWeight: FontWeight.w500,
          ),
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: AppColors.white,
            ),
            child: const Text('Yes'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _deleting = true);
    final res = await widget.appState.deleteCompany(company.id);
    if (!mounted) return;
    setState(() => _deleting = false);

    if (res.ok) {
      _showSnack('Company deleted and removed from Google Drive.');
    } else {
      _showSnack(res.error ?? 'Could not delete company.', isError: true);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppColors.danger : AppColors.primaryTeal,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final company = widget.company;
    final showTile2 = company != null && widget.isMasterAdmin;
    final isWide =
        MediaQuery.of(context).size.width >= AppLayout.companyWideBreakpoint;

    final tile1 = _buildTile1Card();
    final tile2 = showTile2 ? _buildTile2Card(company) : null;

    if (isWide && tile2 != null) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 56, child: tile1),
          const SizedBox(width: 16),
          Expanded(flex: 44, child: tile2),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        tile1,
        if (tile2 != null) ...[
          const SizedBox(height: 16),
          tile2,
        ],
      ],
    );
  }

  Widget _buildTile1Card() {
    final company = widget.company;
    final isNew = company == null;
    final isBusinessNameEditable = isNew || widget.isMasterAdmin;
    final dialPrefix = dialCodeForCountry(_selectedCountry);

    Uint8List? logoBytes;
    if (_logoBase64.isNotEmpty) {
      try {
        logoBytes = base64Decode(_logoBase64);
      } catch (_) {}
    }

    final logoPanel = Container(
      padding: const EdgeInsets.all(12),
      decoration: AppDecorations.standardCard(
        radius: AppLayout.radiusMd,
        color: AppColors.backgroundCream,
        borderWidth: 1.0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: AppDecorations.accentCard(
              radius: AppLayout.radiusMd,
              borderWidth: 1.5,
            ),
            clipBehavior: Clip.antiAlias,
            child: logoBytes != null
                ? Image.memory(logoBytes, fit: BoxFit.cover)
                : const Icon(
                    Icons.image_outlined,
                    color: AppColors.primaryTeal,
                    size: 30,
                  ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Company Logo',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'PNG or JPG only',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _pickLogo,
            icon: const Icon(Icons.upload_file_rounded, size: 15),
            label: const Text('Upload'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    final pinField = TextField(
      controller: _pinCtrl,
      keyboardType: TextInputType.number,
      maxLength: 6,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(6),
      ],
      decoration: const InputDecoration(
        labelText: 'Pin Code*',
        hintText: '6 digits',
        counterText: '',
      ),
    );

    final phoneField = TextField(
      controller: _phoneCtrl,
      keyboardType: TextInputType.number,
      maxLength: 10,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(10),
      ],
      decoration: InputDecoration(
        labelText: 'Business Contact Number*',
        hintText: '10 digits',
        counterText: '',
        prefixText: dialPrefix.isNotEmpty ? '$dialPrefix ' : null,
        prefixStyle: const TextStyle(
          color: AppColors.primaryTeal,
          fontWeight: FontWeight.w700,
          fontSize: 13.5,
        ),
      ),
    );

    final gstField = TextField(
      controller: _gstCtrl,
      textCapitalization: TextCapitalization.characters,
      decoration: const InputDecoration(
        labelText: 'GST Number',
        hintText: 'Optional GSTIN',
      ),
    );

    final countryField = InkWell(
      onTap: _openCountryPicker,
      borderRadius: BorderRadius.circular(AppLayout.radiusSm),
      child: InputDecorator(
        isEmpty: _selectedCountry == null,
        decoration: const InputDecoration(
          labelText: 'Country*',
          suffixIcon: Icon(
            Icons.arrow_drop_down_rounded,
            color: AppColors.primaryTeal,
          ),
        ),
        child: Text(
          _selectedCountry ?? '',
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textDark,
          ),
        ),
      ),
    );

    final rightAlignedFields = Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Flexible(
              flex: 4,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 145),
                child: pinField,
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              flex: 6,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 220),
                child: phoneField,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Expanded(flex: 5, child: gstField),
            const SizedBox(width: 12),
            Expanded(flex: 5, child: countryField),
          ],
        ),
      ],
    );

    return Container(
      decoration: AppDecorations.accentCard(
        radius: AppLayout.radiusCardLg,
        borderWidth: 1.6,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Tile 1 Header — strictly active company name only (Prompt 1b & 1d)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: AppDecorations.bannerHeader(
              topRadius: AppLayout.radiusCard,
              borderWidth: 1.8,
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.store_mall_directory_rounded,
                  color: AppColors.softGold,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    company != null ? company.businessName : 'New Company',
                    style: const TextStyle(
                      color: AppColors.backgroundCream,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          // Tile 1 Form Body (Prompt 1f)
          Padding(
            padding: AppLayout.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _nameCtrl,
                  enabled: isBusinessNameEditable,
                  decoration: InputDecoration(
                    labelText: 'Business Name*',
                    hintText: 'Enter clinic or business name',
                    suffixIcon: isBusinessNameEditable
                        ? null
                        : const Tooltip(
                            message:
                                'Locked — only the Constant Admin can edit Business Name',
                            child: Icon(
                              Icons.lock_outline_rounded,
                              size: 18,
                              color: AppColors.mutedGold,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 12),

                // Business Address immediately after Business Name
                TextField(
                  controller: _addressCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Business Address*',
                    hintText: 'Street, locality, city, state',
                  ),
                ),
                const SizedBox(height: 14),

                // Left Logo Box + Right-aligned (Pin Code & Phone) + (GST & Country)
                LayoutBuilder(
                  builder: (context, constraints) {
                    final sideBySide = constraints.maxWidth >= 520;
                    if (sideBySide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(width: 148, child: logoPanel),
                          const SizedBox(width: 16),
                          Expanded(child: rightAlignedFields),
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        rightAlignedFields,
                        const SizedBox(height: 14),
                        logoPanel,
                      ],
                    );
                  },
                ),

                const SizedBox(height: 16),

                // Bottom Action Buttons
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _savingTile1 ? null : _saveTile1,
                      icon: const Icon(Icons.save_outlined, size: 18),
                      label: const Text('Update Company Details'),
                    ),
                    if (!isNew && widget.isMasterAdmin)
                      OutlinedButton.icon(
                        onPressed: _deleting ? null : _confirmAndDeleteCompany,
                        icon: const Icon(
                          Icons.delete_forever_outlined,
                          size: 18,
                          color: AppColors.danger,
                        ),
                        label: const Text(
                          'Delete Company',
                          style: TextStyle(color: AppColors.danger),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.danger),
                        ),
                      ),
                  ],
                ),

                // Mandatory Field Warning Underneath (Prompt 3)
                if (_showMandatoryWarning) ...[
                  const SizedBox(height: 10),
                  const Row(
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        size: 16,
                        color: AppColors.danger,
                      ),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Please complete all mandatory fields before updating Business',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.danger,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTile2Card(CompanyModel company) {
    return Container(
      decoration: AppDecorations.accentCard(
        radius: AppLayout.radiusCardLg,
        borderWidth: 1.4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Tile 2 Header — strictly "Assign Role in <company_name>" (Prompt 1c)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: AppDecorations.bannerHeader(
              topRadius: AppLayout.radiusCard,
              borderWidth: 1.8,
              color: AppColors.deepTeal,
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.admin_panel_settings_outlined,
                  color: AppColors.mutedGold,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Assign Role in ${company.businessName}',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.backgroundCream,
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: AppLayout.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Prompt 1i exact subtitle
                const Text(
                  'Only emails listed below can handle the roles of this Company when logged in',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textMuted,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),

                // Row 1: Pre-filled & Disabled Constant Admin
                _buildRoleRow(
                  emailField: TextFormField(
                    initialValue: company.adminEmail.isNotEmpty
                        ? company.adminEmail
                        : widget.appState.userEmail,
                    enabled: false,
                    decoration: const InputDecoration(
                      labelText: 'Email Id. 1 (Admin)',
                      suffixIcon: Icon(
                        Icons.verified_user_rounded,
                        size: 16,
                        color: AppColors.mutedGold,
                      ),
                    ),
                  ),
                  roleField: TextFormField(
                    initialValue: 'Admin',
                    enabled: false,
                    decoration: const InputDecoration(
                      labelText: 'Role',
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Rows 2-5: Up to 4 staff emails + Role dropdown (Prompt 1h)
                for (int i = 0; i < 4; i++) ...[
                  _buildRoleRow(
                    emailField: TextField(
                      controller: _staffEmailCtrls[i],
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: 'Email Id. ${i + 2}',
                        hintText: 'staff@example.com',
                      ),
                    ),
                    roleField: InputDecorator(
                      isEmpty: _staffRoles[i] == null,
                      decoration: const InputDecoration(
                        labelText: 'Role',
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _staffRoles[i],
                          isExpanded: true,
                          dropdownColor: AppColors.backgroundCream,
                          hint: const Text(
                            'Role',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textMuted,
                            ),
                          ),
                          items: kStaffRoles
                              .map(
                                (role) => DropdownMenuItem<String>(
                                  value: role,
                                  child: Text(
                                    role,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            setState(() => _staffRoles[i] = val);
                          },
                        ),
                      ),
                    ),
                  ),
                  if (i < 3) const SizedBox(height: 10),
                ],

                const SizedBox(height: 18),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton.icon(
                    onPressed: _savingTile2 ? null : _saveTile2Roles,
                    icon: const Icon(Icons.group_add_outlined, size: 18),
                    label: const Text('Assign Role'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleRow({
    required Widget emailField,
    required Widget roleField,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 6, child: emailField),
        const SizedBox(width: 10),
        Expanded(flex: 4, child: roleField),
      ],
    );
  }
}

/// Type-to-filter alphabetical Country Selector Dialog (Prompt 1g)
class _SearchableCountryDialog extends StatefulWidget {
  final String? selectedCountry;

  const _SearchableCountryDialog({this.selectedCountry});

  @override
  State<_SearchableCountryDialog> createState() =>
      _SearchableCountryDialogState();
}

class _SearchableCountryDialogState extends State<_SearchableCountryDialog> {
  final TextEditingController _searchCtrl = TextEditingController();
  List<String> _filtered = kAllCountries;

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(_filterCountries);
  }

  void _filterCountries() {
    final query = _searchCtrl.text.trim().toLowerCase();
    if (query.isEmpty) {
      setState(() => _filtered = kAllCountries);
      return;
    }

    final startsWithMatches = <String>[];
    final containsMatches = <String>[];
    for (final country in kAllCountries) {
      final lower = country.toLowerCase();
      if (lower.startsWith(query)) {
        startsWithMatches.add(country);
      } else if (lower.contains(query)) {
        containsMatches.add(country);
      }
    }

    setState(() {
      _filtered = [...startsWithMatches, ...containsMatches];
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      titlePadding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
      contentPadding: const EdgeInsets.fromLTRB(18, 6, 18, 16),
      title: const Text(
        'Select Country',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: AppColors.primaryTeal,
        ),
      ),
      content: SizedBox(
        width: 360,
        height: 360,
        child: Column(
          children: [
            TextField(
              controller: _searchCtrl,
              autofocus: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) {
                if (_filtered.isNotEmpty) {
                  Navigator.of(context).pop(_filtered.first);
                }
              },
              decoration: const InputDecoration(
                hintText: 'Type country name (e.g. Ind)...',
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 19,
                  color: AppColors.primaryTeal,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _filtered.isEmpty
                  ? const Center(
                      child: Text(
                        'No matching country found',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textMuted,
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: _filtered.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (ctx, index) {
                        final country = _filtered[index];
                        final dial = dialCodeForCountry(country);
                        final isSelected = country == widget.selectedCountry;
                        return ListTile(
                          dense: true,
                          selected: isSelected,
                          selectedTileColor: AppColors.surfaceSage,
                          title: Text(
                            country,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: AppColors.textDark,
                            ),
                          ),
                          trailing: Text(
                            dial,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textMuted,
                            ),
                          ),
                          onTap: () => Navigator.of(context).pop(country),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
