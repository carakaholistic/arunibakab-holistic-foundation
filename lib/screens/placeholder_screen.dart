import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class PlaceholderWorkspaceScreen extends StatelessWidget {
  final AppState appState;
  final AppRouteId routeId;

  const PlaceholderWorkspaceScreen({
    super.key,
    required this.appState,
    required this.routeId,
  });

  @override
  Widget build(BuildContext context) {
    final meta = kRouteMeta[routeId]!;
    final activeCompany = appState.activeCompany;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
                  Icons.layers_outlined,
                  color: AppColors.primaryTeal,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${meta.section}  ›  ${meta.title}',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        activeCompany != null
                            ? 'Linked Database: ${activeCompany.businessName} (Google Drive)'
                            : 'Select or register a Company in the top-left Company menu to link this module.',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // Blank Development Area ready for Phase 2 modules
          Container(
            constraints: const BoxConstraints(minHeight: 360),
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppColors.surfaceSage.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.cardBorder, width: 1.2),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 78,
                  height: 78,
                  decoration: BoxDecoration(
                    color: AppColors.backgroundCream,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.mutedGold, width: 1.8),
                  ),
                  child: const Icon(
                    Icons.construction_rounded,
                    size: 36,
                    color: AppColors.primaryTeal,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  '${meta.title} — Module Workspace',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 540),
                  child: Text(
                    meta.phaseNote,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AppColors.textMuted,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: () => appState.navigateTo(AppRouteId.dashboard),
                  icon: const Icon(Icons.dashboard_outlined, size: 18),
                  label: const Text('Return to Dashboard'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
