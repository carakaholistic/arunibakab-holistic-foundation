import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class HomeDashboard extends StatefulWidget {
  final AppState appState;

  const HomeDashboard({super.key, required this.appState});

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  static const List<String> _metricOptions = [
    'Total Sale',
    'Total Purchase',
    'Total Prescriptions',
    'Total Expenses',
    'Net Profit / Loss',
  ];

  static const List<String> _timeRanges = [
    'This Week',
    'This Month',
    'Last Month',
    'This Quarter',
    'This Year',
    'Last Year',
    'Custom',
  ];

  String _selectedMetric = 'Total Sale';
  String _selectedRange = 'This Month';
  DateTime _customFrom = DateTime.now().subtract(const Duration(days: 30));
  DateTime _customTo = DateTime.now();

  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openCustomRangeDialog() async {
    final result = await showDialog<DateTimeRange>(
      context: context,
      builder: (ctx) => _DualCalendarRangeDialog(
        initialFrom: _customFrom,
        initialTo: _customTo,
      ),
    );
    if (result != null && mounted) {
      setState(() {
        _customFrom = result.start;
        _customTo = result.end;
        _selectedRange = 'Custom';
      });
    }
  }

  String _shortDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]}';
  }

  List<String> _buildXAxisLabels() {
    final now = DateTime.now();
    switch (_selectedRange) {
      case 'This Week':
        final monday = now.subtract(Duration(days: now.weekday - 1));
        return List.generate(7, (i) => _shortDate(monday.add(Duration(days: i))));
      case 'This Month':
        final lastDay = DateTime(now.year, now.month + 1, 0).day;
        final pts = [1, 7, 13, 19, 25, lastDay];
        return pts.map((d) => _shortDate(DateTime(now.year, now.month, d))).toList();
      case 'Last Month':
        final firstPrev = DateTime(now.year, now.month - 1, 1);
        final lastDay = DateTime(firstPrev.year, firstPrev.month + 1, 0).day;
        final pts = [1, 7, 13, 19, 25, lastDay];
        return pts
            .map((d) => _shortDate(DateTime(firstPrev.year, firstPrev.month, d)))
            .toList();
      case 'This Quarter':
        final qStartMonth = ((now.month - 1) ~/ 3) * 3 + 1;
        const months = [
          'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
        ];
        return [
          '1 ${months[qStartMonth - 1]}',
          '15 ${months[qStartMonth - 1]}',
          '1 ${months[qStartMonth]}',
          '15 ${months[qStartMonth]}',
          '1 ${months[qStartMonth + 1]}',
          'End ${months[qStartMonth + 1]}',
        ];
      case 'This Year':
      case 'Last Year':
        return const ['Jan', 'Mar', 'May', 'Jul', 'Sep', 'Nov', 'Dec'];
      case 'Custom':
        final totalDays = _customTo.difference(_customFrom).inDays;
        if (totalDays <= 0) {
          return [_shortDate(_customFrom), _shortDate(_customTo)];
        }
        const segments = 5;
        return List.generate(segments + 1, (i) {
          final offset = (totalDays * i / segments).round();
          return _shortDate(_customFrom.add(Duration(days: offset)));
        });
      default:
        return const ['1', '7', '14', '21', '28', '31'];
    }
  }

  List<double> _currentSeriesValues(int count) {
    // Ready for Phase 2 live company database values per selected metric
    return List<double>.filled(count, 0.0);
  }

  Color _metricLineColor() {
    switch (_selectedMetric) {
      case 'Total Purchase':
        return AppColors.mutedGold;
      case 'Total Prescriptions':
        return AppColors.deepTeal;
      case 'Total Expenses':
        return AppColors.danger;
      default:
        return AppColors.primaryTeal;
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeCompany = widget.appState.activeCompany;
    final showFirstCompanyBanner =
        activeCompany == null && widget.appState.isMasterAdmin;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Laptop/Desktop fit-to-screen adaptive mode with zero scrolling (Prompt 4a)
        final bool isDesktopFit =
            constraints.maxWidth >= 600 && constraints.maxHeight >= 300;

        if (!isDesktopFit) {
          return SingleChildScrollView(
            padding: AppLayout.dashboardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildQuickActionRow(isDesktopFit: false, scale: 1.0),
                const SizedBox(height: 14),
                if (showFirstCompanyBanner) ...[
                  _buildFirstCompanyBanner(scale: 1.0),
                  const SizedBox(height: 14),
                ],
                _buildKpiPair(scale: 1.0, twoCol: constraints.maxWidth >= 480),
                const SizedBox(height: 14),
                SizedBox(
                  height: 310,
                  child: _buildMetricGraphCard(scale: 1.0),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 220,
                  child: _buildRightWidgetsColumn(scale: 1.0),
                ),
              ],
            ),
          );
        }

        // Dynamic zoom-adaptive scale factor based on both height and width
        final double hScale = (constraints.maxHeight / 660.0).clamp(0.56, 1.12);
        final double wScale = (constraints.maxWidth / 1040.0).clamp(0.62, 1.12);
        final double scale = hScale < wScale ? hScale : wScale;
        final double gap = (14.0 * scale).clamp(6.0, 16.0);
        final double padH = (16.0 * scale).clamp(8.0, 18.0);
        final double padV = (12.0 * scale).clamp(6.0, 14.0);

        return Padding(
          padding: EdgeInsets.fromLTRB(padH, padV, padH, padV),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildQuickActionRow(isDesktopFit: true, scale: scale),
              SizedBox(height: gap),
              if (showFirstCompanyBanner) ...[
                _buildFirstCompanyBanner(scale: scale),
                SizedBox(height: gap),
              ],
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 68,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildKpiPair(scale: scale, twoCol: true),
                          SizedBox(height: gap),
                          Expanded(child: _buildMetricGraphCard(scale: scale)),
                        ],
                      ),
                    ),
                    SizedBox(width: gap),
                    Expanded(
                      flex: 32,
                      child: _buildRightWidgetsColumn(scale: scale),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuickActionRow({
    required bool isDesktopFit,
    required double scale,
  }) {
    final double barHeight = (42.0 * scale).clamp(30.0, 44.0);
    final double fontSize = (13.0 * scale).clamp(10.0, 13.5);
    final double iconSize = (17.0 * scale).clamp(13.0, 18.0);
    final double btnPadH = (14.0 * scale).clamp(8.0, 16.0);
    final double btnPadV = (10.0 * scale).clamp(5.0, 12.0);

    final searchField = Container(
      height: barHeight,
      decoration: AppDecorations.standardCard(
        radius: AppLayout.radiusMd,
        color: AppColors.white,
        borderWidth: 1.0,
      ),
      child: TextField(
        controller: _searchController,
        style: TextStyle(fontSize: fontSize, color: AppColors.textDark),
        decoration: InputDecoration(
          hintText: 'Search Transactions, Invoices, Prescriptions...',
          hintStyle: TextStyle(
            fontSize: fontSize,
            color: AppColors.textMuted.withValues(alpha: 0.65),
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            size: iconSize + 2,
            color: AppColors.primaryTeal,
          ),
          isDense: true,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            vertical: (barHeight - fontSize - 8).clamp(4.0, 12.0) / 2,
          ),
        ),
      ),
    );

    final addSaleBtn = ElevatedButton.icon(
      onPressed: () => widget.appState.navigateTo(AppRouteId.salesInvoice),
      icon: Icon(Icons.add_rounded, size: iconSize),
      label: Text('Add Sale', style: TextStyle(fontSize: fontSize)),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryTeal,
        foregroundColor: AppColors.backgroundCream,
        shape: const StadiumBorder(
          side: BorderSide(color: AppColors.mutedGold, width: 1.1),
        ),
        padding: EdgeInsets.symmetric(horizontal: btnPadH, vertical: btnPadV),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );

    final labelPrintBtn = ElevatedButton.icon(
      onPressed: () => widget.appState.navigateTo(AppRouteId.labelPrint),
      icon: Icon(Icons.qr_code_2_rounded, size: iconSize),
      label: Text('Label Print', style: TextStyle(fontSize: fontSize)),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.deepTeal,
        foregroundColor: AppColors.backgroundCream,
        shape: const StadiumBorder(
          side: BorderSide(color: AppColors.mutedGold, width: 1.1),
        ),
        padding: EdgeInsets.symmetric(horizontal: btnPadH, vertical: btnPadV),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );

    final prescriptionBtn = OutlinedButton.icon(
      onPressed: () => widget.appState.navigateTo(AppRouteId.prescription),
      icon: Icon(Icons.edit_note_rounded, size: iconSize),
      label: Text('Prescription', style: TextStyle(fontSize: fontSize)),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primaryTeal,
        backgroundColor: AppColors.surfaceSage,
        shape: const StadiumBorder(),
        side: const BorderSide(color: AppColors.mutedGold, width: 1.1),
        padding: EdgeInsets.symmetric(horizontal: btnPadH, vertical: btnPadV),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );

    final syncDriveBtn = Tooltip(
      message: 'Sync Google Drive Database Now',
      child: InkWell(
        onTap: widget.appState.syncing ? null : () => widget.appState.syncNow(),
        borderRadius: BorderRadius.circular(AppLayout.radiusPill),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: (11.0 * scale).clamp(7.0, 12.0),
            vertical: (8.0 * scale).clamp(5.0, 9.0),
          ),
          decoration: AppDecorations.pillContainer(
            color: AppColors.surfaceSage,
            borderColor: AppColors.cardBorder,
            borderWidth: 1.0,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: (8.0 * scale).clamp(6.0, 8.0),
                height: (8.0 * scale).clamp(6.0, 8.0),
                decoration: const BoxDecoration(
                  color: AppColors.minorBrightBlue,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: (6.0 * scale).clamp(4.0, 6.0)),
              Text(
                'Sync Drive Now',
                style: TextStyle(
                  fontSize: (12.0 * scale).clamp(9.5, 12.5),
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final double innerPad = (10.0 * scale).clamp(6.0, 12.0);
    final double btnGap = (8.0 * scale).clamp(5.0, 10.0);

    return Container(
      padding: EdgeInsets.all(innerPad),
      decoration: AppDecorations.subtleCard(),
      child: isDesktopFit
          ? Row(
              children: [
                Expanded(flex: 4, child: searchField),
                SizedBox(width: (12.0 * scale).clamp(6.0, 14.0)),
                Flexible(
                  flex: 6,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        addSaleBtn,
                        SizedBox(width: btnGap),
                        labelPrintBtn,
                        SizedBox(width: btnGap),
                        prescriptionBtn,
                        SizedBox(width: btnGap),
                        syncDriveBtn,
                      ],
                    ),
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                searchField,
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    addSaleBtn,
                    labelPrintBtn,
                    prescriptionBtn,
                    syncDriveBtn,
                  ],
                ),
              ],
            ),
    );
  }

  Widget _buildFirstCompanyBanner({required double scale}) {
    final pad = (12.0 * scale).clamp(8.0, 16.0);
    return Container(
      padding: EdgeInsets.all(pad),
      decoration: AppDecorations.accentCard(borderWidth: 1.4),
      child: Row(
        children: [
          Icon(
            Icons.business_center_rounded,
            color: AppColors.primaryTeal,
            size: (22.0 * scale).clamp(16.0, 24.0),
          ),
          SizedBox(width: (10.0 * scale).clamp(6.0, 10.0)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Welcome, Admin — Set Up Your First Clinic / Company',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: (13.5 * scale).clamp(10.5, 14.5),
                    color: AppColors.textDark,
                  ),
                ),
                Text(
                  'Register your Business Name to initialize its isolated Google Drive database.',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: (11.5 * scale).clamp(9.5, 12.5),
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: () => widget.appState.navigateTo(AppRouteId.company),
            icon: Icon(
              Icons.add_business_rounded,
              size: (16.0 * scale).clamp(13.0, 18.0),
            ),
            label: Text(
              'Open Company Setup',
              style: TextStyle(fontSize: (12.5 * scale).clamp(10.0, 13.5)),
            ),
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(
                horizontal: (14.0 * scale).clamp(8.0, 16.0),
                vertical: (10.0 * scale).clamp(6.0, 12.0),
              ),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiPair({required double scale, required bool twoCol}) {
    final receivableCard = _buildKpiCard(
      title: 'Total Receivable',
      amount: '₹ 0',
      subtitle: 'You don\'t have any receivables as of now.',
      icon: Icons.south_rounded,
      iconBg: AppColors.primaryTeal.withValues(alpha: 0.14),
      iconColor: AppColors.primaryTeal,
      scale: scale,
    );
    final payableCard = _buildKpiCard(
      title: 'Total Payable',
      amount: '₹ 0',
      subtitle: 'You don\'t have any payables as of now.',
      icon: Icons.north_rounded,
      iconBg: AppColors.mutedGold.withValues(alpha: 0.22),
      iconColor: AppColors.mutedGold,
      scale: scale,
    );

    if (twoCol) {
      return Row(
        children: [
          Expanded(child: receivableCard),
          SizedBox(width: (14.0 * scale).clamp(8.0, 14.0)),
          Expanded(child: payableCard),
        ],
      );
    }
    return Column(
      children: [
        receivableCard,
        const SizedBox(height: 12),
        payableCard,
      ],
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String amount,
    required String subtitle,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required double scale,
  }) {
    final pad = (16.0 * scale).clamp(8.0, 18.0);
    final circleSize = (36.0 * scale).clamp(24.0, 38.0);

    return Container(
      padding: EdgeInsets.all(pad),
      decoration: AppDecorations.standardCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: (13.5 * scale).clamp(10.5, 14.0),
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              Container(
                width: circleSize,
                height: circleSize,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                  border: Border.all(color: iconColor.withValues(alpha: 0.4)),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: (19.0 * scale).clamp(13.0, 20.0),
                ),
              ),
            ],
          ),
          SizedBox(height: (6.0 * scale).clamp(2.0, 8.0)),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              amount,
              style: TextStyle(
                fontSize: (24.0 * scale).clamp(16.0, 26.0),
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
          ),
          SizedBox(height: (4.0 * scale).clamp(2.0, 6.0)),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: (12.0 * scale).clamp(9.5, 12.5),
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricGraphCard({required double scale}) {
    final pad = (16.0 * scale).clamp(9.0, 20.0);
    final ddFont = (13.0 * scale).clamp(10.0, 14.0);
    final xLabels = _buildXAxisLabels();
    final values = _currentSeriesValues(xLabels.length);
    final isCountMetric = _selectedMetric == 'Total Prescriptions';

    return Container(
      padding: EdgeInsets.all(pad),
      decoration: AppDecorations.standardCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Prompt 4d & 4e: Metric dropdown + Time Range dropdown (no extra text)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: (12.0 * scale).clamp(8.0, 12.0),
                  ),
                  decoration: AppDecorations.pillContainer(
                    borderColor: AppColors.mutedGold,
                    borderWidth: 1.1,
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedMetric,
                      isDense: true,
                      dropdownColor: AppColors.backgroundCream,
                      icon: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppColors.primaryTeal,
                        size: (20.0 * scale).clamp(15.0, 22.0),
                      ),
                      style: TextStyle(
                        fontSize: ddFont,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                      items: _metricOptions
                          .map(
                            (metric) => DropdownMenuItem<String>(
                              value: metric,
                              child: Text(metric),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedMetric = val);
                        }
                      },
                    ),
                  ),
                ),
              ),
              SizedBox(width: (8.0 * scale).clamp(4.0, 10.0)),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_selectedRange == 'Custom') ...[
                    InkWell(
                      onTap: _openCustomRangeDialog,
                      borderRadius: BorderRadius.circular(AppLayout.radiusPill),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: (10.0 * scale).clamp(6.0, 10.0),
                          vertical: (6.0 * scale).clamp(4.0, 6.0),
                        ),
                        decoration: AppDecorations.pillContainer(
                          color: AppColors.backgroundCream,
                          borderColor: AppColors.cardBorder,
                          borderWidth: 1.0,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.calendar_today_rounded,
                              size: (12.0 * scale).clamp(10.0, 13.0),
                              color: AppColors.primaryTeal,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${_shortDate(_customFrom)} – ${_shortDate(_customTo)}',
                              style: TextStyle(
                                fontSize: (11.5 * scale).clamp(9.0, 12.0),
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: (6.0 * scale).clamp(4.0, 8.0)),
                  ],
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: (12.0 * scale).clamp(8.0, 12.0),
                    ),
                    decoration: AppDecorations.pillContainer(borderWidth: 1.0),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedRange,
                        isDense: true,
                        dropdownColor: AppColors.backgroundCream,
                        icon: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.primaryTeal,
                          size: (20.0 * scale).clamp(15.0, 22.0),
                        ),
                        style: TextStyle(
                          fontSize: ddFont,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                        items: _timeRanges
                            .map(
                              (range) => DropdownMenuItem<String>(
                                value: range,
                                child: Text(range),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val == null) return;
                          if (val == 'Custom') {
                            _openCustomRangeDialog();
                          } else {
                            setState(() => _selectedRange = val);
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: (12.0 * scale).clamp(6.0, 16.0)),

          // Line Graph Canvas filling exact remaining space
          Expanded(
            child: Container(
              padding: EdgeInsets.fromLTRB(
                (8.0 * scale).clamp(4.0, 10.0),
                (10.0 * scale).clamp(6.0, 12.0),
                (12.0 * scale).clamp(6.0, 14.0),
                (8.0 * scale).clamp(4.0, 10.0),
              ),
              decoration: AppDecorations.standardCard(
                radius: AppLayout.radiusMd,
                color: AppColors.backgroundCream,
                borderWidth: 1.0,
              ),
              child: CustomPaint(
                size: Size.infinite,
                painter: _MetricLineChartPainter(
                  xLabels: xLabels,
                  values: values,
                  lineColor: _metricLineColor(),
                  isCountMetric: isCountMetric,
                  fontSize: (10.5 * scale).clamp(8.5, 11.0),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRightWidgetsColumn({required double scale}) {
    final activeCompany = widget.appState.activeCompany;
    final isAdmin = widget.appState.isMasterAdmin;
    final String companyLabel = activeCompany?.businessName ?? 'No Company';
    final String roleLabel = isAdmin
        ? 'Admin'
        : (activeCompany?.userRole ?? '');
    final pad = (16.0 * scale).clamp(10.0, 20.0);

    return Container(
      padding: EdgeInsets.all(pad),
      decoration: AppDecorations.standardCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Prompt 4b: Company Name + Role Badge side-by-side
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: (12.0 * scale).clamp(8.0, 14.0),
              vertical: (10.0 * scale).clamp(6.0, 12.0),
            ),
            decoration: AppDecorations.accentCard(
              radius: AppLayout.radiusMd,
              color: AppColors.backgroundCream,
              borderWidth: 1.0,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    companyLabel,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: (14.0 * scale).clamp(11.0, 15.0),
                      color: AppColors.textDark,
                    ),
                  ),
                ),
                if (roleLabel.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: (9.0 * scale).clamp(6.0, 10.0),
