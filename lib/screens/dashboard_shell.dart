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
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _sidebarScrollController = ScrollController();
  bool _sidebarCollapsed = false;

  @override
  void dispose() {
    _sidebarScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= AppLayout.desktopBreakpoint;
    final current = widget.appState.currentRoute;

    // Prompt 2: Company and App Settings take the entire screen without left sidebar
    final bool isTopBarFullScreen =
        current == AppRouteId.company || current == AppRouteId.appSettings;
    final bool showSidebar = !isTopBarFullScreen;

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
            // Top Floating Bar
            _buildTopFloatingBar(
              isDesktop: isDesktop,
              screenWidth: screenWidth,
              showMobileMenuButton: showSidebar && !isDesktop,
            ),

            // Body: Collapsible Scrollable Left Sidebar (Desktop) + Main Workspace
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
                              width: _sidebarCollapsed
                                  ? 0
                                  : AppLayout.sidebarWidth,
                              child: ClipRect(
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

                        // Prompt 3: Top-right collapse button on left menu bar edge
                        AnimatedPositioned(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeInOut,
                          top: 14,
                          left: _sidebarCollapsed
                              ? 6
                              : AppLayout.sidebarWidth - 15,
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
          // TOP-LEFT: Mobile drawer button + Company + App Settings
          Expanded(
            flex: 4,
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

          // TOP-RIGHT: Clickable App Name always navigates to Dashboard (Prompt 2)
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
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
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
          // Active Company Selector at top of left sidebar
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

          // Smoothly Scrollable Left Menu Items across all devices (Prompt 2 & 3)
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

                  // 1. Accounts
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

                  // 2. Data Entry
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

                  // 3. Fund Flow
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

                  // 4. Label Print
                  _sidebarLeafItem(
                    label: 'Label Print',
                    icon: Icons.qr_code_2_rounded,
                    selected: current == AppRouteId.labelPrint,
                    onTap: () => openRoute(AppRouteId.labelPrint),
                  ),

                  // 5. Prescription
                  _sidebarLeafItem(
                    label: 'Prescription',
                    icon: Icons.medical_information_outlined,
                    selected: current == AppRouteId.prescription,
                    onTap: () => openRoute(AppRouteId.prescription),
                  ),

                  // 6. Purchases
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

                  // 7. Sales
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

          // Footer Logged-In User Strip: Email Id + Sign Out button (Prompt 2)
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
