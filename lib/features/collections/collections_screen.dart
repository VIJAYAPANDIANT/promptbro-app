import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/extensions.dart';
import '../../data/models/collection_model.dart';
import '../../data/repositories/prompt_repository.dart';
import '../../shared/widgets/collection_cover_image.dart';
import 'collection_dialogs.dart';

final collectionsNotifierProvider =
    StateNotifierProvider<CollectionsNotifier, List<CollectionModel>>((ref) {
  final repo = ref.read(promptRepositoryProvider);
  return CollectionsNotifier(repo);
});

class CollectionsNotifier extends StateNotifier<List<CollectionModel>> {
  final PromptRepository _repo;

  CollectionsNotifier(this._repo) : super(_repo.getCollections());

  void refresh() => state = _repo.getCollections();

  void create(String name, String description, {String? coverImage}) {
    final trimmedCover = coverImage?.trim();
    final col = CollectionModel(
      id: const Uuid().v4(),
      name: name,
      description: description,
      promptIds: [],
      createdAt: DateTime.now().toIso8601String(),
      updatedAt: DateTime.now().toIso8601String(),
      coverImage:
          (trimmedCover == null || trimmedCover.isEmpty) ? null : trimmedCover,
    );
    _repo.saveCollection(col);
    refresh();
  }

  void delete(String id) {
    _repo.deleteCollection(id);
    refresh();
  }

  void rename(String id, String newName) {
    final col = _repo.getCollections().firstWhere((c) => c.id == id);
    final updated = col.copyWith(
      name: newName,
      updatedAt: DateTime.now().toIso8601String(),
    );
    _repo.saveCollection(updated);
    refresh();
  }

  void updateCoverImage(String id, String? coverImage) {
    final col = _repo.getCollections().firstWhere((c) => c.id == id);
    final trimmed = coverImage?.trim();
    final clear = trimmed == null || trimmed.isEmpty;
    final updated = col.copyWith(
      coverImage: clear ? null : trimmed,
      clearCoverImage: clear,
      updatedAt: DateTime.now().toIso8601String(),
    );
    _repo.saveCollection(updated);
    refresh();
  }

  void removePrompt(String collectionId, String promptId) {
    _repo.removePromptFromCollection(collectionId, promptId);
    refresh();
  }
}

class CollectionsScreen extends ConsumerWidget {
  const CollectionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collections = ref.watch(collectionsNotifierProvider);

    return Scaffold(
      backgroundColor: context.bgColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              child: Row(
                children: [
                  Text(
                    'Collections',
                    style: TextStyle(
                      color: context.textPrimaryColor,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'New Collection',
                    onPressed: () => _showCreateDialog(context, ref),
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(AppColors.primary),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.add, color: Colors.white, size: 18),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: collections.isEmpty
                  ? _buildEmpty(context, ref)
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 100),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: context.compactGridColumns,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.9,
                      ),
                      itemCount: collections.length,
                      itemBuilder: (context, index) {
                        final col = collections[index];
                        return _CollectionCard(
                          collection: col,
                          onOpen: () => context.push('/collection/${col.id}'),
                          onDelete: () => ref
                              .read(collectionsNotifierProvider.notifier)
                              .delete(col.id),
                          onRename: (name) => ref
                              .read(collectionsNotifierProvider.notifier)
                              .rename(col.id, name),
                          onChangeCover: (cover) => ref
                              .read(collectionsNotifierProvider.notifier)
                              .updateCoverImage(col.id, cover),
                        )
                            .animate(delay: Duration(milliseconds: index * 80))
                            .fadeIn(duration: 400.ms)
                            .scale(begin: const Offset(0.9, 0.9), curve: Curves.easeOut);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context, WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.collections_bookmark_outlined,
            size: 80,
            color: context.textMutedColor.withAlpha(100),
          ),
          const SizedBox(height: 20),
          Text(
            'No collections yet',
            style: TextStyle(
              color: context.textPrimaryColor,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create boards to organize your favorite prompts',
            style: TextStyle(color: context.textSecondaryColor, fontSize: 14),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _showCreateDialog(context, ref),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(AppColors.primary),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.add),
            label: const Text(
              'Create Collection',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  void _showCreateDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => CreateCollectionDialog(
        onCreate: (name, desc, coverImage) {
          ref.read(collectionsNotifierProvider.notifier).create(
                name,
                desc,
                coverImage: coverImage,
              );
        },
      ),
    );
  }
}

class _CollectionCard extends StatelessWidget {
  final CollectionModel collection;
  final VoidCallback onOpen;
  final VoidCallback onDelete;
  final ValueChanged<String> onRename;
  final ValueChanged<String?> onChangeCover;

  const _CollectionCard({
    required this.collection,
    required this.onOpen,
    required this.onDelete,
    required this.onRename,
    required this.onChangeCover,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onOpen,
      onLongPress: () => _showOptions(context),
      child: Container(
        decoration: BoxDecoration(
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: context.dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cover image area
            Expanded(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(18)),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CollectionCoverImage(imageSource: collection.coverImage),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: () => _showOptions(context),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: const BoxDecoration(
                            color: Color(0x80000000),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.more_vert,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    collection.name,
                    style: TextStyle(
                      color: context.textPrimaryColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${collection.promptIds.length} prompts',
                    style: TextStyle(
                      color: context.textSecondaryColor,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: context.dividerColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          ListTile(
            leading: Icon(Icons.image_outlined, color: context.textPrimaryColor),
            title: Text(
              'Change Cover Image',
              style: TextStyle(color: context.textPrimaryColor),
            ),
            onTap: () {
              Navigator.pop(ctx);
              showChangeCollectionCoverDialog(
                context: context,
                initialCover: collection.coverImage,
                onSave: onChangeCover,
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.edit_outlined, color: context.textPrimaryColor),
            title: Text(
              'Rename',
              style: TextStyle(color: context.textPrimaryColor),
            ),
            onTap: () {
              Navigator.pop(ctx);
              showRenameCollectionDialog(
                context: context,
                currentName: collection.name,
                onRename: onRename,
              );
            },
          ),
          ListTile(
            leading:
                const Icon(Icons.delete_outline, color: Color(AppColors.error)),
            title: const Text(
              'Delete',
              style: TextStyle(color: Color(AppColors.error)),
            ),
            onTap: () {
              Navigator.pop(ctx);
              onDelete();
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
