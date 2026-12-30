import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/extensions.dart';
import '../../data/datasources/local_data_source.dart';
import '../../data/models/collection_model.dart';
import '../../data/models/prompt_model.dart';
import '../../shared/widgets/collection_cover_image.dart';
import '../../shared/widgets/prompt_card.dart';
import 'collection_dialogs.dart';
import 'collections_screen.dart';

final collectionDetailPromptsProvider = FutureProvider.autoDispose
    .family<List<PromptModel>, List<String>>((ref, ids) async {
  return ref.read(localDataSourceProvider).getPromptsByIds(ids);
});

/// Displays a collection board's cover, metadata, and assigned prompts.
class CollectionDetailScreen extends ConsumerWidget {
  final String collectionId;

  const CollectionDetailScreen({super.key, required this.collectionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collections = ref.watch(collectionsNotifierProvider);
    final CollectionModel? collection = collections
        .cast<CollectionModel?>()
        .firstWhere((c) => c?.id == collectionId, orElse: () => null);

    if (collection == null) {
      return Scaffold(
        backgroundColor: context.bgColor,
        appBar: AppBar(title: const Text('Collection')),
        body: Center(
          child: Text(
            'Collection not found',
            style: TextStyle(color: context.textSecondaryColor),
          ),
        ),
      );
    }

    final promptsAsync =
        ref.watch(collectionDetailPromptsProvider(collection.promptIds));

    return Scaffold(
      backgroundColor: context.bgColor,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: context.bgColor,
            surfaceTintColor: Colors.transparent,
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
                  child: PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: Colors.white, size: 20),
                    onSelected: (value) {
                      final notifier =
                          ref.read(collectionsNotifierProvider.notifier);
                      if (value == 'cover') {
                        showChangeCollectionCoverDialog(
                          context: context,
                          initialCover: collection.coverImage,
                          onSave: (cover) =>
                              notifier.updateCoverImage(collection.id, cover),
                        );
                      } else if (value == 'rename') {
                        showRenameCollectionDialog(
                          context: context,
                          currentName: collection.name,
                          onRename: (name) =>
                              notifier.rename(collection.id, name),
                        );
                      } else if (value == 'delete') {
                        notifier.delete(collection.id);
                        context.pop();
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'cover',
                        child: Text('Change Cover Image'),
                      ),
                      PopupMenuItem(
                        value: 'rename',
                        child: Text('Rename'),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(
                          'Delete',
                          style: TextStyle(color: Color(AppColors.error)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  CollectionCoverImage(imageSource: collection.coverImage),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x33000000), Color(0xCC000000)],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          collection.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (collection.description.trim().isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            collection.description,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        const SizedBox(height: 6),
                        Text(
                          '${collection.promptIds.length} prompts',
                          style: const TextStyle(
                            color: Colors.white70,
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
          ),
          promptsAsync.when(
            loading: () => const SliverFillRemaining(
              child: Center(
                child: CircularProgressIndicator(color: Color(AppColors.primary)),
              ),
            ),
            error: (_, __) => SliverFillRemaining(
              child: Center(
                child: Text(
                  'Error loading prompts',
                  style: TextStyle(color: context.textSecondaryColor),
                ),
              ),
            ),
            data: (prompts) {
              if (prompts.isEmpty) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.auto_awesome_mosaic_outlined,
                            size: 64,
                            color: context.textMutedColor.withAlpha(110),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No prompts in this collection yet',
                            style: TextStyle(
                              color: context.textPrimaryColor,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Open any prompt and tap Add to Collection to save it here.',
                            style: TextStyle(
                              color: context.textSecondaryColor,
                              fontSize: 13,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            onPressed: () => context.go('/home'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(AppColors.primary),
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.explore_outlined, size: 18),
                            label: const Text('Browse Prompts'),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(12, 16, 12, 40),
                sliver: SliverMasonryGrid.count(
                  crossAxisCount: context.gridColumns,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childCount: prompts.length,
                  itemBuilder: (context, index) {
                    final prompt = prompts[index];
                    return PromptCard(
                      prompt: prompt,
                      index: index,
                      onRemoveFromCollection: () {
                        ref
                            .read(collectionsNotifierProvider.notifier)
                            .removePrompt(collection.id, prompt.id);
                      },
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
