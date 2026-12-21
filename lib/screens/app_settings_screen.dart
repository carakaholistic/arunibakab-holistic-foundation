import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class AppSettingsScreen extends StatelessWidget {
  final AppState appState;

  const AppSettingsScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    final activeCompany = appState.activeCompany;
    final companyTitle = activeCompany?.businessName ?? 'No Company Selected';
    final isAdmin = appState.isMasterAdmin;
    final syncTime = appState.lastSyncedAt;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Header of App Settings — Displays Company Name + "Admin" Badge for Admin login
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.primaryTeal,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.mutedGold, width: 1.8),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'App Settings',
                      style: TextStyle(
                        color: AppColors.softGold,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 10,
                      runSpacing: 6,
                      children: [
                        Text(
                          companyTitle,
                          style: const TextStyle(
                            color: AppColors.backgroundCream,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (isAdmin)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.mutedGold,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.backgroundCream,
                                width: 1,
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.verified_user_rounded,
                                  size: 14,
                                  color: AppColors.deepTeal,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Admin',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.deepTeal,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else if (activeCompany != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceSage,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              activeCompany.userRole,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Signed in as: ${appState.userEmail}',
                      style: const TextStyle(
                        color: AppColors.backgroundCream,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: appState.syncing ? null : appState.syncNow,
                      icon: const Icon(
                        Icons.sync_rounded,
                        size: 18,
                        color: AppColors.backgroundCream,
                      ),
                      label: Text(
                        appState.syncing ? 'Syncing...' : 'Sync Drive Now',
                        style: const TextStyle(color: AppColors.backgroundCream),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.mutedGold),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: appState.logout,
                      icon: const Icon(Icons.logout_rounded, size: 18),
                      label: const Text('Sign Out'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.deepTeal,
                        foregroundColor: AppColors.backgroundCream,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Cloud Sync & Security Summary Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surfaceSage,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      color: AppColors.primaryTeal,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Cloud Sync & Security Status',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Google Drive Database Sync: Active (${syncTime != null ? 'Last synced at ${syncTime.hour.toString().padLeft(2, '0')}:${syncTime.minute.toString().padLeft(2, '0')}' : 'Ready'})',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  '7-Layer Protection: Constant Admin lock, strict email allowlist, OTP lockout, salted/peppered SHA-256 sessions, audit logging, and Cloudflare Worker Shield.',
                  style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Blank Upcoming Phase 2 Settings Area
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppColors.surfaceSage.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.tune_rounded,
                  size: 44,
                  color: AppColors.primaryTeal,
                ),
                SizedBox(height: 12),
                Text(
                  'Additional App Settings — Scheduled for Phase 2',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'This workspace is reserved for WhatsApp Invoice message templates, Gemini Vision Prescription OCR configuration, Thermal/A4 Medicine Label sizing, and direct download links for the Android (.APK) and Windows (.EXE) apps.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
