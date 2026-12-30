import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/extensions.dart';
import '../../data/models/prompt_model.dart';
import '../../data/repositories/prompt_repository.dart';
import '../../shared/widgets/prompt_card.dart';

final categoryPromptsProvider = FutureProvider.family<List<PromptModel>, String>((ref, category) async {
  return ref.read(promptRepositoryProvider).getPromptsByCategory(category);
});

class CategoryPromptsScreen extends ConsumerWidget {
  final String categoryName;
  const CategoryPromptsScreen({super.key, required this.categoryName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final promptsAsync = ref.watch(categoryPromptsProvider(categoryName));

    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        title: Text(categoryName),
        backgroundColor: context.bgColor,
        surfaceTintColor: Colors.transparent,
      ),
      body: promptsAsync.when(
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
                      'No prompts in $categoryName',
                      style: TextStyle(color: context.textSecondaryColor),
                    ),
                  ],
                ),
              )
            : MasonryGridView.count(
                crossAxisCount: context.gridColumns,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 100),
                itemCount: prompts.length,
                itemBuilder: (context, index) {
                  return PromptCard(
                    prompt: prompts[index],
                    index: index,
                  )
                      .animate(delay: Duration(milliseconds: index * 60))
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.2, curve: Curves.easeOut);
                },
              ),
      ),
    );
  }
}
