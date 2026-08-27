import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/prompt_model.dart';
import '../../data/repositories/prompt_repository.dart';
import '../../data/models/collection_model.dart';
import 'package:uuid/uuid.dart';

final promptDetailProvider = FutureProvider.family<PromptModel?, String>((ref, id) async {
  return ref.read(promptRepositoryProvider).getPromptById(id);
});

final savedStateProvider = StateProvider.family<bool, String>((ref, id) {
  return ref.read(promptRepositoryProvider).isPromptSaved(id);
});

final likedStateProvider = StateProvider.family<bool, String>((ref, id) {
  return ref.read(promptRepositoryProvider).isPromptLiked(id);
});

class PromptDetailScreen extends ConsumerWidget {
  final String promptId;
  const PromptDetailScreen({super.key, required this.promptId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final promptAsync = ref.watch(promptDetailProvider(promptId));
    final isSaved = ref.watch(savedStateProvider(promptId));
    final isLiked = ref.watch(likedStateProvider(promptId));

    // Track recently viewed
    ref.read(promptRepositoryProvider).addRecentlyViewed(promptId);

    return promptAsync.when(
      loading: () => const Scaffold(
        backgroundColor: Color(AppColors.background),
        body: Center(child: CircularProgressIndicator(color: Color(AppColors.primary))),
      ),
      error: (_, __) => const Scaffold(
        backgroundColor: Color(AppColors.background),
        body: Center(child: Text('Prompt not found', style: TextStyle(color: Colors.white))),
      ),
      data: (prompt) {
        if (prompt == null) {
          return const Scaffold(
            backgroundColor: Color(AppColors.background),
            body: Center(child: Text('Not found', style: TextStyle(color: Colors.white))),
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

  void _copyPrompt(BuildContext context) {
    Clipboard.setData(ClipboardData(text: prompt.prompt));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle, color: Color(AppColors.accent)),
            SizedBox(width: 10),
            Text('Prompt copied successfully!'),
          ],
        ),
        backgroundColor: const Color(AppColors.surface),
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
      backgroundColor: const Color(AppColors.surface),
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
    return Scaffold(
      backgroundColor: const Color(AppColors.background),
      body: CustomScrollView(
        slivers: [
          // Hero image app bar
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: const Color(AppColors.background),
            surfaceTintColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'prompt_image_${prompt.id}',
                child: Image.network(
                  prompt.image,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                      ),
                    ),
                    child: const Center(
                      child: Icon(Icons.auto_awesome, size: 80, color: Colors.white),
                    ),
                  ),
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
                      const Icon(Icons.favorite, size: 16, color: Color(AppColors.textMuted)),
                      const SizedBox(width: 4),
                      Text(
                        '${prompt.likes}',
                        style: const TextStyle(color: Color(AppColors.textSecondary), fontSize: 14),
                      ),
                      const SizedBox(width: 12),
                      const Icon(Icons.copy, size: 16, color: Color(AppColors.textMuted)),
                      const SizedBox(width: 4),
                      Text(
                        '${prompt.copies}',
                        style: const TextStyle(color: Color(AppColors.textSecondary), fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Title
                  Text(
                    prompt.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      height: 1.3,
                    ),
                  ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2),

                  const SizedBox(height: 12),

                  // Description
                  Text(
                    prompt.description,
                    style: const TextStyle(
                      color: Color(AppColors.textSecondary),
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
                        color: const Color(AppColors.chipBg),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '#$tag',
                        style: const TextStyle(
                          color: Color(AppColors.textSecondary),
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
                                onTap: () => _copyPrompt(context),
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
                          onPressed: () => _copyPrompt(context),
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
                        color: isSaved ? const Color(AppColors.primary) : const Color(AppColors.surface),
                        iconColor: isSaved ? Colors.white : const Color(AppColors.textSecondary),
                        onTap: () {
                          final repo = ref.read(promptRepositoryProvider);
                          if (isSaved) {
                            repo.unsavePrompt(prompt.id);
                          } else {
                            repo.savePrompt(prompt.id);
                          }
                          ref.read(savedStateProvider(prompt.id).notifier).state = !isSaved;
                        },
                      ),
                      const SizedBox(width: 10),
                      // Like button
                      _ActionButton(
                        icon: isLiked ? Icons.favorite : Icons.favorite_border,
                        color: isLiked ? const Color(0xFFEF4444) : const Color(AppColors.surface),
                        iconColor: isLiked ? Colors.white : const Color(AppColors.textSecondary),
                        onTap: () {
                          final repo = ref.read(promptRepositoryProvider);
                          if (isLiked) {
                            repo.unlikePrompt(prompt.id);
                          } else {
                            repo.likePrompt(prompt.id);
                          }
                          ref.read(likedStateProvider(prompt.id).notifier).state = !isLiked;
                        },
                      ),
                      const SizedBox(width: 10),
                      // Add to collection
                      _ActionButton(
                        icon: Icons.add_to_photos_outlined,
                        color: const Color(AppColors.surface),
                        iconColor: const Color(AppColors.textSecondary),
                        onTap: () => _showAddToCollection(context, ref),
                      ),
                    ],
                  ),

                  const SizedBox(height: 40),
                ],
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
          border: Border.all(color: const Color(AppColors.divider)),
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
          const Text(
            'Add to Collection',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),

          if (_creating) ...[
            TextField(
              controller: _nameController,
              autofocus: true,
              style: const TextStyle(color: Colors.white),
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
                        );
                        widget.ref.read(promptRepositoryProvider).saveCollection(col);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Added to new collection!')),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(AppColors.primary)),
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
              title: const Text('New Collection', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              onTap: () => setState(() => _creating = true),
              contentPadding: EdgeInsets.zero,
            ),
            const Divider(color: Color(AppColors.divider)),
            ...widget.collections.map((col) => ListTile(
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(AppColors.surface),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.collections_bookmark_outlined, color: Colors.white54),
              ),
              title: Text(col.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              subtitle: Text('${col.promptIds.length} prompts', style: const TextStyle(color: Colors.white54, fontSize: 12)),
              onTap: () {
                widget.ref.read(promptRepositoryProvider).addPromptToCollection(col.id, widget.prompt.id);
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
