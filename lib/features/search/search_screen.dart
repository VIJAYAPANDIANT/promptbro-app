import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/prefs_service.dart';
import '../../core/utils/extensions.dart';
import '../../data/models/prompt_model.dart';
import '../../data/repositories/prompt_repository.dart';
import '../../shared/widgets/prompt_image.dart';
import '../../shared/widgets/skeleton_loader.dart';

final searchQueryProvider = StateProvider<String>((ref) => '');
final searchResultsProvider = FutureProvider.family<List<PromptModel>, String>((ref, query) async {
  if (query.isEmpty) return [];
  return ref.read(promptRepositoryProvider).searchPrompts(query);
});

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    ref.read(searchQueryProvider.notifier).state = query;
    if (query.isNotEmpty) {
      ref.read(promptRepositoryProvider).addRecentSearch(query);
    }
  }

  void _clearSearch() {
    _controller.clear();
    ref.read(searchQueryProvider.notifier).state = '';
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchQueryProvider);
    final resultsAsync = ref.watch(searchResultsProvider(query));
    final repo = ref.read(promptRepositoryProvider);
    final recentSearches = repo.getRecentSearches();

    return Scaffold(
      backgroundColor: context.bgColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: context.contentMaxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Search',
                    style: TextStyle(
                      color: context.textPrimaryColor,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Search field
                  TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    onChanged: (v) {
                      if (v.length >= 2) _onSearch(v);
                      if (v.isEmpty) {
                        ref.read(searchQueryProvider.notifier).state = '';
                      }
                    },
                    onSubmitted: _onSearch,
                    style: TextStyle(color: context.textPrimaryColor, fontSize: 16),
                    decoration: InputDecoration(
                      hintText: 'Search prompts, categories, tags...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: query.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: _clearSearch,
                            )
                          : null,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: query.isEmpty
                  ? _buildSuggestionsView(recentSearches)
                  : resultsAsync.when(
                      loading: () => ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: 6,
                        itemBuilder: (_, i) => const Padding(
                          padding: EdgeInsets.only(bottom: 12),
                          child: SkeletonLoader(height: 80, borderRadius: 12),
                        ),
                      ),
                      error: (_, __) => Center(
                        child: Text(
                          'Error searching',
                          style: TextStyle(color: context.textSecondaryColor),
                        ),
                      ),
                      data: (results) => results.isEmpty
                          ? _buildNoResults(query)
                          : _buildResults(results),
                    ),
            ),
          ],
        ),
      ),
    ),
  ),
);
  }

  Widget _buildSuggestionsView(List<String> recentSearches) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Recent searches
          if (recentSearches.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent',
                  style: TextStyle(
                    color: context.textPrimaryColor,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    ref.read(promptRepositoryProvider).clearRecentSearches();
                    setState(() {});
                  },
                  child: Text(
                    'Clear',
                    style: TextStyle(color: context.textSecondaryColor, fontSize: 14),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: recentSearches
                  .map((s) => _SearchChip(
                        label: s,
                        icon: Icons.history,
                        onTap: () {
                          _controller.text = s;
                          _onSearch(s);
                        },
                        onDelete: () {
                          ref.read(promptRepositoryProvider).removeRecentSearch(s);
                          setState(() {});
                        },
                      ))
                  .toList(),
            ),
            const SizedBox(height: 24),
          ],

          // Trending
          Text(
            'Trending',
            style: TextStyle(
              color: context.textPrimaryColor,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: AppConstants.trendingSearches
                .map((s) => _SearchChip(
                      label: s,
                      icon: Icons.trending_up,
                      onTap: () {
                        _controller.text = s;
                        _onSearch(s);
                      },
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildResults(List<PromptModel> results) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Text(
            '${results.length} results',
            style: TextStyle(
              color: context.textSecondaryColor,
              fontSize: 14,
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 100),
            itemCount: results.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: PromptListTile(prompt: results[index])
                    .animate(delay: Duration(milliseconds: index * 50))
                    .fadeIn(duration: 300.ms)
                    .slideX(begin: 0.1, curve: Curves.easeOut),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildNoResults(String query) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: context.textMutedColor),
          const SizedBox(height: 16),
          Text(
            'No results for "$query"',
            style: TextStyle(color: context.textPrimaryColor, fontSize: 17, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'Try different keywords or browse categories',
            style: TextStyle(color: context.textSecondaryColor, fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _SearchChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const _SearchChip({
    required this.label,
    required this.icon,
    required this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(color: context.dividerColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: context.textSecondaryColor),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(color: context.textPrimaryColor, fontSize: 14),
            ),
            if (onDelete != null) ...[
              const SizedBox(width: 6),
              GestureDetector(
                onTap: onDelete,
                child: Icon(Icons.close, size: 14, color: context.textSecondaryColor),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class PromptListTile extends ConsumerWidget {
  final PromptModel prompt;
  const PromptListTile({super.key, required this.prompt});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLiked = ref.watch(
      likedPromptIdsProvider.select((ids) => ids.contains(prompt.id)),
    );
    final extraCopies = ref.watch(
      promptCopyCountsProvider.select((counts) => counts[prompt.id] ?? 0),
    );
    final likeCount = prompt.likes + (isLiked ? 1 : 0);
    final copyCount = prompt.copies + extraCopies;

    return GestureDetector(
      onTap: () => context.push('/prompt/${prompt.id}'),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: context.dividerColor),
        ),
        child: Row(
          children: [
            // Image
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: PromptImage(
                imageUrl: prompt.image,
                category: prompt.category,
                width: 70,
                height: 70,
                fallbackIconSize: 28,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    prompt.title,
                    style: TextStyle(
                      color: context.textPrimaryColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0x266366F1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      prompt.category,
                      style: const TextStyle(
                        color: Color(AppColors.primary),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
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
                        '$likeCount',
                        style: TextStyle(color: context.textSecondaryColor, fontSize: 12),
                      ),
                      const SizedBox(width: 12),
                      Icon(Icons.copy, size: 12, color: context.textMutedColor),
                      const SizedBox(width: 3),
                      Text(
                        '$copyCount',
                        style: TextStyle(color: context.textSecondaryColor, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: context.textMutedColor),
          ],
        ),
      ),
    );
  }
}
