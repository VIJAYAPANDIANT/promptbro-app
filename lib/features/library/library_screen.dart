import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/extensions.dart';
import '../../data/datasources/local_data_source.dart';
import '../../data/models/prompt_model.dart';
import '../../data/repositories/prompt_repository.dart';
import '../../shared/widgets/prompt_card.dart';

final savedPromptsProvider = FutureProvider<List<PromptModel>>((ref) async {
  final ids = ref.watch(savedPromptIdsProvider);
  return ref.read(localDataSourceProvider).getPromptsByIds(ids);
});

final likedPromptsProvider = FutureProvider<List<PromptModel>>((ref) async {
  final ids = ref.watch(likedPromptIdsProvider);
  return ref.read(localDataSourceProvider).getPromptsByIds(ids);
});

final recentlyViewedPromptsProvider = FutureProvider<List<PromptModel>>((ref) async {
  final ids = ref.watch(recentlyViewedIdsProvider);
  return ref.read(localDataSourceProvider).getPromptsByIds(ids);
});

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bgColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Text(
                'Library',
                style: TextStyle(
                  color: context.textPrimaryColor,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            // Tab bar
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: context.surfaceColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: context.dividerColor, width: 0.5),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicator: BoxDecoration(
                      color: const Color(AppColors.primary),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelColor: Colors.white,
                    unselectedLabelColor: context.textSecondaryColor,
                    labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    dividerColor: Colors.transparent,
                    padding: const EdgeInsets.all(4),
                    tabs: const [
                      Tab(text: 'Saved'),
                      Tab(text: 'Liked'),
                      Tab(text: 'Recent'),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _PromptGrid(provider: savedPromptsProvider, emptyLabel: 'No saved prompts yet'),
                  _PromptGrid(provider: likedPromptsProvider, emptyLabel: 'No liked prompts yet'),
                  _PromptGrid(provider: recentlyViewedPromptsProvider, emptyLabel: 'No recently viewed prompts'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PromptGrid extends ConsumerWidget {
  final ProviderBase<AsyncValue<List<PromptModel>>> provider;
  final String emptyLabel;

  const _PromptGrid({required this.provider, required this.emptyLabel});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final promptsAsync = ref.watch(provider);

    return promptsAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: Color(AppColors.primary)),
      ),
      error: (_, __) => Center(
        child: Text('Error', style: TextStyle(color: context.textSecondaryColor)),
      ),
      data: (prompts) => prompts.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined, size: 64, color: context.textMutedColor.withAlpha(100)),
                  const SizedBox(height: 16),
                  Text(
                    emptyLabel,
                    style: TextStyle(color: context.textSecondaryColor, fontSize: 15),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          : MasonryGridView.count(
              crossAxisCount: context.gridColumns,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 100),
              itemCount: prompts.length,
              itemBuilder: (context, index) {
                return PromptCard(prompt: prompts[index], index: index)
                    .animate(delay: Duration(milliseconds: index * 60))
                    .fadeIn(duration: 400.ms);
              },
            ),
    );
  }
}
