import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../data/countries.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class CompanyScreen extends StatefulWidget {
  final AppState appState;

  const CompanyScreen({super.key, required this.appState});

  @override
  State<CompanyScreen> createState() => _CompanyScreenState();
}

class _CompanyScreenState extends State<CompanyScreen> {
  // Tracks extra blank company creation cards spawned via the Admin '+' button
  final List<int> _draftKeys = [];
  int _nextDraftKey = 1;

  void _spawnNewCompanyTile() {
    setState(() {
      _draftKeys.add(_nextDraftKey++);
    });
  }

  void _removeDraftTile(int key) {
    setState(() {
      _draftKeys.remove(key);
    });
  }

  @override
  Widget build(BuildContext context) {
    final companies = widget.appState.companies;
    final isMasterAdmin = widget.appState.isMasterAdmin;
    final activeId = widget.appState.activeCompany?.id;

    // If Admin has no company yet, automatically show one creation Tile 1
    final showInitialEmptyDraft =
        isMasterAdmin && companies.isEmpty && _draftKeys.isEmpty;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Row with Admin-Only '+' Add Company Button over top of Tile 1
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.surfaceSage,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.mutedGold, width: 1.2),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.business_rounded,
                  color: AppColors.primaryTeal,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Company Details',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      Text(
                        isMasterAdmin
                            ? 'Constant Admin Mode • Each company has its own isolated Google Drive database.'
                            : 'Authorized Staff View • Business Name is locked; other business fields can be updated.',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                // STRICT RULE: '+' button is visible ONLY to Constant Admin
                if (isMasterAdmin)
                  Tooltip(
                    message: 'Add Another Company',
                    child: ElevatedButton.icon(
                      onPressed: _spawnNewCompanyTile,
                      icon: const Icon(Icons.add_rounded, size: 20),
                      label: const Text('New Company'),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          if (!isMasterAdmin && companies.isEmpty)
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AppColors.surfaceSage,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.cardBorder),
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
                    'Please contact the ARUNIBAKAB Admin to assign your email to a Company.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),

          // Existing Registered Companies
          for (int i = 0; i < companies.length; i++) ...[
            _CompanyPairSection(
              key: ValueKey('company_${companies[i].id}'),
              appState: widget.appState,
              company: companies[i],
              indexLabel: 'Company ${i + 1}',
              isActive: companies[i].id == activeId,
              isMasterAdmin: isMasterAdmin,
              onAddAnother: isMasterAdmin ? _spawnNewCompanyTile : null,
            ),
            const SizedBox(height: 22),
          ],

          // Initial Empty Creation Tile 1 for Admin if 0 companies exist
          if (showInitialEmptyDraft) ...[
            _CompanyPairSection(
              key: const ValueKey('company_initial_draft'),
              appState: widget.appState,
              company: null,
              indexLabel: 'Register New Company',
              isActive: false,
              isMasterAdmin: true,
              onAddAnother: _spawnNewCompanyTile,
            ),
            const SizedBox(height: 22),
          ],

          // Additional Draft Creation Tiles spawned by clicking '+'
          for (final draftKey in _draftKeys) ...[
            _CompanyPairSection(
              key: ValueKey('company_draft_$draftKey'),
              appState: widget.appState,
              company: null,
              indexLabel: 'New Company Draft',
              isActive: false,
              isMasterAdmin: true,
              onAddAnother: _spawnNewCompanyTile,
              onDismissDraft: () => _removeDraftTile(draftKey),
            ),
            const SizedBox(height: 22),
          ],
        ],
      ),
    );
  }
}

class _CompanyPairSection extends StatefulWidget {
  final AppState appState;
  final CompanyModel? company;
  final String indexLabel;
  final bool isActive;
  final bool isMasterAdmin;
  final VoidCallback? onAddAnother;
  final VoidCallback? onDismissDraft;

  const _CompanyPairSection({
    super.key,
    required this.appState,
    required this.company,
    required this.indexLabel,
    required this.isActive,
    required this.isMasterAdmin,
    this.onAddAnother,
    this.onDismissDraft,
  });

  @override
  State<_CompanyPairSection> createState() => _CompanyPairSectionState();
}

class _CompanyPairSectionState extends State<_CompanyPairSection> {
  final ImagePicker _picker = ImagePicker();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _gstCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _pinCtrl;
  String? _selectedCountry;
  String _logoBase64 = '';
  bool _logoDirty = false;

  // Tile 2: 4 assignable staff rows (Row 1 is locked Admin email)
  late final List<TextEditingController> _staffEmailCtrls;
  late final List<TextEditingController> _staffRoleCtrls;

  bool _savingTile1 = false;
  bool _savingTile2 = false;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    final c = widget.company;
    _nameCtrl = TextEditingController(text: c?.businessName ?? '');
    _phoneCtrl = TextEditingController(text: c?.contactNumber ?? '');
    _gstCtrl = TextEditingController(text: c?.gstNumber ?? '');
    _addressCtrl = TextEditingController(text: c?.address ?? '');
    _pinCtrl = TextEditingController(text: c?.pinCode ?? '');
    _selectedCountry =
        (c != null && kAllCountries.contains(c.country)) ? c.country : null;
    _logoBase64 = c?.logoBase64 ?? '';

    _staffEmailCtrls = List.generate(4, (i) {
      final existing = (c != null && i < c.roles.length) ? c.roles[i].email : '';
      return TextEditingController(text: existing);
    });
    _staffRoleCtrls = List.generate(4, (i) {
      final existing = (c != null && i < c.roles.length) ? c.roles[i].role : '';
      return TextEditingController(text: existing);
    });

    for (final ctrl in [_nameCtrl, _phoneCtrl, _addressCtrl, _pinCtrl]) {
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
      _phoneCtrl.text = updated.contactNumber;
      _gstCtrl.text = updated.gstNumber;
      _addressCtrl.text = updated.address;
      _pinCtrl.text = updated.pinCode;
      _selectedCountry =
          kAllCountries.contains(updated.country) ? updated.country : null;
      if (!_logoDirty) {
        _logoBase64 = updated.logoBase64;
      }
      for (int i = 0; i < 4; i++) {
        _staffEmailCtrls[i].text =
            i < updated.roles.length ? updated.roles[i].email : '';
        _staffRoleCtrls[i].text =
            i < updated.roles.length ? updated.roles[i].role : '';
      }
    }
  }

  void _onFormChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _gstCtrl.dispose();
    _addressCtrl.dispose();
    _pinCtrl.dispose();
    for (final c in _staffEmailCtrls) {
      c.dispose();
    }
    for (final c in _staffRoleCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _areMandatoryFieldsFilled {
    return _nameCtrl.text.trim().isNotEmpty &&
        _phoneCtrl.text.trim().isNotEmpty &&
        _addressCtrl.text.trim().isNotEmpty &&
        _pinCtrl.text.trim().isNotEmpty &&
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
        _showSnack('Logo image is too large. Please choose an image under 1.4 MB.',
            isError: true);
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

  Future<void> _saveTile1() async {
    if (!_areMandatoryFieldsFilled || _savingTile1) return;
    setState(() => _savingTile1 = true);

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
        widget.company == null
            ? 'Company created & synced to Google Drive!'
            : 'Company details updated & synced to Google Drive.',
      );
      if (widget.company == null && widget.onDismissDraft != null) {
        widget.onDismissDraft!();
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
      final role = _staffRoleCtrls[i].text.trim();
      if (email.isEmpty && role.isEmpty) continue;
      if (email.isEmpty || !email.contains('@')) {
        _showSnack('Row ${i + 2}: Please enter a valid Email Id.',
            isError: true);
        return;
      }
      if (role.isEmpty) {
        _showSnack('Row ${i + 2}: Please type a Role for $email.',
            isError: true);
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
    final isWide = MediaQuery.of(context).size.width >= 1060;

    final tile1 = _buildTile1Card();
    final tile2 = showTile2 ? _buildTile2Card(company) : null;

    if (isWide && tile2 != null) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 55, child: tile1),
          const SizedBox(width: 16),
          Expanded(flex: 45, child: tile2),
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
    // Business Name is disabled for all non-Admin roles once registered
    final isBusinessNameEditable = isNew || widget.isMasterAdmin;

    Uint8List? logoBytes;
    if (_logoBase64.isNotEmpty) {
      try {
        logoBytes = base64Decode(_logoBase64);
      } catch (_) {}
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceSage,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: widget.isActive ? AppColors.mutedGold : AppColors.cardBorder,
          width: widget.isActive ? 2 : 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Tile 1 Header with Admin-only '+' sign directly over the top of this tile
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: AppColors.primaryTeal,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              border: Border(
                bottom: BorderSide(color: AppColors.mutedGold, width: 1.8),
              ),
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
                    company != null
                        ? '${widget.indexLabel} — ${company.businessName}'
                        : widget.indexLabel,
                    style: const TextStyle(
                      color: AppColors.backgroundCream,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (company != null) ...[
                  if (widget.isActive)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.mutedGold,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text(
                        'Active Workspace',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepTeal,
                        ),
                      ),
                    )
                  else
                    TextButton(
                      onPressed: () =>
                          widget.appState.selectCompany(company.id),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.softGold,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      child: const Text('Switch to This'),
                    ),
                ],
                // '+' sign over the top of Tile 1 — strictly Admin only
                if (widget.isMasterAdmin && widget.onAddAnother != null) ...[
                  const SizedBox(width: 6),
                  Tooltip(
                    message: 'Create Another Company Below',
                    child: InkWell(
                      onTap: widget.onAddAnother,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: AppColors.mutedGold,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.backgroundCream,
                            width: 1.2,
                          ),
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          size: 20,
                          color: AppColors.deepTeal,
                        ),
                      ),
                    ),
                  ),
                ],
                if (isNew && widget.onDismissDraft != null) ...[
                  const SizedBox(width: 6),
                  IconButton(
                    tooltip: 'Close Draft',
                    onPressed: widget.onDismissDraft,
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.backgroundCream,
                      size: 20,
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Tile 1 Form Body
          Padding(
            padding: const EdgeInsets.all(18),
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

                LayoutBuilder(
                  builder: (context, constraints) {
                    final split = constraints.maxWidth >= 480;
                    final phoneField = TextField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Business Contact Number*',
                        hintText: '+91 98765 43210',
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
                    if (split) {
                      return Row(
                        children: [
                          Expanded(child: phoneField),
                          const SizedBox(width: 12),
                          Expanded(child: gstField),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        phoneField,
                        const SizedBox(height: 12),
                        gstField,
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: _addressCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Business Address*',
                    hintText: 'Street, locality, city, state',
                  ),
                ),
                const SizedBox(height: 12),

                LayoutBuilder(
                  builder: (context, constraints) {
                    final split = constraints.maxWidth >= 480;
                    final pinField = TextField(
                      controller: _pinCtrl,
                      keyboardType: TextInputType.text,
                      decoration: const InputDecoration(
                        labelText: 'Pin Code*',
                        hintText: 'Postal / ZIP code',
                      ),
                    );
                    // Selection-only scrollable dropdown of all countries on Earth
                    final countryDropdown = InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Country*',
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 4,
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedCountry,
                          isExpanded: true,
                          menuMaxHeight: 320,
                          dropdownColor: AppColors.backgroundCream,
                          hint: const Text('Select Country'),
                          items: kAllCountries
                              .map(
                                (country) => DropdownMenuItem<String>(
                                  value: country,
                                  child: Text(
                                    country,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            setState(() => _selectedCountry = val);
                          },
                        ),
                      ),
                    );

                    if (split) {
                      return Row(
                        children: [
                          Expanded(flex: 4, child: pinField),
                          const SizedBox(width: 12),
                          Expanded(flex: 6, child: countryDropdown),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        pinField,
                        const SizedBox(height: 12),
                        countryDropdown,
                      ],
                    );
                  },
                ),
                const SizedBox(height: 14),

                // Company Logo Upload Section (for individual registered Company)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundCream,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceSage,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.mutedGold,
                            width: 1.5,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: logoBytes != null
                            ? Image.memory(logoBytes, fit: BoxFit.cover)
                            : const Icon(
                                Icons.image_outlined,
                                color: AppColors.primaryTeal,
                                size: 28,
                              ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Company Logo',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                                color: AppColors.textDark,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'PNG or JPG (synced to Google Drive for invoices & prescriptions).',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: _pickLogo,
                        icon: const Icon(Icons.upload_file_rounded, size: 17),
                        label: Text(logoBytes != null ? 'Change' : 'Upload'),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),
                const Text(
                  '* Mandatory fields must be filled before clicking "Update Company Details".',
                  style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                ),
                const SizedBox(height: 16),

                // Bottom Action Buttons
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    ElevatedButton.icon(
                      onPressed:
                          (_areMandatoryFieldsFilled && !_savingTile1)
                              ? _saveTile1
                              : null,
                      icon: _savingTile1
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.backgroundCream,
                              ),
                            )
                          : const Icon(Icons.save_outlined, size: 18),
                      label: Text(
                        _savingTile1
                            ? 'Syncing to Drive...'
                            : 'Update Company Details',
                      ),
                    ),
                    // STRICT RULE: Delete Company visible ONLY to Constant Admin on saved companies
                    if (!isNew && widget.isMasterAdmin)
                      OutlinedButton.icon(
                        onPressed: _deleting ? null : _confirmAndDeleteCompany,
                        icon: const Icon(
                          Icons.delete_forever_outlined,
                          size: 18,
                          color: AppColors.danger,
                        ),
                        label: Text(
                          _deleting ? 'Deleting...' : 'Delete Company',
                          style: const TextStyle(color: AppColors.danger),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.danger),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTile2Card(CompanyModel company) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceSage,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.mutedGold, width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: AppColors.deepTeal,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              border: Border(
                bottom: BorderSide(color: AppColors.mutedGold, width: 1.8),
              ),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.admin_panel_settings_outlined,
                  color: AppColors.mutedGold,
                  size: 20,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Tile 2 — Assign Company Roles (Admin Only)',
                    style: TextStyle(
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
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Only emails listed below can view this Company when logging in. Up to 4 additional roles can be assigned alongside the Constant Admin.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textMuted,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),

                // Row 1: Pre-filled & Disabled Constant Admin
                _buildRoleRow(
                  slotNumber: 1,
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

                // Rows 2-5: Up to 4 staff emails + manual Role input
                for (int i = 0; i < 4; i++) ...[
                  _buildRoleRow(
                    slotNumber: i + 2,
                    emailField: TextField(
                      controller: _staffEmailCtrls[i],
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: 'Email Id. ${i + 2}',
                        hintText: 'staff@example.com',
                      ),
                    ),
                    roleField: TextField(
                      controller: _staffRoleCtrls[i],
                      decoration: const InputDecoration(
                        labelText: 'Role',
                        hintText: 'Manager, Doctor, Therapist...',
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
                    icon: _savingTile2
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.backgroundCream,
                            ),
                          )
                        : const Icon(Icons.group_add_outlined, size: 18),
                    label: Text(
                      _savingTile2 ? 'Saving Roles...' : 'Assign Role',
                    ),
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
    required int slotNumber,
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
