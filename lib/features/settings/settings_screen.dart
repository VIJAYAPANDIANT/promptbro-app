import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/prefs_service.dart';
import '../../core/utils/extensions.dart';
import '../../data/repositories/prompt_repository.dart';
import '../collections/collections_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: context.bgColor,
        surfaceTintColor: Colors.transparent,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(16),
        children: [
          // Theme section
          const _SectionHeader(title: 'Appearance'),
          _SettingsCard(
            children: [
              _ThemeOption(
                label: 'Dark Mode',
                icon: Icons.dark_mode_outlined,
                selected: themeMode == ThemeMode.dark,
                onTap: () => ref.read(themeModeProvider.notifier).setTheme(ThemeMode.dark),
              ),
              Divider(height: 1, color: context.dividerColor),
              _ThemeOption(
                label: 'Light Mode',
                icon: Icons.light_mode_outlined,
                selected: themeMode == ThemeMode.light,
                onTap: () => ref.read(themeModeProvider.notifier).setTheme(ThemeMode.light),
              ),
              Divider(height: 1, color: context.dividerColor),
              _ThemeOption(
                label: 'System Default',
                icon: Icons.brightness_auto_outlined,
                selected: themeMode == ThemeMode.system,
                onTap: () => ref.read(themeModeProvider.notifier).setTheme(ThemeMode.system),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Data section
          const _SectionHeader(title: 'Data'),
          _SettingsCard(
            children: [
              ListTile(
                leading: Icon(Icons.delete_sweep_outlined, color: context.textPrimaryColor),
                title: Text('Clear Search History', style: TextStyle(color: context.textPrimaryColor)),
                subtitle: Text('Remove all recent searches', style: TextStyle(color: context.textSecondaryColor, fontSize: 12)),
                onTap: () {
                  ref.read(promptRepositoryProvider).clearRecentSearches();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Search history cleared')),
                  );
                },
              ),
              Divider(height: 1, color: context.dividerColor),
              ListTile(
                leading: const Icon(Icons.restore_outlined, color: Color(AppColors.error)),
                title: const Text('Reset App Data', style: TextStyle(color: Color(AppColors.error))),
                subtitle: Text('Clears all saved, liked, and collections', style: TextStyle(color: context.textSecondaryColor, fontSize: 12)),
                onTap: () => _showResetDialog(context, ref),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // About section
          const _SectionHeader(title: 'About'),
          _SettingsCard(
            children: [
              ListTile(
                leading: Icon(Icons.info_outline, color: context.textPrimaryColor),
                title: Text('Version', style: TextStyle(color: context.textPrimaryColor)),
                trailing: Text(
                  AppConstants.version,
                  style: TextStyle(color: context.textSecondaryColor),
                ),
              ),
              Divider(height: 1, color: context.dividerColor),
              ListTile(
                leading: Icon(Icons.auto_awesome_outlined, color: context.textPrimaryColor),
                title: Text('PromptBro', style: TextStyle(color: context.textPrimaryColor)),
                subtitle: Text(
                  AppConstants.tagline,
                  style: TextStyle(color: context.textSecondaryColor, fontSize: 12),
                ),
              ),
            ],
          ),

          const SizedBox(height: 40),

          // Footer
          Center(
            child: Column(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Center(
                    child: Text('PB', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                  ),
                ),
                const SizedBox(height: 10),
                Text('PromptBro', style: TextStyle(color: context.textPrimaryColor, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(AppConstants.tagline, style: TextStyle(color: context.textMutedColor, fontSize: 12)),
              ],
            ),
          ).animate().fadeIn(duration: 600.ms),

          const SizedBox(height: 40),
        ],
      ),
    ),
  ),
);
  }

  void _showResetDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset App Data'),
        content: const Text('This will clear all saved prompts, liked prompts, collections, and search history. This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await ref.read(promptRepositoryProvider).clearAllData();
              await ref.read(promptCopyCountsProvider.notifier).clear();
              ref.read(savedPromptIdsProvider.notifier).clear();
              ref.read(likedPromptIdsProvider.notifier).clear();
              ref.read(recentlyViewedIdsProvider.notifier).clear();
              ref.read(collectionsNotifierProvider.notifier).refresh();
              if (ctx.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('App data reset successfully')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(AppColors.error),
              foregroundColor: Colors.white,
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: context.textMutedColor,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: context.dividerColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: selected ? const Color(AppColors.primary) : context.textPrimaryColor),
      title: Text(
        label,
        style: TextStyle(
          color: selected ? const Color(AppColors.primary) : context.textPrimaryColor,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
      trailing: selected
          ? const Icon(Icons.check_circle, color: Color(AppColors.primary))
          : null,
      onTap: onTap,
    );
  }
}
