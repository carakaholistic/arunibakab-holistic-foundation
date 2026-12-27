import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'app_settings_screen.dart';
import 'company_screen.dart';
import 'home_dashboard.dart';
import 'placeholder_screen.dart';

class DashboardShell extends StatefulWidget {
  final AppState appState;

  const DashboardShell({super.key, required this.appState});

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  static const double _collapsedSidebarWidth = 62.0;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _sidebarScrollController = ScrollController();
  final ScrollController _railScrollController = ScrollController();
  bool _sidebarCollapsed = false;

  @override
  void dispose() {
    _sidebarScrollController.dispose();
    _railScrollController.dispose();
    super.dispose();
  }

  Future<void> _confirmTopBarLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
        content: const Text(
          'Would you like to logout of the app now?',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textDark,
            height: 1.4,
          ),
        ),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('No'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Yes'),
              ),
            ],
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await widget.appState.logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= AppLayout.desktopBreakpoint;
    final current = widget.appState.currentRoute;

    final bool isTopBarFullScreen =
        current == AppRouteId.company || current == AppRouteId.appSettings;
    final bool showSidebar = !isTopBarFullScreen;
    final double currentSidebarWidth =
        _sidebarCollapsed ? _collapsedSidebarWidth : AppLayout.sidebarWidth;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.backgroundCream,
      drawer: (!showSidebar || isDesktop)
          ? null
          : Drawer(
              backgroundColor: AppColors.sidebarTeal,
              child: SafeArea(
                child: _buildSidebarContent(
                  closeDrawerOnTap: true,
                  showMobileCollapseButton: true,
                ),
              ),
            ),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopFloatingBar(
              isDesktop: isDesktop,
              screenWidth: screenWidth,
              showMobileMenuButton: showSidebar && !isDesktop,
            ),
            Expanded(
              child: showSidebar && isDesktop
                  ? Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeInOut,
                              width: currentSidebarWidth,
                              child: _sidebarCollapsed
                                  ? _buildCollapsedIconStrip()
                                  : ClipRect(
                                      child: OverflowBox(
                                        alignment: Alignment.topLeft,
                                        minWidth: AppLayout.sidebarWidth,
                                        maxWidth: AppLayout.sidebarWidth,
                                        child: _buildSidebarContent(
                                          closeDrawerOnTap: false,
                                          showMobileCollapseButton: false,
                                        ),
                                      ),
                                    ),
                            ),
                            Expanded(
                              child: Container(
                                color: AppColors.backgroundCream,
                                child: _buildCurrentWorkspace(),
                              ),
                            ),
                          ],
                        ),
                        AnimatedPositioned(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeInOut,
                          top: 14,
                          left: currentSidebarWidth - 15,
                          child: _buildCollapseToggleButton(
                            collapsed: _sidebarCollapsed,
                            onTap: () {
                              setState(() {
                                _sidebarCollapsed = !_sidebarCollapsed;
                              });
                            },
                          ),
                        ),
                      ],
                    )
                  : Container(
                      color: AppColors.backgroundCream,
                      child: _buildCurrentWorkspace(),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCollapsedIconStrip() {
    final current = widget.appState.currentRoute;

    final bool accountsActive = current == AppRouteId.accountsProfitLoss ||
        current == AppRouteId.accountsAiPrediction;
    final bool dataEntryActive = current == AppRouteId.dataEntryItemsServices ||
        current == AppRouteId.dataEntryPatronsVendors;
    final bool fundFlowActive = current == AppRouteId.fundFlowExpenses ||
        current == AppRouteId.fundFlowCashBank;
    final bool purchasesActive = current == AppRouteId.purchasesBills ||
        current == AppRouteId.purchasesOrder ||
        current == AppRouteId.purchasesQuotation;
    final bool salesActive = current == AppRouteId.salesInvoice ||
        current == AppRouteId.salesEstimate ||
        current == AppRouteId.salesReturnCreditNote;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.sidebarTeal,
        border: Border(
          right: BorderSide(color: AppColors.mutedGold, width: 1.5),
        ),
      ),
      child: Column(
        children: [
          // Top spacing matching header area so collapse toggle never overlaps icons
          Container(
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppColors.mutedGold.withValues(alpha: 0.35),
                ),
              ),
            ),
            child: Tooltip(
              message: widget.appState.activeCompany?.businessName ??
                  'No Company Registered',
              child: const Icon(
                Icons.business_center_outlined,
                size: 20,
                color: AppColors.softGold,
              ),
            ),
          ),

          // Scrollable single-column icons in exact menu order
          Expanded(
            child: ListView(
              controller: _railScrollController,
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _collapsedLeafIcon(
                  tooltip: 'Dashboard',
                  icon: Icons.home_outlined,
                  selected: current == AppRouteId.dashboard,
                  onTap: () => widget.appState.navigateTo(AppRouteId.dashboard),
                ),
                Divider(
                  color: AppColors.mutedGold.withValues(alpha: 0.22),
                  indent: 10,
                  endIndent: 10,
                ),
                // 1. Accounts
                _collapsedGroupIcon(
                  tooltip: 'Accounts',
                  icon: Icons.account_balance_wallet_outlined,
                  selected: accountsActive,
                  subItems: const [
                    MapEntry(AppRouteId.accountsProfitLoss, 'Profit/Loss'),
                    MapEntry(AppRouteId.accountsAiPrediction, 'AI Prediction'),
                  ],
                ),
                // 2. Data Entry
                _collapsedGroupIcon(
                  tooltip: 'Data Entry',
                  icon: Icons.dataset_outlined,
                  selected: dataEntryActive,
                  subItems: const [
                    MapEntry(
                      AppRouteId.dataEntryItemsServices,
                      'Items & Services',
                    ),
                    MapEntry(
                      AppRouteId.dataEntryPatronsVendors,
                      'Patrons & Vendors',
                    ),
                  ],
                ),
                // 3. Fund Flow
                _collapsedGroupIcon(
                  tooltip: 'Fund Flow',
                  icon: Icons.account_balance_outlined,
                  selected: fundFlowActive,
                  subItems: const [
                    MapEntry(AppRouteId.fundFlowExpenses, 'Expenses'),
                    MapEntry(AppRouteId.fundFlowCashBank, 'Cash & Bank'),
                  ],
                ),
                // 4. Label Print
                _collapsedLeafIcon(
                  tooltip: 'Label Print',
                  icon: Icons.qr_code_2_rounded,
                  selected: current == AppRouteId.labelPrint,
                  onTap: () =>
                      widget.appState.navigateTo(AppRouteId.labelPrint),
                ),
                // 5. Prescription
                _collapsedLeafIcon(
                  tooltip: 'Prescription',
                  icon: Icons.medical_information_outlined,
                  selected: current == AppRouteId.prescription,
                  onTap: () =>
                      widget.appState.navigateTo(AppRouteId.prescription),
                ),
                // 6. Purchases
                _collapsedGroupIcon(
                  tooltip: 'Purchases',
                  icon: Icons.shopping_cart_outlined,
                  selected: purchasesActive,
                  subItems: const [
                    MapEntry(AppRouteId.purchasesBills, 'Purchase Bills'),
                    MapEntry(AppRouteId.purchasesOrder, 'Purchase Order'),
                    MapEntry(
                      AppRouteId.purchasesQuotation,
                      'Purchase Quotation',
                    ),
                  ],
                ),
                // 7. Sales
                _collapsedGroupIcon(
                  tooltip: 'Sales',
                  icon: Icons.receipt_long_outlined,
                  selected: salesActive,
                  subItems: const [
                    MapEntry(AppRouteId.salesInvoice, 'Sales Invoice'),
                    MapEntry(AppRouteId.salesEstimate, 'Sales Estimate'),
                    MapEntry(
                      AppRouteId.salesReturnCreditNote,
                      'Sales Return/Credit Note',
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Direct Sign Out icon at bottom of collapsed strip (no popup)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.deepTeal,
              border: Border(
                top: BorderSide(
                  color: AppColors.mutedGold.withValues(alpha: 0.35),
                ),
              ),
            ),
            child: Tooltip(
              message: 'Sign Out (${widget.appState.userEmail})',
              child: InkWell(
                onTap: () => widget.appState.logout(),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 34,
                  height: 30,
                  decoration: BoxDecoration(
                    color: AppColors.primaryTeal,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.mutedGold, width: 1),
                  ),
                  child: const Icon(
                    Icons.logout_rounded,
                    size: 16,
                    color: AppColors.softGold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _collapsedLeafIcon({
    required String tooltip,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: selected ? AppColors.primaryTeal : Colors.transparent,
          borderRadius: BorderRadius.circular(AppLayout.radiusSm),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppLayout.radiusSm),
            child: Container(
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppLayout.radiusSm),
                border: selected
                    ? const Border(
                        left: BorderSide(color: AppColors.mutedGold, width: 3),
                      )
                    : null,
              ),
              child: Icon(
                icon,
                size: 20,
                color: selected ? AppColors.softGold : AppColors.backgroundCream,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _collapsedGroupIcon({
    required String tooltip,
    required IconData icon,
    required bool selected,
    required List<MapEntry<AppRouteId, String>> subItems,
  }) {
    final current = widget.appState.currentRoute;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      child: PopupMenuButton<AppRouteId>(
        tooltip: tooltip,
        color: AppColors.sidebarTeal,
        offset: const Offset(54, 0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppLayout.radiusMd),
          side: const BorderSide(color: AppColors.mutedGold, width: 1.2),
        ),
        onSelected: (route) => widget.appState.navigateTo(route),
        itemBuilder: (ctx) {
          final List<PopupMenuEntry<AppRouteId>> menuEntries = [
            PopupMenuItem<AppRouteId>(
              enabled: false,
              height: 30,
              child: Text(
                tooltip,
                style: const TextStyle(
                  color: AppColors.softGold,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const PopupMenuDivider(height: 6),
          ];
          for (final entry in subItems) {
            final isItemActive = current == entry.key;
            menuEntries.add(
              PopupMenuItem<AppRouteId>(
                value: entry.key,
                height: 38,
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: isItemActive
                            ? AppColors.mutedGold
                            : AppColors.softGold.withValues(alpha: 0.6),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      entry.value,
                      style: TextStyle(
                        color: AppColors.backgroundCream,
                        fontSize: 13,
                        fontWeight:
                            isItemActive ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          return menuEntries;
        },
        child: Container(
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.primaryTeal : Colors.transparent,
            borderRadius: BorderRadius.circular(AppLayout.radiusSm),
            border: selected
                ? const Border(
                    left: BorderSide(color: AppColors.mutedGold, width: 3),
                  )
                : null,
          ),
          child: Icon(
            icon,
            size: 20,
            color: selected ? AppColors.softGold : AppColors.backgroundCream,
          ),
        ),
      ),
    );
  }

  Widget _buildCollapseToggleButton({
    required bool collapsed,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: collapsed ? 'Expand Menu' : 'Collapse Menu',
      child: Material(
        color: AppColors.sidebarTeal,
        borderRadius: BorderRadius.circular(8),
        elevation: 3,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.mutedGold, width: 1.2),
            ),
            child: Icon(
              collapsed
                  ? Icons.chevron_right_rounded
                  : Icons.chevron_left_rounded,
              size: 19,
              color: AppColors.backgroundCream,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopFloatingBar({
    required bool isDesktop,
    required double screenWidth,
    required bool showMobileMenuButton,
  }) {
    final current = widget.appState.currentRoute;
    final compactBrand = screenWidth < AppLayout.compactBrandBreakpoint;

    return Container(
      margin: const EdgeInsets.fromLTRB(10, 8, 10, 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: AppDecorations.topBarCard(),
      child: Row(
        children: [
          // TOP-LEFT: Mobile menu + Home icon + Company + App Settings + Sign Out
          Expanded(
            flex: 5,
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (showMobileMenuButton)
                  IconButton(
                    tooltip: 'Open Menu',
                    onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                    icon: const Icon(
                      Icons.menu_rounded,
                      color: AppColors.primaryTeal,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                _topBarIconItem(
                  tooltip: 'Dashboard',
                  icon: Icons.home_rounded,
                  active: current == AppRouteId.dashboard,
                  onTap: () => widget.appState.navigateTo(AppRouteId.dashboard),
                ),
                _topBarItem(
                  label: 'Company',
                  icon: Icons.business_outlined,
                  active: current == AppRouteId.company,
                  onTap: () => widget.appState.navigateTo(AppRouteId.company),
                ),
                _topBarItem(
                  label: 'App Settings',
                  icon: Icons.settings_outlined,
                  active: current == AppRouteId.appSettings,
                  onTap: () =>
                      widget.appState.navigateTo(AppRouteId.appSettings),
                ),
                _topBarItem(
                  label: 'Sign Out',
                  icon: Icons.logout_rounded,
                  active: false,
                  onTap: _confirmTopBarLogout,
                ),
              ],
            ),
          ),

          // CENTER: Prominent Clickable Back & Forward Navigation Arrows
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: AppDecorations.pillContainer(),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _navArrowButton(
                  tooltip: 'Back',
                  icon: Icons.arrow_back_rounded,
                  enabled: widget.appState.canGoBack,
                  onPressed: widget.appState.goBack,
                ),
                Container(
                  width: 1,
                  height: 20,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  color: AppColors.cardBorder,
                ),
                _navArrowButton(
                  tooltip: 'Forward',
                  icon: Icons.arrow_forward_rounded,
                  enabled: widget.appState.canGoForward,
                  onPressed: widget.appState.goForward,
                ),
              ],
            ),
          ),

          // TOP-RIGHT: Clickable App Name always navigates to Dashboard
          Expanded(
            flex: 5,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const SizedBox(width: 8),
                Flexible(
                  child: Tooltip(
                    message: 'Go to Dashboard',
                    child: InkWell(
                      onTap: () =>
                          widget.appState.navigateTo(AppRouteId.dashboard),
                      borderRadius: BorderRadius.circular(AppLayout.radiusSm),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            const BrandLogoSlot(
                              size: 28,
                              padding: EdgeInsets.only(right: 8),
                            ),
                            Flexible(
                              child: Text(
                                AppBrand.fullName,
                                textAlign: TextAlign.right,
                                maxLines: compactBrand ? 2 : 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.primaryTeal,
                                  fontWeight: FontWeight.w800,
                                  fontSize: compactBrand ? 11.5 : 14,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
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

  Widget _topBarIconItem({
    required String tooltip,
    required IconData icon,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppLayout.radiusSm),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
          decoration: AppDecorations.standardCard(
            radius: AppLayout.radiusSm,
            color: active ? AppColors.primaryTeal : AppColors.backgroundCream,
            borderColor: active ? AppColors.mutedGold : AppColors.cardBorder,
            borderWidth: 1.1,
          ),
          child: Icon(
            icon,
            size: 18,
            color: active ? AppColors.softGold : AppColors.primaryTeal,
          ),
        ),
      ),
    );
  }

  Widget _topBarItem({
    required String label,
    required IconData icon,
    required bool active,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppLayout.radiusSm),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: AppDecorations.standardCard(
          radius: AppLayout.radiusSm,
          color: active ? AppColors.primaryTeal : AppColors.backgroundCream,
          borderColor: active ? AppColors.mutedGold : AppColors.cardBorder,
          borderWidth: 1.1,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: active ? AppColors.softGold : AppColors.primaryTeal,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: active ? AppColors.backgroundCream : AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _navArrowButton({
    required String tooltip,
    required IconData icon,
    required bool enabled,
    required VoidCallback onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: enabled ? onPressed : null,
        borderRadius: BorderRadius.circular(AppLayout.radiusModal),
        child: Container(
          width: 34,
          height: 30,
          decoration: BoxDecoration(
            color: enabled
                ? AppColors.primaryTeal
                : AppColors.surfaceSage.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(AppLayout.radiusModal),
          ),
          child: Icon(
            icon,
            size: 19,
            color: enabled
                ? AppColors.backgroundCream
                : AppColors.textMuted.withValues(alpha: 0.45),
          ),
        ),
      ),
    );
  }

  Widget _buildSidebarContent({
    required bool closeDrawerOnTap,
    required bool showMobileCollapseButton,
  }) {
    final companies = widget.appState.companies;
    final activeCompany = widget.appState.activeCompany;
    final current = widget.appState.currentRoute;

    void openRoute(AppRouteId id) {
      widget.appState.navigateTo(id);
      if (closeDrawerOnTap && mounted) {
        Navigator.of(context).pop();
      }
    }

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.sidebarTeal,
        border: Border(
          right: BorderSide(color: AppColors.mutedGold, width: 1.5),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppColors.mutedGold.withValues(alpha: 0.35),
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: companies.isNotEmpty
                      ? Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: AppDecorations.standardCard(
                            radius: AppLayout.radiusSm,
                            color: AppColors.deepTeal,
                            borderColor:
                                AppColors.mutedGold.withValues(alpha: 0.7),
                            borderWidth: 1.0,
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: activeCompany?.id,
                              isExpanded: true,
                              dropdownColor: AppColors.deepTeal,
                              icon: const Icon(
                                Icons.swap_horiz_rounded,
                                color: AppColors.mutedGold,
                                size: 18,
                              ),
                              style: const TextStyle(
                                color: AppColors.backgroundCream,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                              items: companies
                                  .map(
                                    (c) => DropdownMenuItem<String>(
                                      value: c.id,
                                      child: Text(
                                        c.businessName,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  widget.appState.selectCompany(val);
                                }
                              },
                            ),
                          ),
                        )
                      : Container(
                          padding: const EdgeInsets.all(10),
                          decoration: AppDecorations.standardCard(
                            radius: AppLayout.radiusSm,
                            color: AppColors.deepTeal,
                            borderColor:
                                AppColors.mutedGold.withValues(alpha: 0.45),
                            borderWidth: 1.0,
                          ),
                          child: const Text(
                            'No Company Registered',
                            style: TextStyle(
                              color: AppColors.softGold,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                ),
                if (showMobileCollapseButton) ...[
                  const SizedBox(width: 8),
                  _buildCollapseToggleButton(
                    collapsed: false,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ] else
                  const SizedBox(width: 14),
              ],
            ),
          ),

          Expanded(
            child: Scrollbar(
              controller: _sidebarScrollController,
              thumbVisibility: false,
              interactive: true,
              child: ListView(
                controller: _sidebarScrollController,
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _sidebarLeafItem(
                    label: 'Dashboard',
                    icon: Icons.home_outlined,
                    selected: current == AppRouteId.dashboard,
                    onTap: () => openRoute(AppRouteId.dashboard),
                  ),
                  Divider(
                    color: AppColors.mutedGold.withValues(alpha: 0.22),
                    indent: 14,
                    endIndent: 14,
                  ),
                  _sidebarGroup(
                    title: 'Accounts',
                    icon: Icons.account_balance_wallet_outlined,
                    children: [
                      _sidebarSubItem(
                        label: 'Profit/Loss',
                        selected: current == AppRouteId.accountsProfitLoss,
                        onTap: () => openRoute(AppRouteId.accountsProfitLoss),
                      ),
                      _sidebarSubItem(
                        label: 'AI Prediction',
                        selected: current == AppRouteId.accountsAiPrediction,
                        onTap: () => openRoute(AppRouteId.accountsAiPrediction),
                      ),
                    ],
                  ),
                  _sidebarGroup(
                    title: 'Data Entry',
                    icon: Icons.dataset_outlined,
                    children: [
                      _sidebarSubItem(
                        label: 'Items & Services',
                        selected: current == AppRouteId.dataEntryItemsServices,
                        onTap: () =>
                            openRoute(AppRouteId.dataEntryItemsServices),
                      ),
                      _sidebarSubItem(
                        label: 'Patrons & Vendors',
                        selected: current == AppRouteId.dataEntryPatronsVendors,
                        onTap: () =>
                            openRoute(AppRouteId.dataEntryPatronsVendors),
                      ),
                    ],
                  ),
                  _sidebarGroup(
                    title: 'Fund Flow',
                    icon: Icons.account_balance_outlined,
                    children: [
                      _sidebarSubItem(
                        label: 'Expenses',
                        selected: current == AppRouteId.fundFlowExpenses,
                        onTap: () => openRoute(AppRouteId.fundFlowExpenses),
                      ),
                      _sidebarSubItem(
                        label: 'Cash & Bank',
                        selected: current == AppRouteId.fundFlowCashBank,
                        onTap: () => openRoute(AppRouteId.fundFlowCashBank),
                      ),
                    ],
                  ),
                  _sidebarLeafItem(
                    label: 'Label Print',
                    icon: Icons.qr_code_2_rounded,
                    selected: current == AppRouteId.labelPrint,
                    onTap: () => openRoute(AppRouteId.labelPrint),
                  ),
                  _sidebarLeafItem(
                    label: 'Prescription',
                    icon: Icons.medical_information_outlined,
                    selected: current == AppRouteId.prescription,
                    onTap: () => openRoute(AppRouteId.prescription),
                  ),
                  _sidebarGroup(
                    title: 'Purchases',
                    icon: Icons.shopping_cart_outlined,
                    children: [
                      _sidebarSubItem(
                        label: 'Purchase Bills',
                        selected: current == AppRouteId.purchasesBills,
                        onTap: () => openRoute(AppRouteId.purchasesBills),
                      ),
                      _sidebarSubItem(
                        label: 'Purchase Order',
                        selected: current == AppRouteId.purchasesOrder,
                        onTap: () => openRoute(AppRouteId.purchasesOrder),
                      ),
                      _sidebarSubItem(
                        label: 'Purchase Quotation',
                        selected: current == AppRouteId.purchasesQuotation,
                        onTap: () => openRoute(AppRouteId.purchasesQuotation),
                      ),
                    ],
                  ),
                  _sidebarGroup(
                    title: 'Sales',
                    icon: Icons.receipt_long_outlined,
                    children: [
                      _sidebarSubItem(
                        label: 'Sales Invoice',
                        selected: current == AppRouteId.salesInvoice,
                        onTap: () => openRoute(AppRouteId.salesInvoice),
                      ),
                      _sidebarSubItem(
                        label: 'Sales Estimate',
                        selected: current == AppRouteId.salesEstimate,
                        onTap: () => openRoute(AppRouteId.salesEstimate),
                      ),
                      _sidebarSubItem(
                        label: 'Sales Return/Credit Note',
                        selected: current == AppRouteId.salesReturnCreditNote,
                        onTap: () =>
                            openRoute(AppRouteId.salesReturnCreditNote),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Footer Logged-In User Strip: Direct Sign Out (no popup)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.deepTeal,
              border: Border(
                top: BorderSide(
                  color: AppColors.mutedGold.withValues(alpha: 0.35),
                ),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: AppColors.minorBrightBlue,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Tooltip(
                    message: widget.appState.userEmail,
                    child: Text(
                      widget.appState.userEmail,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.backgroundCream,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: () {
                    if (closeDrawerOnTap && mounted) {
                      Navigator.of(context).pop();
                    }
                    widget.appState.logout();
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryTeal,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.mutedGold,
                        width: 1,
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.logout_rounded,
                          size: 12,
                          color: AppColors.softGold,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Sign Out',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.backgroundCream,
                          ),
                        ),
                      ],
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

  Widget _sidebarLeafItem({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Material(
        color: selected ? AppColors.primaryTeal : Colors.transparent,
        borderRadius: BorderRadius.circular(AppLayout.radiusSm),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppLayout.radiusSm),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppLayout.radiusSm),
              border: selected
                  ? const Border(
                      left: BorderSide(color: AppColors.mutedGold, width: 3),
                    )
                  : null,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 19,
                  color:
                      selected ? AppColors.softGold : AppColors.backgroundCream,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: AppColors.backgroundCream,
                      fontSize: 13.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sidebarGroup({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        leading: Icon(icon, size: 19, color: AppColors.backgroundCream),
        title: Text(
          title,
          style: const TextStyle(
            color: AppColors.backgroundCream,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconColor: AppColors.mutedGold,
        collapsedIconColor: AppColors.softGold,
        tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
        childrenPadding: const EdgeInsets.only(left: 14, right: 8, bottom: 4),
        children: children,
      ),
    );
  }

  Widget _sidebarSubItem({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.5),
      child: Material(
        color: selected ? AppColors.primaryTeal : Colors.transparent,
        borderRadius: BorderRadius.circular(7),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(7),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(7),
              border: selected
                  ? const Border(
                      left: BorderSide(color: AppColors.mutedGold, width: 2.5),
                    )
                  : null,
            ),
            child: Row(
              children: [
                Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.mutedGold
                        : AppColors.softGold.withValues(alpha: 0.6),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: AppColors.backgroundCream,
                      fontSize: 12.8,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentWorkspace() {
    final route = widget.appState.currentRoute;
    switch (route) {
      case AppRouteId.dashboard:
        return HomeDashboard(appState: widget.appState);
      case AppRouteId.company:
        return CompanyScreen(appState: widget.appState);
      case AppRouteId.appSettings:
        return AppSettingsScreen(appState: widget.appState);
      default:
        return PlaceholderWorkspaceScreen(
          appState: widget.appState,
          routeId: route,
        );
    }
  }
}
