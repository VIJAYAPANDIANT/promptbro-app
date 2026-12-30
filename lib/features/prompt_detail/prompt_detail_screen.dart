import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/prefs_service.dart';
import '../../core/utils/extensions.dart';
import '../../data/models/prompt_model.dart';
import '../../data/repositories/prompt_repository.dart';
import '../../data/models/collection_model.dart';
import '../../shared/widgets/collection_cover_image.dart';
import '../../shared/widgets/prompt_image.dart';
import '../collections/collections_screen.dart';
import 'package:uuid/uuid.dart';

final promptDetailProvider = FutureProvider.family<PromptModel?, String>((ref, id) async {
  return ref.read(promptRepositoryProvider).getPromptById(id);
});

class PromptDetailScreen extends ConsumerStatefulWidget {
  final String promptId;
  const PromptDetailScreen({super.key, required this.promptId});

  @override
  ConsumerState<PromptDetailScreen> createState() => _PromptDetailScreenState();
}

class _PromptDetailScreenState extends ConsumerState<PromptDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        ref.read(recentlyViewedIdsProvider.notifier).record(widget.promptId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final promptAsync = ref.watch(promptDetailProvider(widget.promptId));
    final isSaved = ref.watch(
      savedPromptIdsProvider.select((ids) => ids.contains(widget.promptId)),
    );
    final isLiked = ref.watch(
      likedPromptIdsProvider.select((ids) => ids.contains(widget.promptId)),
    );

    return promptAsync.when(
      loading: () => Scaffold(
        backgroundColor: context.bgColor,
        body: const Center(child: CircularProgressIndicator(color: Color(AppColors.primary))),
      ),
      error: (_, __) => Scaffold(
        backgroundColor: context.bgColor,
        body: Center(child: Text('Prompt not found', style: TextStyle(color: context.textPrimaryColor))),
      ),
      data: (prompt) {
        if (prompt == null) {
          return Scaffold(
            backgroundColor: context.bgColor,
            body: Center(child: Text('Not found', style: TextStyle(color: context.textPrimaryColor))),
          );
        }
        return _PromptDetailBody(
          prompt: prompt,
          isSaved: isSaved,
          isLiked: isLiked,
        );
      },
    );
  }
}

class _PromptDetailBody extends ConsumerWidget {
  final PromptModel prompt;
  final bool isSaved;
  final bool isLiked;

  const _PromptDetailBody({
    required this.prompt,
    required this.isSaved,
    required this.isLiked,
  });

  void _copyPrompt(BuildContext context, WidgetRef ref) {
    Clipboard.setData(ClipboardData(text: prompt.prompt));
    ref.read(promptCopyCountsProvider.notifier).increment(prompt.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Color(AppColors.accent)),
            const SizedBox(width: 10),
            Text(
              'Prompt copied successfully!',
              style: TextStyle(color: context.textPrimaryColor),
            ),
          ],
        ),
        backgroundColor: context.surfaceColor,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _sharePrompt() {
    Share.share(
      '${prompt.title}\n\n${prompt.prompt}\n\nDiscover more at PromptBro!',
      subject: prompt.title,
    );
  }

  void _showAddToCollection(BuildContext context, WidgetRef ref) {
    final collections = ref.read(promptRepositoryProvider).getCollections();
    showModalBottomSheet(
      context: context,
      backgroundColor: context.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _CollectionSheet(
        prompt: prompt,
        collections: collections,
        ref: ref,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final extraCopies = ref.watch(
      promptCopyCountsProvider.select((counts) => counts[prompt.id] ?? 0),
    );
    final likeCount = prompt.likes + (isLiked ? 1 : 0);
    final copyCount = prompt.copies + extraCopies;

    return Scaffold(
      backgroundColor: context.bgColor,
      body: CustomScrollView(
        slivers: [
          // Hero image app bar
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: context.bgColor,
            surfaceTintColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'prompt_image_${prompt.id}',
                child: PromptImage(
                  imageUrl: prompt.image,
                  category: prompt.category,
                  fallbackIconSize: 80,
                ),
              ),
            ),
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: Colors.black54,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
                  onPressed: () => context.pop(),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: CircleAvatar(
                  backgroundColor: Colors.black54,
                  child: IconButton(
                    icon: const Icon(Icons.share_outlined, color: Colors.white, size: 20),
                    onPressed: _sharePrompt,
                  ),
                ),
              ),
            ],
          ),

          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: context.contentMaxWidth),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  // Category chip + likes
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0x266366F1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0x4D6366F1)),
                        ),
                        child: Text(
                          prompt.category,
                          style: const TextStyle(
                            color: Color(AppColors.primary),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.favorite,
                        size: 16,
                        color: isLiked
                            ? const Color(AppColors.error)
                            : context.textMutedColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$likeCount',
                        style: TextStyle(color: context.textSecondaryColor, fontSize: 14),
                      ),
                      const SizedBox(width: 12),
                      Icon(Icons.copy, size: 16, color: context.textMutedColor),
                      const SizedBox(width: 4),
                      Text(
                        '$copyCount',
                        style: TextStyle(color: context.textSecondaryColor, fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Title
                  Text(
                    prompt.title,
                    style: TextStyle(
                      color: context.textPrimaryColor,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      height: 1.3,
                    ),
                  ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2),

                  const SizedBox(height: 12),

                  // Description
                  Text(
                    prompt.description,
                    style: TextStyle(
                      color: context.textSecondaryColor,
                      fontSize: 15,
                      height: 1.6,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Tags
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: prompt.tags.map((tag) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: context.chipBgColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '#$tag',
                        style: TextStyle(
                          color: context.textSecondaryColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    )).toList(),
                  ),

                  const SizedBox(height: 28),

                  // Prompt content box
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D1117),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(AppColors.divider)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header bar
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: const BoxDecoration(
                            color: Color(AppColors.surface),
                            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                          ),
                          child: Row(
                            children: [
                              // Traffic light dots
                              ...['#EF4444', '#EAB308', '#22C55E'].map((c) => Container(
                                width: 12,
                                height: 12,
                                margin: const EdgeInsets.only(right: 6),
                                decoration: BoxDecoration(
                                  color: Color(int.parse(c.replaceFirst('#', '0xFF'))),
                                  shape: BoxShape.circle,
                                ),
                              )),
                              const SizedBox(width: 8),
                              const Text(
                                'prompt.txt',
                                style: TextStyle(
                                  color: Color(AppColors.textSecondary),
                                  fontSize: 12,
                                  fontFamily: 'monospace',
                                ),
                              ),
                              const Spacer(),
                              GestureDetector(
                                onTap: () => _copyPrompt(context, ref),
                                child: const Row(
                                  children: [
                                    Icon(Icons.copy, size: 14, color: Color(AppColors.primary)),
                                    SizedBox(width: 4),
                                    Text(
                                      'Copy',
                                      style: TextStyle(
                                        color: Color(AppColors.primary),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Prompt text
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: SelectableText(
                            prompt.prompt,
                            style: const TextStyle(
                              color: Color(0xFF7DD3FC),
                              fontSize: 13,
                              height: 1.7,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Action buttons
                  Row(
                    children: [
                      // Copy button (primary)
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: () => _copyPrompt(context, ref),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(AppColors.primary),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.copy, size: 18),
                          label: const Text(
                            'Copy Prompt',
                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Save button
                      _ActionButton(
                        icon: isSaved ? Icons.bookmark : Icons.bookmark_border,
                        color: isSaved ? const Color(AppColors.primary) : context.surfaceColor,
                        iconColor: isSaved ? Colors.white : context.textSecondaryColor,
                        onTap: () => ref
                            .read(savedPromptIdsProvider.notifier)
                            .toggle(prompt.id),
                      ),
                      const SizedBox(width: 10),
                      // Like button
                      _ActionButton(
                        icon: isLiked ? Icons.favorite : Icons.favorite_border,
                        color: isLiked ? const Color(0xFFEF4444) : context.surfaceColor,
                        iconColor: isLiked ? Colors.white : context.textSecondaryColor,
                        onTap: () => ref
                            .read(likedPromptIdsProvider.notifier)
                            .toggle(prompt.id),
                      ),
                      const SizedBox(width: 10),
                      // Add to collection
                      _ActionButton(
                        icon: Icons.add_to_photos_outlined,
                        color: context.surfaceColor,
                        iconColor: context.textSecondaryColor,
                        onTap: () => _showAddToCollection(context, ref),
                      ),
                    ],
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  ),
);
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color iconColor;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.color,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: context.dividerColor),
        ),
        child: Icon(icon, color: iconColor, size: 22),
      ),
    );
  }
}

class _CollectionSheet extends ConsumerStatefulWidget {
  final PromptModel prompt;
  final List<CollectionModel> collections;
  final WidgetRef ref;

  const _CollectionSheet({
    required this.prompt,
    required this.collections,
    required this.ref,
  });

  @override
  ConsumerState<_CollectionSheet> createState() => _CollectionSheetState();
}

class _CollectionSheetState extends ConsumerState<_CollectionSheet> {
  final _nameController = TextEditingController();
  bool _creating = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20, right: 20, top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Add to Collection',
            style: TextStyle(color: context.textPrimaryColor, fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),

          if (_creating) ...[
            TextField(
              controller: _nameController,
              autofocus: true,
              style: TextStyle(color: context.textPrimaryColor),
              decoration: const InputDecoration(hintText: 'Collection name'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      if (_nameController.text.trim().isNotEmpty) {
                        final col = CollectionModel(
                          id: const Uuid().v4(),
                          name: _nameController.text.trim(),
                          description: '',
                          promptIds: [widget.prompt.id],
                          createdAt: DateTime.now().toIso8601String(),
                          updatedAt: DateTime.now().toIso8601String(),
                          coverImage: widget.prompt.image,
                        );
                        widget.ref.read(promptRepositoryProvider).saveCollection(col);
                        widget.ref.read(collectionsNotifierProvider.notifier).refresh();
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Added to new collection!')),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(AppColors.primary),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Create & Add'),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => setState(() => _creating = false),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ] else ...[
            ListTile(
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0x266366F1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0x4D6366F1)),
                ),
                child: const Icon(Icons.add, color: Color(AppColors.primary)),
              ),
              title: Text('New Collection', style: TextStyle(color: context.textPrimaryColor, fontWeight: FontWeight.w600)),
              onTap: () => setState(() => _creating = true),
              contentPadding: EdgeInsets.zero,
            ),
            Divider(color: context.dividerColor),
            ...widget.collections.map((col) => ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: CollectionCoverImage(
                    imageSource: col.coverImage,
                    iconSize: 20,
                  ),
                ),
              ),
              title: Text(col.name, style: TextStyle(color: context.textPrimaryColor, fontWeight: FontWeight.w600)),
              subtitle: Text('${col.promptIds.length} prompts', style: TextStyle(color: context.textSecondaryColor, fontSize: 12)),
              onTap: () {
                widget.ref.read(promptRepositoryProvider).addPromptToCollection(col.id, widget.prompt.id);
                widget.ref.read(collectionsNotifierProvider.notifier).refresh();
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Added to ${col.name}!')),
                );
              },
              contentPadding: EdgeInsets.zero,
            )),
          ],
        ],
      ),
    );
  }
}
