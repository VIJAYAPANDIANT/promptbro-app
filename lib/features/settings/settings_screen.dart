import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/prefs_service.dart';
import '../../data/repositories/prompt_repository.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      backgroundColor: const Color(AppColors.background),
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: const Color(AppColors.background),
        surfaceTintColor: Colors.transparent,
      ),
      body: ListView(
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
              const Divider(height: 1, color: Color(AppColors.divider)),
              _ThemeOption(
                label: 'Light Mode',
                icon: Icons.light_mode_outlined,
                selected: themeMode == ThemeMode.light,
                onTap: () => ref.read(themeModeProvider.notifier).setTheme(ThemeMode.light),
              ),
              const Divider(height: 1, color: Color(AppColors.divider)),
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
                leading: const Icon(Icons.delete_sweep_outlined, color: Colors.white),
                title: const Text('Clear Search History', style: TextStyle(color: Colors.white)),
                subtitle: const Text('Remove all recent searches', style: TextStyle(color: Color(AppColors.textSecondary), fontSize: 12)),
                onTap: () {
                  ref.read(promptRepositoryProvider).clearRecentSearches();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Search history cleared')),
                  );
                },
              ),
              const Divider(height: 1, color: Color(AppColors.divider)),
              ListTile(
                leading: const Icon(Icons.restore_outlined, color: Color(AppColors.error)),
                title: const Text('Reset App Data', style: TextStyle(color: Color(AppColors.error))),
                subtitle: const Text('Clears all saved, liked, and collections', style: TextStyle(color: Color(AppColors.textSecondary), fontSize: 12)),
                onTap: () => _showResetDialog(context, ref),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // About section
          const _SectionHeader(title: 'About'),
          const _SettingsCard(
            children: [
              ListTile(
                leading: Icon(Icons.info_outline, color: Colors.white),
                title: Text('Version', style: TextStyle(color: Colors.white)),
                trailing: Text(
                  AppConstants.version,
                  style: TextStyle(color: Color(AppColors.textSecondary)),
                ),
              ),
              Divider(height: 1, color: Color(AppColors.divider)),
              ListTile(
                leading: Icon(Icons.auto_awesome_outlined, color: Colors.white),
                title: Text('PromptBro', style: TextStyle(color: Colors.white)),
                subtitle: Text(
                  AppConstants.tagline,
                  style: TextStyle(color: Color(AppColors.textSecondary), fontSize: 12),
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
                const Text('PromptBro', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                const Text(AppConstants.tagline, style: TextStyle(color: Color(AppColors.textMuted), fontSize: 12)),
              ],
            ),
          ).animate().fadeIn(duration: 600.ms),

          const SizedBox(height: 40),
        ],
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
              if (ctx.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('App data reset successfully')),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(AppColors.error)),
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
        style: const TextStyle(
          color: Color(AppColors.textMuted),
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
    return Container(
      decoration: BoxDecoration(
        color: const Color(AppColors.surface),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(AppColors.divider)),
      ),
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
      leading: Icon(icon, color: selected ? const Color(AppColors.primary) : Colors.white),
      title: Text(
        label,
        style: TextStyle(
          color: selected ? const Color(AppColors.primary) : Colors.white,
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
