import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/prefs_service.dart';
import '../../core/utils/extensions.dart';
import '../../data/models/prompt_model.dart';
import '../../data/repositories/prompt_repository.dart';
import 'prompt_image.dart';

class PromptCard extends ConsumerWidget {
  final PromptModel prompt;
  final int index;
  final VoidCallback? onRemoveFromCollection;

  const PromptCard({
    super.key,
    required this.prompt,
    required this.index,
    this.onRemoveFromCollection,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSaved = ref.watch(
      savedPromptIdsProvider.select((ids) => ids.contains(prompt.id)),
    );
    final isLiked = ref.watch(
      likedPromptIdsProvider.select((ids) => ids.contains(prompt.id)),
    );
    final extraCopies = ref.watch(
      promptCopyCountsProvider.select((counts) => counts[prompt.id] ?? 0),
    );
    final likeCount = prompt.likes + (isLiked ? 1 : 0);
    final copyCount = prompt.copies + extraCopies;

    // Vary heights for masonry effect
    final heights = [180.0, 240.0, 200.0, 260.0, 220.0, 280.0, 190.0, 250.0];
    final imageHeight = heights[index % heights.length];

    return GestureDetector(
      onTap: () => context.push('/prompt/${prompt.id}'),
      child: Container(
        decoration: BoxDecoration(
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.dividerColor, width: 0.5),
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
                  child: PromptImage(
                    imageUrl: prompt.image,
                    category: prompt.category,
                    height: imageHeight,
                    width: double.infinity,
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
                // Save or remove button
                Positioned(
                  top: 8,
                  right: 8,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (onRemoveFromCollection != null) ...[
                        GestureDetector(
                          onTap: onRemoveFromCollection,
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: const BoxDecoration(
                              color: Color(0xB3EF4444),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      GestureDetector(
                        onTap: () => ref
                            .read(savedPromptIdsProvider.notifier)
                            .toggle(prompt.id),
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
                        )
                            .animate(target: isSaved ? 1 : 0)
                            .scale(
                              begin: const Offset(1, 1),
                              end: const Offset(1.2, 1.2),
                              duration: 100.ms,
                            )
                            .then()
                            .scale(
                              begin: const Offset(1.2, 1.2),
                              end: const Offset(1, 1),
                            ),
                      ),
                    ],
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
                    style: TextStyle(
                      color: context.textPrimaryColor,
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
                      Icon(
                        Icons.favorite,
                        size: 12,
                        color: isLiked
                            ? const Color(AppColors.error)
                            : context.textMutedColor,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        likeCount.formatted,
                        style: TextStyle(
                          color: context.textSecondaryColor,
                          fontSize: 11,
                        ),
                      ),
                      const Spacer(),
                      Icon(Icons.copy, size: 12, color: context.textMutedColor),
                      const SizedBox(width: 3),
                      Text(
                        copyCount.formatted,
                        style: TextStyle(
                          color: context.textSecondaryColor,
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
}
