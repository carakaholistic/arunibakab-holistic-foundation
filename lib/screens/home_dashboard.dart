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

  void _onAddMenuShortcutPressed() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Custom menu shortcuts will be enabled in Phase 2.'),
        backgroundColor: AppColors.primaryTeal,
      ),
    );
  }

  void _onAddWidgetPressed() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Custom clinic widgets will be added in Phase 2.'),
        backgroundColor: AppColors.primaryTeal,
      ),
    );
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
        final bool isDesktopFit =
            constraints.maxWidth >= 600 && constraints.maxHeight >= 300;

        if (!isDesktopFit) {
          return SingleChildScrollView(
            padding: AppLayout.dashboardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildQuickActionRow(
                  isDesktopFit: false,
                  scale: 1.0,
                  maxWidth: constraints.maxWidth,
                ),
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
              _buildQuickActionRow(
                isDesktopFit: true,
                scale: scale,
                maxWidth: constraints.maxWidth - (padH * 2),
              ),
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
    required double maxWidth,
  }) {
    final double searchHeight = (46.0 * scale).clamp(36.0, 50.0);
    final double actionHeight = (38.0 * scale).clamp(30.0, 40.0);
    final double fontSize = (12.5 * scale).clamp(10.0, 13.5);
    final double iconSize = (16.0 * scale).clamp(13.0, 18.0);
    final double btnPadH = (13.0 * scale).clamp(8.0, 15.0);

    final searchField = Container(
      height: searchHeight,
      alignment: Alignment.center,
      decoration: AppDecorations.standardCard(
        radius: AppLayout.radiusMd,
        color: AppColors.white,
        borderWidth: 1.0,
      ),
      child: TextField(
        controller: _searchController,
        textAlignVertical: TextAlignVertical.center,
        style: TextStyle(fontSize: fontSize, color: AppColors.textDark),
        decoration: InputDecoration(
          hintText: 'Search Transactions, Invoices, Prescriptions...',
          hintStyle: TextStyle(
            fontSize: fontSize,
            color: AppColors.textMuted.withValues(alpha: 0.65),
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            size: iconSize + 3,
            color: AppColors.primaryTeal,
          ),
          isCollapsed: true,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.only(right: 12),
        ),
      ),
    );

    final addSaleBtn = SizedBox(
      height: actionHeight,
      child: ElevatedButton.icon(
        onPressed: () => widget.appState.navigateTo(AppRouteId.salesInvoice),
        icon: Icon(Icons.add_rounded, size: iconSize),
        label: Text('Add Sale', style: TextStyle(fontSize: fontSize)),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryTeal,
          foregroundColor: AppColors.backgroundCream,
          shape: const StadiumBorder(
            side: BorderSide(color: AppColors.mutedGold, width: 1.1),
          ),
          padding: EdgeInsets.symmetric(horizontal: btnPadH, vertical: 0),
          minimumSize: Size(0, actionHeight),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );

    final labelPrintBtn = SizedBox(
      height: actionHeight,
      child: ElevatedButton.icon(
        onPressed: () => widget.appState.navigateTo(AppRouteId.labelPrint),
        icon: Icon(Icons.qr_code_2_rounded, size: iconSize),
        label: Text('Label Print', style: TextStyle(fontSize: fontSize)),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.deepTeal,
          foregroundColor: AppColors.backgroundCream,
          shape: const StadiumBorder(
            side: BorderSide(color: AppColors.mutedGold, width: 1.1),
          ),
          padding: EdgeInsets.symmetric(horizontal: btnPadH, vertical: 0),
          minimumSize: Size(0, actionHeight),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );

    final prescriptionBtn = SizedBox(
      height: actionHeight,
      child: OutlinedButton.icon(
        onPressed: () => widget.appState.navigateTo(AppRouteId.prescription),
        icon: Icon(Icons.edit_note_rounded, size: iconSize),
        label: Text('Prescription', style: TextStyle(fontSize: fontSize)),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primaryTeal,
          backgroundColor: AppColors.surfaceSage,
          shape: const StadiumBorder(),
          side: const BorderSide(color: AppColors.mutedGold, width: 1.1),
          padding: EdgeInsets.symmetric(horizontal: btnPadH, vertical: 0),
          minimumSize: Size(0, actionHeight),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );

    final addMenuShortcutBtn = SizedBox(
      height: actionHeight,
      child: OutlinedButton.icon(
        onPressed: _onAddMenuShortcutPressed,
        icon: Icon(Icons.add_rounded, size: iconSize),
        label: Text(
          'Add Menu Shortcut',
          style: TextStyle(fontSize: fontSize),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.deepTeal,
          backgroundColor: AppColors.backgroundCream,
          shape: const StadiumBorder(),
          side: const BorderSide(color: AppColors.primaryTeal, width: 1.1),
          padding: EdgeInsets.symmetric(horizontal: btnPadH, vertical: 0),
          minimumSize: Size(0, actionHeight),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );

    final syncDriveBtn = SizedBox(
      height: actionHeight,
      child: Tooltip(
        message: 'Sync Google Drive Database Now',
        child: InkWell(
          onTap:
              widget.appState.syncing ? null : () => widget.appState.syncNow(),
          borderRadius: BorderRadius.circular(AppLayout.radiusPill),
          child: Container(
            height: actionHeight,
            padding: EdgeInsets.symmetric(horizontal: btnPadH),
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
                    fontSize: fontSize,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final double innerPad = (10.0 * scale).clamp(6.0, 12.0);
    final double btnGap = (8.0 * scale).clamp(5.0, 10.0);
    final double syncGap = (18.0 * scale).clamp(12.0, 22.0);

    final actionsRow = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        addSaleBtn,
        SizedBox(width: btnGap),
        labelPrintBtn,
        SizedBox(width: btnGap),
        prescriptionBtn,
        SizedBox(width: btnGap),
        addMenuShortcutBtn,
        SizedBox(width: syncGap),
        syncDriveBtn,
      ],
    );

    return Container(
      padding: EdgeInsets.all(innerPad),
      decoration: AppDecorations.subtleCard(),
      child: isDesktopFit
          ? Row(
              children: [
                Expanded(child: searchField),
                SizedBox(width: (12.0 * scale).clamp(8.0, 14.0)),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: (maxWidth * 0.72).clamp(320.0, 1200.0),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: actionsRow,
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
                    addMenuShortcutBtn,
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
    final String roleLabel =
        isAdmin ? 'Admin' : (activeCompany?.userRole ?? '');
    final pad = (16.0 * scale).clamp(10.0, 20.0);

    return Container(
      padding: EdgeInsets.all(pad),
      decoration: AppDecorations.standardCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
                      vertical: (4.0 * scale).clamp(2.0, 5.0),
                    ),
                    decoration: BoxDecoration(
                      color: isAdmin
                          ? AppColors.mutedGold
                          : AppColors.primaryTeal,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      roleLabel,
                      style: TextStyle(
                        fontSize: (11.5 * scale).clamp(9.0, 12.0),
                        fontWeight: FontWeight.w800,
                        color: isAdmin
                            ? AppColors.deepTeal
                            : AppColors.backgroundCream,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: (14.0 * scale).clamp(8.0, 16.0)),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Add Widget of your choice',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: (13.0 * scale).clamp(10.5, 14.0),
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Tooltip(
                message: 'Add Widget',
                child: InkWell(
                  onTap: _onAddWidgetPressed,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: (30.0 * scale).clamp(24.0, 32.0),
                    height: (30.0 * scale).clamp(24.0, 32.0),
                    decoration: BoxDecoration(
                      color: AppColors.primaryTeal,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.mutedGold,
                        width: 1.4,
                      ),
                    ),
                    child: Icon(
                      Icons.add_rounded,
                      size: (19.0 * scale).clamp(15.0, 20.0),
                      color: AppColors.backgroundCream,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricLineChartPainter extends CustomPainter {
  final List<String> xLabels;
  final List<double> values;
  final Color lineColor;
  final bool isCountMetric;
  final double fontSize;

  const _MetricLineChartPainter({
    required this.xLabels,
    required this.values,
    required this.lineColor,
    required this.isCountMetric,
    required this.fontSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 40 || size.height <= 40) return;

    final gridPaint = Paint()
      ..color = AppColors.cardBorder.withValues(alpha: 0.7)
      ..strokeWidth = 1;

    final axisPaint = Paint()
      ..color = AppColors.textMuted.withValues(alpha: 0.5)
      ..strokeWidth = 1.2;

    final linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final pointFill = Paint()..color = AppColors.backgroundCream;
    final pointBorder = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;

    double maxVal = 0.0;
    for (final v in values) {
      if (v > maxVal) maxVal = v;
    }
    final double yMax = maxVal > 0 ? maxVal : (isCountMetric ? 10.0 : 100.0);

    final double leftPad = (fontSize * 3.8).clamp(32.0, 48.0);
    final double bottomPad = (fontSize * 2.3).clamp(20.0, 28.0);
    const double topPad = 12.0;
    const double rightPad = 12.0;

    final double chartW = size.width - leftPad - rightPad;
    final double chartH = size.height - bottomPad - topPad;
    if (chartW <= 10 || chartH <= 10) return;

    const int ySteps = 5;
    for (int i = 0; i <= ySteps; i++) {
      final double ratio = i / ySteps;
      final double y = topPad + chartH * ratio;
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(leftPad + chartW, y),
        gridPaint,
      );

      final double labelVal = yMax * (1.0 - ratio);
      final String labelStr = isCountMetric
          ? labelVal.round().toString()
          : (labelVal == 0 ? '0' : '₹${labelVal.round()}');

      final tp = TextPainter(
        text: TextSpan(
          text: labelStr,
          style: TextStyle(fontSize: fontSize, color: AppColors.textMuted),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(leftPad - tp.width - 6, y - tp.height / 2));
    }

    final double baseY = topPad + chartH;
    canvas.drawLine(
      Offset(leftPad, baseY),
      Offset(leftPad + chartW, baseY),
      axisPaint,
    );

    if (xLabels.isEmpty) return;

    final int count = xLabels.length;
    final List<Offset> points = [];

    for (int i = 0; i < count; i++) {
      final double x = count == 1
          ? leftPad + chartW / 2
          : leftPad + (chartW * i / (count - 1));
      final double val = i < values.length ? values[i] : 0.0;
      final double clampedRatio = (val / yMax).clamp(0.0, 1.0);
      final double y = baseY - (chartH * clampedRatio);
      points.add(Offset(x, y));

      final tp = TextPainter(
        text: TextSpan(
          text: xLabels[i],
          style: TextStyle(fontSize: fontSize, color: AppColors.textMuted),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final double textX = (x - tp.width / 2).clamp(
        leftPad - 4,
        size.width - tp.width - 2,
      );
      tp.paint(canvas, Offset(textX, baseY + 6));
    }

    if (points.length >= 2) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (int i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      canvas.drawPath(path, linePaint);
    }

    for (final pt in points) {
      canvas.drawCircle(pt, 3.8, pointFill);
      canvas.drawCircle(pt, 3.8, pointBorder);
    }
  }

  @override
  bool shouldRepaint(covariant _MetricLineChartPainter oldDelegate) {
    return oldDelegate.xLabels != xLabels ||
        oldDelegate.values != values ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.isCountMetric != isCountMetric ||
        oldDelegate.fontSize != fontSize;
  }
}

class _DualCalendarRangeDialog extends StatefulWidget {
  final DateTime initialFrom;
  final DateTime initialTo;

  const _DualCalendarRangeDialog({
    required this.initialFrom,
    required this.initialTo,
  });

  @override
  State<_DualCalendarRangeDialog> createState() =>
      _DualCalendarRangeDialogState();
}

class _DualCalendarRangeDialogState extends State<_DualCalendarRangeDialog> {
  static final DateTime _firstAllowedDate = DateTime(2020, 1, 1);
  static final DateTime _lastAllowedDate = DateTime(2035, 12, 31);

  late DateTime _fromDate;
  late DateTime _toDate;

  DateTime _clampDate(DateTime dt) {
    final normalized = DateTime(dt.year, dt.month, dt.day);
    if (normalized.isBefore(_firstAllowedDate)) return _firstAllowedDate;
    if (normalized.isAfter(_lastAllowedDate)) return _lastAllowedDate;
    return normalized;
  }

  @override
  void initState() {
    super.initState();
    _fromDate = _clampDate(widget.initialFrom);
    _toDate = _clampDate(widget.initialTo);
    if (_toDate.isBefore(_fromDate)) {
      _toDate = _fromDate;
    }
  }

  String _formatFull(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
  }

  Widget _buildCalendarBox({
    required String label,
    required DateTime selectedDate,
    required ValueChanged<DateTime> onSelected,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: AppDecorations.standardCard(
        radius: AppLayout.radiusCard,
        color: AppColors.surfaceSage,
        borderColor: AppColors.cardBorder,
        borderWidth: 1.0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryTeal,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: AppDecorations.pillContainer(
                  color: AppColors.backgroundCream,
                  borderColor: AppColors.mutedGold,
                  borderWidth: 1.0,
                ),
                child: Text(
                  _formatFull(selectedDate),
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 280,
            child: CalendarDatePicker(
              key: ValueKey('${label}_${selectedDate.toIso8601String()}'),
              initialDate: selectedDate,
              firstDate: _firstAllowedDate,
              lastDate: _lastAllowedDate,
              onDateChanged: onSelected,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool wide = MediaQuery.of(context).size.width >= 740;

    final fromBox = _buildCalendarBox(
      label: 'From Date',
      selectedDate: _fromDate,
      onSelected: (picked) {
        setState(() {
          _fromDate = picked;
          if (_toDate.isBefore(_fromDate)) {
            _toDate = _fromDate;
          }
        });
      },
    );

    final toBox = _buildCalendarBox(
      label: 'To Date',
      selectedDate: _toDate,
      onSelected: (picked) {
        setState(() {
          _toDate = picked;
          if (_toDate.isBefore(_fromDate)) {
            _fromDate = _toDate;
          }
        });
      },
    );

    return AlertDialog(
      titlePadding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      title: const Row(
        children: [
          Icon(
            Icons.date_range_rounded,
            color: AppColors.primaryTeal,
            size: 20,
          ),
          SizedBox(width: 8),
          Text(
            'Select Custom Date Range',
            style: TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: wide ? 680 : 340,
        child: SingleChildScrollView(
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: fromBox),
                    const SizedBox(width: 14),
                    Expanded(child: toBox),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    fromBox,
                    const SizedBox(height: 12),
                    toBox,
                  ],
                ),
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop(
              DateTimeRange(start: _fromDate, end: _toDate),
            );
          },
          child: const Text('Apply'),
        ),
      ],
    );
  }
}
