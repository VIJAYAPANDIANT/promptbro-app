import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/prompt_model.dart';
import '../../data/repositories/prompt_repository.dart';

class PromptCard extends ConsumerWidget {
  final PromptModel prompt;
  final int index;

  const PromptCard({
    super.key,
    required this.prompt,
    required this.index,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSaved = ref.watch(savedStateCardProvider(prompt.id));
    // Vary heights for masonry effect
    final heights = [180.0, 240.0, 200.0, 260.0, 220.0, 280.0, 190.0, 250.0];
    final imageHeight = heights[index % heights.length];

    return GestureDetector(
      onTap: () => context.push('/prompt/${prompt.id}'),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(AppColors.surface),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(AppColors.divider), width: 0.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Stack(
              children: [
                Hero(
                  tag: 'prompt_image_${prompt.id}',
                  child: Image.network(
                    prompt.image,
                    height: imageHeight,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: imageHeight,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: _gradientForCategory(prompt.category),
                        ),
                      ),
                      child: const Center(
                        child: Icon(Icons.auto_awesome, color: Colors.white54, size: 40),
                      ),
                    ),
                  ),
                ),
                // Category badge
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0x99000000),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Text(
                      prompt.category,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                // Save button
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () {
                      final repo = ref.read(promptRepositoryProvider);
                      if (isSaved) {
                        repo.unsavePrompt(prompt.id);
                      } else {
                        repo.savePrompt(prompt.id);
                      }
                      ref.read(savedStateCardProvider(prompt.id).notifier).state = !isSaved;
                    },
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: isSaved
                            ? const Color(AppColors.primary)
                            : const Color(0x80000000),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isSaved ? Icons.bookmark : Icons.bookmark_border,
                        color: Colors.white,
                        size: 16,
                      ),
                    ).animate(target: isSaved ? 1 : 0)
                        .scale(begin: const Offset(1, 1), end: const Offset(1.2, 1.2), duration: 100.ms)
                        .then()
                        .scale(begin: const Offset(1.2, 1.2), end: const Offset(1, 1)),
                  ),
                ),
              ],
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    prompt.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.favorite, size: 12, color: Color(AppColors.textMuted)),
                      const SizedBox(width: 3),
                      Text(
                        _formatNumber(prompt.likes),
                        style: const TextStyle(
                          color: Color(AppColors.textSecondary),
                          fontSize: 11,
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.copy, size: 12, color: Color(AppColors.textMuted)),
                      const SizedBox(width: 3),
                      Text(
                        _formatNumber(prompt.copies),
                        style: const TextStyle(
                          color: Color(AppColors.textSecondary),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Color> _gradientForCategory(String category) {
    final map = {
      'Cinematic': [const Color(0xFF6366F1), const Color(0xFF4F46E5)],
      'Portrait': [const Color(0xFF8B5CF6), const Color(0xFF7C3AED)],
      'Product Photography': [const Color(0xFFEC4899), const Color(0xFFDB2777)],
      'Architecture': [const Color(0xFFF97316), const Color(0xFFEA580C)],
      'Fashion': [const Color(0xFF14B8A6), const Color(0xFF0D9488)],
      'Luxury Cars': [const Color(0xFF3B82F6), const Color(0xFF2563EB)],
      'Real Estate': [const Color(0xFF22C55E), const Color(0xFF16A34A)],
      'Food': [const Color(0xFFEAB308), const Color(0xFFCA8A04)],
      'Anime': [const Color(0xFFEF4444), const Color(0xFFDC2626)],
      'Flutter': [const Color(0xFF3B82F6), const Color(0xFF06B6D4)],
      'React': [const Color(0xFF06B6D4), const Color(0xFF0891B2)],
    };
    return map[category] ?? [const Color(0xFF6366F1), const Color(0xFF8B5CF6)];
  }

  String _formatNumber(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}k';
    return '$n';
  }
}

// Per-card saved state provider
final savedStateCardProvider = StateProvider.family<bool, String>((ref, id) {
  return ref.read(promptRepositoryProvider).isPromptSaved(id);
});
