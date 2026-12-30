import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/extensions.dart';
import '../../data/models/prompt_model.dart';
import '../../data/repositories/prompt_repository.dart';
import '../../shared/widgets/prompt_card.dart';
import '../../shared/widgets/skeleton_loader.dart';

final homePromptsProvider = FutureProvider<List<PromptModel>>((ref) async {
  return ref.read(promptRepositoryProvider).getAllPrompts();
});

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _scrollController = ScrollController();
  bool _showFab = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      final show = _scrollController.offset > 200;
      if (show != _showFab) setState(() => _showFab = show);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final promptsAsync = ref.watch(homePromptsProvider);

    return Scaffold(
      backgroundColor: context.bgColor,
      body: NestedScrollView(
        controller: _scrollController,
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            floating: true,
            snap: true,
            backgroundColor: context.bgColor,
            surfaceTintColor: Colors.transparent,
            title: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Text(
                      'PB',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'PromptBro',
                  style: TextStyle(
                    color: context.textPrimaryColor,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                onPressed: () => context.push('/settings'),
                icon: Icon(
                  Icons.settings_outlined,
                  color: context.textPrimaryColor,
                ),
              ),
            ],
          ),
        ],
        body: promptsAsync.when(
          loading: () => _buildSkeletonGrid(),
          error: (err, _) => Center(
            child: Text(
              'Error loading prompts',
              style: TextStyle(color: context.textSecondaryColor),
            ),
          ),
          data: (prompts) => RefreshIndicator(
            onRefresh: () => ref.refresh(homePromptsProvider.future),
            color: const Color(AppColors.primary),
            backgroundColor: context.surfaceColor,
            child: MasonryGridView.count(
              crossAxisCount: context.gridColumns,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 100),
              itemCount: prompts.length,
              itemBuilder: (context, index) {
                return PromptCard(
                  prompt: prompts[index],
                  index: index,
                ).animate(delay: Duration(milliseconds: (index * 50).clamp(0, 500)))
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: 0.2, curve: Curves.easeOut);
              },
            ),
          ),
        ),
      ),
      floatingActionButton: _showFab
          ? FloatingActionButton(
              mini: true,
              onPressed: () {
                _scrollController.animateTo(
                  0,
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeInOut,
                );
              },
              child: const Icon(Icons.keyboard_arrow_up),
            )
          : null,
    );
  }

  Widget _buildSkeletonGrid() {
    return MasonryGridView.count(
      crossAxisCount: context.gridColumns,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      padding: const EdgeInsets.all(12),
      itemCount: 10,
      itemBuilder: (context, index) {
        final heights = [220.0, 280.0, 200.0, 260.0, 240.0];
        return SkeletonLoader(
          height: heights[index % heights.length],
          borderRadius: 16,
        );
      },
    );
  }
}
