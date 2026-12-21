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
  String _selectedRange = 'This Month';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeCompany = widget.appState.activeCompany;
    final isWide = MediaQuery.of(context).size.width >= 980;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Sub-header Quick Action Row (matching screenshot search + action pills)
          _buildQuickActionRow(isWide),
          const SizedBox(height: 16),

          if (activeCompany == null && widget.appState.isMasterAdmin) ...[
            _buildFirstCompanyBanner(),
            const SizedBox(height: 16),
          ],

          // Asymmetric 2-Column Main Workspace on Desktop, Stacked on Mobile
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 68,
                  child: _buildLeftMetricsColumn(),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 32,
                  child: _buildRightWidgetsColumn(),
                ),
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildLeftMetricsColumn(),
                const SizedBox(height: 16),
                _buildRightWidgetsColumn(),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildQuickActionRow(bool isWide) {
    final searchField = Container(
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: TextField(
        controller: _searchController,
        decoration: const InputDecoration(
          hintText: 'Search Transactions, Invoices, Prescriptions...',
          prefixIcon: Icon(Icons.search_rounded, color: AppColors.primaryTeal),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 11),
        ),
      ),
    );

    final actionButtons = Wrap(
      spacing: 10,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ElevatedButton.icon(
          onPressed: () => widget.appState.navigateTo(AppRouteId.salesInvoice),
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('Add Sale'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryTeal,
            foregroundColor: AppColors.backgroundCream,
            shape: const StadiumBorder(
              side: BorderSide(color: AppColors.mutedGold, width: 1.1),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          ),
        ),
        ElevatedButton.icon(
          onPressed: () =>
              widget.appState.navigateTo(AppRouteId.purchasesBills),
          icon: const Icon(Icons.add_shopping_cart_rounded, size: 17),
          label: const Text('Add Purchase'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.deepTeal,
            foregroundColor: AppColors.backgroundCream,
            shape: const StadiumBorder(
              side: BorderSide(color: AppColors.mutedGold, width: 1.1),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          ),
        ),
        OutlinedButton.icon(
          onPressed: () => widget.appState.navigateTo(AppRouteId.prescription),
          icon: const Icon(Icons.edit_note_rounded, size: 18),
          label: const Text('Prescription'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primaryTeal,
            backgroundColor: AppColors.surfaceSage,
            shape: const StadiumBorder(),
            side: const BorderSide(color: AppColors.mutedGold, width: 1.1),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
        Tooltip(
          message: 'Automatic Google Drive Sync Active',
          child: InkWell(
            onTap: () => widget.appState.syncNow(),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceSage,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.minorBrightBlue,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    widget.appState.syncing ? 'Syncing...' : 'Drive Synced',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceSage.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: isWide
          ? Row(
              children: [
                Expanded(child: searchField),
                const SizedBox(width: 14),
                actionButtons,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                searchField,
                const SizedBox(height: 10),
                actionButtons,
              ],
            ),
    );
  }

  Widget _buildFirstCompanyBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceSage,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.mutedGold, width: 1.4),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 10,
        children: [
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.business_center_rounded, color: AppColors.primaryTeal),
              SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome, Admin — Set Up Your First Clinic / Company',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                      color: AppColors.textDark,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Register your Business Name to initialize its isolated Google Drive database and assign up to 4 staff roles.',
                    style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                  ),
                ],
              ),
            ],
          ),
          ElevatedButton.icon(
            onPressed: () => widget.appState.navigateTo(AppRouteId.company),
            icon: const Icon(Icons.add_business_rounded, size: 18),
            label: const Text('Open Company Setup'),
          ),
        ],
      ),
    );
  }

  Widget _buildLeftMetricsColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top 2 KPI Cards (Total Receivable & Total Payable)
        LayoutBuilder(
          builder: (context, constraints) {
            final twoCol = constraints.maxWidth >= 520;
            final receivableCard = _buildKpiCard(
              title: 'Total Receivable',
              amount: '₹ 0',
              subtitle: 'You don\'t have any receivables as of now.',
              icon: Icons.south_rounded,
              iconBg: AppColors.primaryTeal.withValues(alpha: 0.14),
              iconColor: AppColors.primaryTeal,
            );
            final payableCard = _buildKpiCard(
              title: 'Total Payable',
              amount: '₹ 0',
              subtitle: 'You don\'t have any payables as of now.',
              icon: Icons.north_rounded,
              iconBg: AppColors.mutedGold.withValues(alpha: 0.22),
              iconColor: AppColors.mutedGold,
            );

            if (twoCol) {
              return Row(
                children: [
                  Expanded(child: receivableCard),
                  const SizedBox(width: 14),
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
          },
        ),
        const SizedBox(height: 14),

        // Total Sale Trend Chart Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surfaceSage,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.cardBorder, width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Sale',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMuted,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '₹ 0',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundCream,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.mutedGold),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedRange,
                        dropdownColor: AppColors.backgroundCream,
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.primaryTeal,
                        ),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'This Month',
                            child: Text('This Month'),
                          ),
                          DropdownMenuItem(
                            value: 'Last 3 Months',
                            child: Text('Last 3 Months'),
                          ),
                          DropdownMenuItem(
                            value: 'This Financial Year',
                            child: Text('This Financial Year'),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _selectedRange = val);
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Container(
                height: 240,
                padding: const EdgeInsets.fromLTRB(8, 12, 12, 8),
                decoration: BoxDecoration(
                  color: AppColors.backgroundCream,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: CustomPaint(
                  size: const Size(double.infinity, 220),
                  painter: _EmptySalesChartPainter(),
                ),
              ),
              const SizedBox(height: 10),
              const Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 14,
                    color: AppColors.minorBrightBlue,
                  ),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Live sales chart will populate automatically once Sales Invoice & Inventory modules are enabled in Phase 2.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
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
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceSage,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                  border: Border.all(color: iconColor.withValues(alpha: 0.4)),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            amount,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRightWidgetsColumn() {
    final activeCompany = widget.appState.activeCompany;
    return Container(
      padding: const EdgeInsets.all(20),
      constraints: const BoxConstraints(minHeight: 458),
      decoration: BoxDecoration(
        color: AppColors.surfaceSage,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Active Company Status Pill
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.backgroundCream,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.mutedGold),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.local_hospital_outlined,
                      size: 16,
                      color: AppColors.primaryTeal,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        activeCompany?.businessName ?? 'No Company Selected',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                          color: AppColors.textDark,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  activeCompany != null
                      ? 'Role: ${activeCompany.userRole} • Isolated Drive DB Ready'
                      : 'Open Company menu to register your clinic.',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 36),

          // Empty Clinic Widget Illustration (matching screenshot right panel)
          Container(
            width: 116,
            height: 116,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.backgroundCream,
              border: Border.all(color: AppColors.mutedGold, width: 2),
            ),
            child: const Icon(
              Icons.storefront_outlined,
              size: 54,
              color: AppColors.primaryTeal,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Clinic Widgets Ready',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Phase 2 widgets for Low-Stock QR Alerts, Handwritten Prescription Queue, Medicine Label Print, and WhatsApp Billing will dock right here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: AppColors.textMuted,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 22),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              _widgetChip('QR Inventory'),
              _widgetChip('OCR Prescription'),
              _widgetChip('WhatsApp Invoice'),
              _widgetChip('Label Print'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _widgetChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.backgroundCream,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: AppColors.mutedGold,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptySalesChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = AppColors.cardBorder.withValues(alpha: 0.7)
      ..strokeWidth = 1;

    final axisPaint = Paint()
      ..color = AppColors.primaryTeal
      ..strokeWidth = 2;

    const leftPad = 36.0;
    const bottomPad = 26.0;
    const topPad = 14.0;
    final chartW = size.width - leftPad - 10;
    final chartH = size.height - bottomPad - topPad;

    // Horizontal grid lines & Y labels
    final yLabels = ['1.0', '0.8', '0.6', '0.4', '0.2', '0'];
    for (int i = 0; i < yLabels.length; i++) {
      final y = topPad + (chartH * i / (yLabels.length - 1));
      canvas.drawLine(Offset(leftPad, y), Offset(leftPad + chartW, y), gridPaint);

      final tp = TextPainter(
        text: TextSpan(
          text: yLabels[i],
          style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(leftPad - tp.width - 8, y - tp.height / 2));
    }

    // Baseline in Primary Teal + subtle gold highlight dot
    final baseY = topPad + chartH;
    canvas.drawLine(
      Offset(leftPad, baseY),
      Offset(leftPad + chartW, baseY),
      axisPaint,
    );

    final xLabels = ['1 Dec', '7 Dec', '14 Dec', '21 Dec', '28 Dec', '31 Dec'];
    for (int i = 0; i < xLabels.length; i++) {
      final x = leftPad + (chartW * i / (xLabels.length - 1));
      final tp = TextPainter(
        text: TextSpan(
          text: xLabels[i],
          style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(x - tp.width / 2, baseY + 6));
    }

    // Callout badge on baseline (mirroring screenshot tooltip in teal & gold)
    final dotX = leftPad + chartW * 0.35;
    final dotPaint = Paint()..color = AppColors.mutedGold;
    canvas.drawCircle(Offset(dotX, baseY), 5, dotPaint);

    final badgeRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(dotX - 30, baseY - 46, 60, 34),
      const Radius.circular(6),
    );
    canvas.drawRRect(badgeRect, Paint()..color = AppColors.primaryTeal);

    final badgeText = TextPainter(
      text: const TextSpan(
        text: 'Today\n₹ 0',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: AppColors.backgroundCream,
          height: 1.25,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(minWidth: 60);
    badgeText.paint(canvas, Offset(dotX - 30, baseY - 42));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
