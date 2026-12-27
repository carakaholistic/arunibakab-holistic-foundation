import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../data/countries.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

typedef _StringMenuItem = DropdownMenuItem<String>;

const List<String> kStaffRoles = [
  'Physician',
  'Manager',
  'Pharmacist',
  'Attendant',
];

const String kDefaultCountry = 'India';

class CompanyScreen extends StatefulWidget {
  final AppState appState;

  const CompanyScreen({super.key, required this.appState});

  @override
  State<CompanyScreen> createState() => _CompanyScreenState();
}

class _CompanyScreenState extends State<CompanyScreen> {
  bool _isCreatingNew = false;

  @override
  Widget build(BuildContext context) {
    final companies = widget.appState.companies;
    final isMasterAdmin = widget.appState.isMasterAdmin;
    final activeCompany = widget.appState.activeCompany;

    final bool showingBlankNew =
        isMasterAdmin && (_isCreatingNew || companies.isEmpty);

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktopFit =
            constraints.maxWidth >= 720 && constraints.maxHeight >= 340;

        if (!isDesktopFit) {
          return SingleChildScrollView(
            padding: AppLayout.pagePadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildCompanyTopBar(
                  companies: companies,
                  activeCompany: activeCompany,
                  isMasterAdmin: isMasterAdmin,
                  showingBlankNew: showingBlankNew,
                  scale: 1.0,
                ),
                const SizedBox(height: 16),
                _buildWorkspaceBody(
                  companies: companies,
                  activeCompany: activeCompany,
                  isMasterAdmin: isMasterAdmin,
                  showingBlankNew: showingBlankNew,
                  isDesktopFit: false,
                  scale: 1.0,
                ),
              ],
            ),
          );
        }

        final double hScale = (constraints.maxHeight / 540.0).clamp(0.56, 1.04);
        final double wScale = (constraints.maxWidth / 1060.0).clamp(0.60, 1.04);
        final double scale = hScale < wScale ? hScale : wScale;
        final double padH = (16.0 * scale).clamp(8.0, 18.0);
        final double padV = (12.0 * scale).clamp(6.0, 14.0);
        final double gap = (14.0 * scale).clamp(8.0, 16.0);

        return Padding(
          padding: EdgeInsets.fromLTRB(padH, padV, padH, padV),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildCompanyTopBar(
                companies: companies,
                activeCompany: activeCompany,
                isMasterAdmin: isMasterAdmin,
                showingBlankNew: showingBlankNew,
                scale: scale,
              ),
              SizedBox(height: gap),
              Expanded(
                child: LayoutBuilder(
                  builder: (ctx, bodyConstraints) {
                    final double maxBalancedHeight = 500.0;
                    final double cardHeight =
                        bodyConstraints.maxHeight > maxBalancedHeight
                            ? maxBalancedHeight
                            : bodyConstraints.maxHeight;

                    return Align(
                      alignment: Alignment.topCenter,
                      child: SizedBox(
                        height: cardHeight,
                        child: _buildWorkspaceBody(
                          companies: companies,
                          activeCompany: activeCompany,
                          isMasterAdmin: isMasterAdmin,
                          showingBlankNew: showingBlankNew,
                          isDesktopFit: true,
                          scale: scale,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWorkspaceBody({
    required List<CompanyModel> companies,
    required CompanyModel? activeCompany,
    required bool isMasterAdmin,
    required bool showingBlankNew,
    required bool isDesktopFit,
    required double scale,
  }) {
    if (!isMasterAdmin && companies.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(28),
        decoration: AppDecorations.standardCard(
          radius: AppLayout.radiusCard,
          borderWidth: 1.0,
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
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
      );
    }

    if (showingBlankNew) {
      return _CompanyPairSection(
        key: const ValueKey('company_new_draft'),
        appState: widget.appState,
        company: null,
        isMasterAdmin: true,
        isDesktopFit: isDesktopFit,
        scale: scale,
        onCompanyCreated: () {
          if (mounted) {
            setState(() => _isCreatingNew = false);
          }
        },
      );
    }

    if (activeCompany != null) {
      return _CompanyPairSection(
        key: ValueKey('company_${activeCompany.id}'),
        appState: widget.appState,
        company: activeCompany,
        isMasterAdmin: isMasterAdmin,
        isDesktopFit: isDesktopFit,
        scale: scale,
        onCompanyCreated: () {},
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildCompanyTopBar({
    required List<CompanyModel> companies,
    required CompanyModel? activeCompany,
    required bool isMasterAdmin,
    required bool showingBlankNew,
    required double scale,
  }) {
    final String? dropdownValue = showingBlankNew ? null : activeCompany?.id;
    final double fontSize = (13.5 * scale).clamp(10.5, 14.5);
    final double subFont = (12.5 * scale).clamp(10.0, 13.0);
    final double barPadH = (16.0 * scale).clamp(10.0, 18.0);
    final double barPadV = (10.0 * scale).clamp(6.0, 12.0);
    final double ddHeight = (38.0 * scale).clamp(30.0, 42.0);
    final double plusSize = (34.0 * scale).clamp(26.0, 36.0);

    final List<_StringMenuItem> items = [];
    for (final c in companies) {
      items.add(
        _StringMenuItem(
          value: c.id,
          child: Text(
            c.businessName,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textDark,
              fontWeight: FontWeight.w700,
              fontSize: fontSize,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: barPadH, vertical: barPadV),
      decoration: AppDecorations.accentCard(),
      child: Row(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: (170.0 * scale).clamp(130.0, 220.0),
              maxWidth: (280.0 * scale).clamp(190.0, 320.0),
            ),
            child: Container(
              height: ddHeight,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.center,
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
                  isDense: true,
                  dropdownColor: AppColors.backgroundCream,
                  hint: const Text(''),
                  icon: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: (20.0 * scale).clamp(16.0, 22.0),
                    color: AppColors.primaryTeal,
                  ),
                  items: items,
                  onChanged: (val) {
                    if (val == null) return;
                    setState(() => _isCreatingNew = false);
                    widget.appState.selectCompany(val);
                  },
                ),
              ),
            ),
          ),
          SizedBox(width: (14.0 * scale).clamp(8.0, 16.0)),
          Expanded(
            child: Text(
              'Each Company has its own secure Google Drive database',
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
              style: TextStyle(
                fontSize: subFont,
                fontWeight: FontWeight.w500,
                color: AppColors.textMuted,
              ),
            ),
          ),
          if (isMasterAdmin) ...[
            SizedBox(width: (10.0 * scale).clamp(6.0, 12.0)),
            Tooltip(
              message: 'Add New Company',
              child: Material(
                color: AppColors.primaryTeal,
                shape: const CircleBorder(),
                elevation: 1,
                child: InkWell(
                  onTap: () => setState(() => _isCreatingNew = true),
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: plusSize,
                    height: plusSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.mutedGold,
                        width: 1.4,
                      ),
                    ),
                    child: Icon(
                      Icons.add_rounded,
                      size: (20.0 * scale).clamp(16.0, 22.0),
                      color: AppColors.backgroundCream,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CompanyPairSection extends StatefulWidget {
  final AppState appState;
  final CompanyModel? company;
  final bool isMasterAdmin;
  final bool isDesktopFit;
  final double scale;
  final VoidCallback onCompanyCreated;

  const _CompanyPairSection({
    super.key,
    required this.appState,
    required this.company,
    required this.isMasterAdmin,
    required this.isDesktopFit,
    required this.scale,
    required this.onCompanyCreated,
  });

  @override
  State<_CompanyPairSection> createState() => _CompanyPairSectionState();
}

class _CompanyPairSectionState extends State<_CompanyPairSection> {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  final ImagePicker _picker = ImagePicker();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _pinCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _gstCtrl;
  String _selectedCountry = kDefaultCountry;
  String _logoBase64 = '';
  bool _logoDirty = false;

  late final List<TextEditingController> _staffEmailCtrls;
  late final List<String?> _staffRoles;
  late final List<bool> _hadEmailText;

  bool _savingTile1 = false;
  bool _savingTile2 = false;
  bool _deleting = false;
  bool _showMandatoryWarning = false;
  bool _showEmailError = false;

  String _digitsOnlyMax(String input, int maxLen) {
    final digits = input.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length <= maxLen) return digits;
    return digits.substring(digits.length - maxLen);
  }

  String _alphanumericUpperMax(String input, int maxLen) {
    final cleaned = input.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toUpperCase();
    if (cleaned.length <= maxLen) return cleaned;
    return cleaned.substring(0, maxLen);
  }

  String _resolveCountry(String? raw) {
    if (raw != null && kAllCountries.contains(raw)) {
      return raw;
    }
    return kDefaultCountry;
  }

  bool _isEmailValidOrEmpty(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return true;
    return _emailRegex.hasMatch(trimmed);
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
    _emailCtrl = TextEditingController(text: c?.emailAddress ?? '');
    _gstCtrl = TextEditingController(
      text: c != null ? _alphanumericUpperMax(c.gstNumber, 15) : '',
    );
    _selectedCountry = _resolveCountry(c?.country);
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
    _emailCtrl.addListener(_onEmailChanged);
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
      _emailCtrl.text = updated.emailAddress;
      _gstCtrl.text = _alphanumericUpperMax(updated.gstNumber, 15);
      _selectedCountry = _resolveCountry(updated.country);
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

  void _onEmailChanged() {
    if (!mounted) return;
    if (_showEmailError && _isEmailValidOrEmpty(_emailCtrl.text)) {
      setState(() => _showEmailError = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _pinCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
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
        _selectedCountry.isNotEmpty;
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

    final bool missingMandatory = !_areMandatoryFieldsFilled;
    final bool invalidEmail = !_isEmailValidOrEmpty(_emailCtrl.text);

    if (missingMandatory || invalidEmail) {
      setState(() {
        _showMandatoryWarning = missingMandatory;
        _showEmailError = invalidEmail;
      });
      return;
    }

    setState(() {
      _showMandatoryWarning = false;
      _showEmailError = false;
      _savingTile1 = true;
    });

    final wasNew = widget.company == null;
    final res = await widget.appState.saveCompany(
      id: widget.company?.id,
      businessName: _nameCtrl.text.trim(),
      contactNumber: _phoneCtrl.text.trim(),
      gstNumber: _gstCtrl.text.trim().toUpperCase(),
      emailAddress: _emailCtrl.text.trim().toLowerCase(),
      address: _addressCtrl.text.trim(),
      pinCode: _pinCtrl.text.trim(),
      country: _selectedCountry,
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
      if (email.isEmpty || !_emailRegex.hasMatch(email)) {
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

  InputDecoration _scaledDecoration({
    required String labelText,
    String? hintText,
    String? prefixText,
    Widget? suffixIcon,
    bool alwaysFloat = true,
    bool isError = false,
    bool isDropdown = false,
    required double scale,
  }) {
    final double padH = (12.0 * scale).clamp(8.0, 14.0);
    final double basePadV = (12.0 * scale).clamp(6.0, 13.5);
    final double padV =
        isDropdown ? (basePadV - 1.5).clamp(4.5, 12.0) : basePadV;
    final double labelFont = (12.5 * scale).clamp(9.5, 13.0);
    final double hintFont = (12.5 * scale).clamp(9.5, 13.0);

    final borderSide = BorderSide(
      color: isError ? AppColors.danger : AppColors.cardBorder,
      width: isError ? 1.4 : 1.0,
    );
    final focusedSide = BorderSide(
      color: isError ? AppColors.danger : AppColors.primaryTeal,
      width: 1.6,
    );

    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      counterText: '',
      isDense: true,
      floatingLabelBehavior: alwaysFloat
          ? FloatingLabelBehavior.always
          : FloatingLabelBehavior.auto,
      prefixText: prefixText,
      prefixStyle: TextStyle(
        color: AppColors.primaryTeal,
        fontWeight: FontWeight.w700,
        fontSize: (13.0 * scale).clamp(10.0, 13.5),
      ),
      suffixIcon: suffixIcon,
      suffixIconConstraints: BoxConstraints(
        minWidth: (32.0 * scale).clamp(24.0, 36.0),
        maxHeight: (22.0 * scale).clamp(18.0, 24.0),
      ),
      labelStyle: TextStyle(
        color: isError ? AppColors.danger : AppColors.textMuted,
        fontSize: labelFont,
        fontWeight: FontWeight.w600,
      ),
      floatingLabelStyle: TextStyle(
        color: isError ? AppColors.danger : AppColors.textMuted,
        fontSize: labelFont,
        fontWeight: FontWeight.w600,
      ),
      hintStyle: TextStyle(
        color: AppColors.textMuted.withValues(alpha: 0.6),
        fontSize: hintFont,
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: padH, vertical: padV),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppLayout.radiusSm),
        borderSide: borderSide,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppLayout.radiusSm),
        borderSide: focusedSide,
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppLayout.radiusSm),
        borderSide: const BorderSide(color: AppColors.surfaceSage),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final company = widget.company;
    final showTile2 = company != null && widget.isMasterAdmin;
    final double scale = widget.scale;
    final double gap = (16.0 * scale).clamp(10.0, 16.0);

    final tile1 = _buildTile1Card(scale: scale);
    final tile2 = showTile2 ? _buildTile2Card(company, scale: scale) : null;

    if (widget.isDesktopFit && tile2 != null) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 56, child: tile1),
          SizedBox(width: gap),
          Expanded(flex: 44, child: tile2),
        ],
      );
    }

    if (widget.isDesktopFit) {
      return tile1;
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

  Widget _buildTile1Card({required double scale}) {
    final company = widget.company;
    final isNew = company == null;
    final isBusinessNameEditable = isNew || widget.isMasterAdmin;
    final dialPrefix = dialCodeForCountry(_selectedCountry);

    final double headerPadH = (16.0 * scale).clamp(10.0, 16.0);
    final double headerPadV = (11.0 * scale).clamp(7.0, 12.0);
    final double headerFont = (14.5 * scale).clamp(11.5, 15.0);
    final double bodyPad = (18.0 * scale).clamp(10.0, 20.0);
    final double subRowGap = (14.0 * scale).clamp(8.0, 16.0);
    final double colGap = (12.0 * scale).clamp(7.0, 14.0);
    final double inputFont = (13.5 * scale).clamp(10.5, 14.0);
    final double btnFont = (13.0 * scale).clamp(10.5, 14.0);
    final double btnHeight = (40.0 * scale).clamp(30.0, 42.0);
    final double btnPadH = (18.0 * scale).clamp(12.0, 20.0);
    final double logoBoxSize = (64.0 * scale).clamp(40.0, 68.0);
    final double logoColWidth = (148.0 * scale).clamp(104.0, 156.0);

    Uint8List? logoBytes;
    if (_logoBase64.isNotEmpty) {
      try {
        logoBytes = base64Decode(_logoBase64);
      } catch (_) {}
    }

    final logoPanel = Container(
      padding: EdgeInsets.all((12.0 * scale).clamp(6.0, 14.0)),
      decoration: AppDecorations.standardCard(
        radius: AppLayout.radiusMd,
        color: AppColors.backgroundCream,
        borderWidth: 1.0,
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: logoBoxSize,
                height: logoBoxSize,
                decoration: AppDecorations.accentCard(
                  radius: AppLayout.radiusMd,
                  borderWidth: 1.5,
                ),
                clipBehavior: Clip.antiAlias,
                child: logoBytes != null
                    ? Image.memory(logoBytes, fit: BoxFit.cover)
                    : Icon(
                        Icons.image_outlined,
                        color: AppColors.primaryTeal,
                        size: (28.0 * scale).clamp(18.0, 30.0),
                      ),
              ),
              SizedBox(height: (8.0 * scale).clamp(4.0, 10.0)),
              Text(
                'Company Logo',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: (12.5 * scale).clamp(10.0, 13.0),
                  color: AppColors.textDark,
                ),
              ),
              SizedBox(height: (2.0 * scale).clamp(1.0, 3.0)),
              Text(
                'PNG or JPG only',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: (11.0 * scale).clamp(9.0, 11.5),
                  color: AppColors.textMuted,
                ),
              ),
              SizedBox(height: (10.0 * scale).clamp(5.0, 12.0)),
              SizedBox(
                height: (34.0 * scale).clamp(26.0, 36.0),
                child: OutlinedButton.icon(
                  onPressed: _pickLogo,
                  icon: Icon(
                    Icons.upload_file_rounded,
                    size: (15.0 * scale).clamp(12.0, 16.0),
                  ),
                  label: const Text('Upload'),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(
                      horizontal: (14.0 * scale).clamp(10.0, 16.0),
                      vertical: 0,
                    ),
                    minimumSize: Size(0, (34.0 * scale).clamp(26.0, 36.0)),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    textStyle: TextStyle(
                      fontSize: (12.0 * scale).clamp(10.0, 12.5),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final pinField = TextField(
      controller: _pinCtrl,
      keyboardType: TextInputType.number,
      maxLength: 6,
      style: TextStyle(fontSize: inputFont, color: AppColors.textDark),
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(6),
      ],
      decoration: _scaledDecoration(
        labelText: 'Pin Code*',
        hintText: '6 digits',
        scale: scale,
      ),
    );

    final phoneField = TextField(
      controller: _phoneCtrl,
      keyboardType: TextInputType.number,
      maxLength: 10,
      style: TextStyle(fontSize: inputFont, color: AppColors.textDark),
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(10),
      ],
      decoration: _scaledDecoration(
        labelText: 'Business Contact Number*',
        hintText: '10 digits',
        prefixText: dialPrefix.isNotEmpty ? '$dialPrefix ' : null,
        scale: scale,
      ),
    );

    final countryField = InkWell(
      onTap: _openCountryPicker,
      borderRadius: BorderRadius.circular(AppLayout.radiusSm),
      child: InputDecorator(
        isEmpty: false,
        decoration: _scaledDecoration(
          labelText: 'Country*',
          scale: scale,
          suffixIcon: Icon(
            Icons.arrow_drop_down_rounded,
            size: (20.0 * scale).clamp(16.0, 22.0),
            color: AppColors.primaryTeal,
          ),
        ),
        child: Text(
          _selectedCountry,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: inputFont,
            color: AppColors.textDark,
          ),
        ),
      ),
    );

    final emailField = TextField(
      controller: _emailCtrl,
      keyboardType: TextInputType.emailAddress,
      style: TextStyle(fontSize: inputFont, color: AppColors.textDark),
      decoration: _scaledDecoration(
        labelText: 'Email Address',
        hintText: 'clinic@example.com',
        isError: _showEmailError,
        scale: scale,
      ),
    );

    final gstField = TextField(
      controller: _gstCtrl,
      maxLength: 15,
      textCapitalization: TextCapitalization.characters,
      style: TextStyle(fontSize: inputFont, color: AppColors.textDark),
      inputFormatters: [
        _AlphanumericUpperFormatter(maxLength: 15),
      ],
      decoration: _scaledDecoration(
        labelText: 'GST Number',
        hintText: '15-character alphanumeric (optional)',
        scale: scale,
      ),
    );

    final rightFieldsBlock = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(flex: 4, child: pinField),
            SizedBox(width: colGap),
            Expanded(flex: 6, child: phoneField),
          ],
        ),
        SizedBox(height: subRowGap),
        Row(
          children: [
            Expanded(flex: 4, child: countryField),
            SizedBox(width: colGap),
            Expanded(flex: 6, child: emailField),
          ],
        ),
        SizedBox(height: subRowGap),
        gstField,
      ],
    );

    final String? validationErrorText = _showMandatoryWarning
        ? 'Please complete all mandatory fields before updating Business'
        : (_showEmailError ? 'Please enter a valid Email Address' : null);

    final bottomActionSection = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          children: [
            SizedBox(
              height: btnHeight,
              child: ElevatedButton.icon(
                onPressed: _savingTile1 ? null : _saveTile1,
                icon: Icon(
                  Icons.save_outlined,
                  size: (17.0 * scale).clamp(14.0, 18.0),
                ),
                label: Text(
                  'Update Company Details',
                  style: TextStyle(fontSize: btnFont),
                ),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    horizontal: btnPadH,
                    vertical: 0,
                  ),
                  minimumSize: Size(0, btnHeight),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ),
            if (!isNew && widget.isMasterAdmin)
              SizedBox(
                height: btnHeight,
                child: OutlinedButton.icon(
                  onPressed: _deleting ? null : _confirmAndDeleteCompany,
                  icon: Icon(
                    Icons.delete_forever_outlined,
                    size: (17.0 * scale).clamp(14.0, 18.0),
                    color: AppColors.danger,
                  ),
                  label: Text(
                    'Delete Company',
                    style: TextStyle(
                      color: AppColors.danger,
                      fontSize: btnFont,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.danger),
                    padding: EdgeInsets.symmetric(
                      horizontal: btnPadH,
                      vertical: 0,
                    ),
                    minimumSize: Size(0, btnHeight),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ),
          ],
        ),
        if (validationErrorText != null) ...[
          SizedBox(height: (6.0 * scale).clamp(4.0, 8.0)),
          Row(
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: (15.0 * scale).clamp(12.0, 16.0),
                color: AppColors.danger,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  validationErrorText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: (12.0 * scale).clamp(9.5, 12.5),
                    fontWeight: FontWeight.w600,
                    color: AppColors.danger,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );

    final middleSection = LayoutBuilder(
      builder: (context, constraints) {
        final sideBySide = constraints.maxWidth >= 460;
        if (sideBySide) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(width: logoColWidth, child: logoPanel),
                SizedBox(width: (14.0 * scale).clamp(8.0, 16.0)),
                Expanded(child: rightFieldsBlock),
              ],
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            rightFieldsBlock,
            const SizedBox(height: 14),
            logoPanel,
          ],
        );
      },
    );

    final businessNameField = TextField(
      controller: _nameCtrl,
      enabled: isBusinessNameEditable,
      style: TextStyle(fontSize: inputFont, color: AppColors.textDark),
      decoration: _scaledDecoration(
        labelText: 'Business Name*',
        hintText: 'Enter clinic or business name',
        scale: scale,
        suffixIcon: isBusinessNameEditable
            ? null
            : Tooltip(
                message:
                    'Locked — only the Constant Admin can edit Business Name',
                child: Icon(
                  Icons.lock_outline_rounded,
                  size: (17.0 * scale).clamp(14.0, 18.0),
                  color: AppColors.mutedGold,
                ),
              ),
      ),
    );

    final businessAddressField = TextField(
      controller: _addressCtrl,
      maxLines: scale < 0.80 ? 1 : 2,
      style: TextStyle(fontSize: inputFont, color: AppColors.textDark),
      decoration: _scaledDecoration(
        labelText: 'Business Address*',
        hintText: 'Street, locality, city, state',
        scale: scale,
      ),
    );

    final formBody = widget.isDesktopFit
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              businessNameField,
              businessAddressField,
              middleSection,
              bottomActionSection,
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              businessNameField,
              SizedBox(height: subRowGap),
              businessAddressField,
              SizedBox(height: subRowGap),
              middleSection,
              SizedBox(height: subRowGap + 6),
              bottomActionSection,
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
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: headerPadH,
              vertical: headerPadV,
            ),
            decoration: AppDecorations.bannerHeader(
              topRadius: AppLayout.radiusCard,
              borderWidth: 1.8,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.store_mall_directory_rounded,
                  color: AppColors.softGold,
                  size: (19.0 * scale).clamp(15.0, 20.0),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    company != null ? company.businessName : 'New Company',
                    style: TextStyle(
                      color: AppColors.backgroundCream,
                      fontWeight: FontWeight.w700,
                      fontSize: headerFont,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          if (widget.isDesktopFit)
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(bodyPad),
                child: formBody,
              ),
            )
          else
            Padding(
              padding: EdgeInsets.all(bodyPad),
              child: formBody,
            ),
        ],
      ),
    );
  }

  Widget _buildTile2Card(CompanyModel company, {required double scale}) {
    final double headerPadH = (16.0 * scale).clamp(10.0, 16.0);
    final double headerPadV = (11.0 * scale).clamp(7.0, 12.0);
    final double headerFont = (14.5 * scale).clamp(11.5, 15.0);
    final double bodyPad = (18.0 * scale).clamp(10.0, 20.0);
    final double mobileRowGap = (12.0 * scale).clamp(8.0, 14.0);
    final double colGap = (10.0 * scale).clamp(7.0, 12.0);
    final double inputFont = (13.0 * scale).clamp(10.0, 13.5);
    final double btnFont = (13.0 * scale).clamp(10.5, 14.0);
    final double btnHeight = (40.0 * scale).clamp(30.0, 42.0);
    final double btnPadH = (18.0 * scale).clamp(12.0, 20.0);

    final subtitleWidget = Text(
      'Only emails listed below can handle the roles of this Company when logged in',
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: (12.5 * scale).clamp(9.5, 13.0),
        color: AppColors.textMuted,
        height: 1.35,
      ),
    );

    final adminRow = _buildRoleRow(
      colGap: colGap,
      emailField: TextFormField(
        initialValue: company.adminEmail.isNotEmpty
            ? company.adminEmail
            : widget.appState.userEmail,
        enabled: false,
        style: TextStyle(fontSize: inputFont, color: AppColors.textMuted),
        decoration: _scaledDecoration(
          labelText: 'Email Id. 1 (Admin)',
          scale: scale,
          suffixIcon: Icon(
            Icons.verified_user_rounded,
            size: (15.0 * scale).clamp(13.0, 16.0),
            color: AppColors.mutedGold,
          ),
        ),
      ),
      roleField: TextFormField(
        initialValue: 'Admin',
        enabled: false,
        style: TextStyle(fontSize: inputFont, color: AppColors.textMuted),
        decoration: _scaledDecoration(
          labelText: 'Role',
          scale: scale,
        ),
      ),
    );

    final List<Widget> staffRows = [];
    for (int i = 0; i < 4; i++) {
      staffRows.add(
        _buildRoleRow(
          colGap: colGap,
          emailField: TextField(
            controller: _staffEmailCtrls[i],
            keyboardType: TextInputType.emailAddress,
            style: TextStyle(fontSize: inputFont, color: AppColors.textDark),
            decoration: _scaledDecoration(
              labelText: 'Email Id. ${i + 2}',
              hintText: 'staff@example.com',
              alwaysFloat: false,
              scale: scale,
            ),
          ),
          roleField: InputDecorator(
            isEmpty: _staffRoles[i] == null,
            decoration: _scaledDecoration(
              labelText: 'Role',
              alwaysFloat: false,
              isDropdown: true,
              scale: scale,
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _staffRoles[i],
                isExpanded: true,
                isDense: true,
                dropdownColor: AppColors.backgroundCream,
                icon: Icon(
                  Icons.arrow_drop_down_rounded,
                  size: (19.0 * scale).clamp(15.0, 21.0),
                  color: AppColors.primaryTeal,
                ),
                items: kStaffRoles
                    .map(
                      (role) => _StringMenuItem(
                        value: role,
                        child: Text(
                          role,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: inputFont,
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
      );
    }

    final assignButtonRow = Align(
      alignment: Alignment.centerRight,
      child: SizedBox(
        height: btnHeight,
        child: ElevatedButton.icon(
          onPressed: _savingTile2 ? null : _saveTile2Roles,
          icon: Icon(
            Icons.group_add_outlined,
            size: (17.0 * scale).clamp(14.0, 18.0),
          ),
          label: Text('Assign Role', style: TextStyle(fontSize: btnFont)),
          style: ElevatedButton.styleFrom(
            padding: EdgeInsets.symmetric(
              horizontal: btnPadH,
              vertical: 0,
            ),
            minimumSize: Size(0, btnHeight),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
      ),
    );

    final tile2Body = widget.isDesktopFit
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              subtitleWidget,
              adminRow,
              ...staffRows,
              assignButtonRow,
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              subtitleWidget,
              SizedBox(height: mobileRowGap),
              adminRow,
              for (final row in staffRows) ...[
                SizedBox(height: mobileRowGap),
                row,
              ],
              SizedBox(height: mobileRowGap + 6),
              assignButtonRow,
            ],
          );

    return Container(
      decoration: AppDecorations.accentCard(
        radius: AppLayout.radiusCardLg,
        borderWidth: 1.4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: headerPadH,
              vertical: headerPadV,
            ),
            decoration: AppDecorations.bannerHeader(
              topRadius: AppLayout.radiusCard,
              borderWidth: 1.8,
              color: AppColors.deepTeal,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.admin_panel_settings_outlined,
                  color: AppColors.mutedGold,
                  size: (19.0 * scale).clamp(15.0, 20.0),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Assign Role in ${company.businessName}',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.backgroundCream,
                      fontWeight: FontWeight.w700,
                      fontSize: headerFont,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (widget.isDesktopFit)
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(bodyPad),
                child: tile2Body,
              ),
            )
          else
            Padding(
              padding: EdgeInsets.all(bodyPad),
              child: tile2Body,
            ),
        ],
      ),
    );
  }

  Widget _buildRoleRow({
    required double colGap,
    required Widget emailField,
    required Widget roleField,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(flex: 6, child: emailField),
        SizedBox(width: colGap),
        Expanded(flex: 4, child: roleField),
      ],
    );
  }
}

class _AlphanumericUpperFormatter extends TextInputFormatter {
  final int maxLength;

  const _AlphanumericUpperFormatter({required this.maxLength});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final cleaned =
        newValue.text.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toUpperCase();
    final truncated =
        cleaned.length > maxLength ? cleaned.substring(0, maxLength) : cleaned;
    return TextEditingValue(
      text: truncated,
      selection: TextSelection.collapsed(offset: truncated.length),
    );
  }
}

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
