import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/extensions.dart';
import '../../data/models/collection_model.dart';
import '../../data/repositories/prompt_repository.dart';
import '../../shared/widgets/collection_cover_image.dart';

const List<String> _presetCoverImages = [
  'https://picsum.photos/seed/img001/400/600',
  'https://picsum.photos/seed/img002/400/600',
  'https://picsum.photos/seed/img004/400/600',
  'https://picsum.photos/seed/img009/400/600',
  'https://picsum.photos/seed/img015/400/600',
  'https://picsum.photos/seed/img024/400/300',
];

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
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.9,
                      ),
                      itemCount: collections.length,
                      itemBuilder: (context, index) {
                        final col = collections[index];
                        return _CollectionCard(
                          collection: col,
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
      builder: (_) => _CreateCollectionDialog(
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

class _CreateCollectionDialog extends StatefulWidget {
  final void Function(String name, String description, String? coverImage)
      onCreate;

  const _CreateCollectionDialog({required this.onCreate});

  @override
  State<_CreateCollectionDialog> createState() =>
      _CreateCollectionDialogState();
}

class _CreateCollectionDialogState extends State<_CreateCollectionDialog> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String? _coverImage;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New Collection'),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CoverImagePickerField(
                coverImage: _coverImage,
                onChanged: (value) => setState(() => _coverImage = value),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nameCtrl,
                autofocus: true,
                style: TextStyle(color: context.textPrimaryColor),
                decoration: const InputDecoration(hintText: 'Collection name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _descCtrl,
                style: TextStyle(color: context.textPrimaryColor),
                decoration:
                    const InputDecoration(hintText: 'Description (optional)'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_nameCtrl.text.trim().isNotEmpty) {
              widget.onCreate(
                _nameCtrl.text.trim(),
                _descCtrl.text.trim(),
                _coverImage,
              );
              Navigator.pop(context);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(AppColors.primary),
            foregroundColor: Colors.white,
          ),
          child: const Text('Create'),
        ),
      ],
    );
  }
}

/// Shared cover image selector supporting device upload, URL input, and presets.
class _CoverImagePickerField extends StatefulWidget {
  final String? coverImage;
  final ValueChanged<String?> onChanged;

  const _CoverImagePickerField({
    required this.coverImage,
    required this.onChanged,
  });

  @override
  State<_CoverImagePickerField> createState() => _CoverImagePickerFieldState();
}

class _CoverImagePickerFieldState extends State<_CoverImagePickerField> {
  late final TextEditingController _urlCtrl;
  bool _picking = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.coverImage;
    _urlCtrl = TextEditingController(
      text: (initial != null && !initial.startsWith('data:image/'))
          ? initial
          : '',
    );
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFromDevice() async {
    if (_picking) return;
    setState(() => _picking = true);
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );
      if (file == null) return;

      final bytes = await file.readAsBytes();
      if (bytes.lengthInBytes > 2 * 1024 * 1024) {
        if (mounted) {
          context.showSnack('Please choose an image under 2 MB', isError: true);
        }
        return;
      }

      final ext = _imageMimeSubtype(file.name);
      final dataUri = 'data:image/$ext;base64,${base64Encode(bytes)}';
      _urlCtrl.clear();
      widget.onChanged(dataUri);
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  String _imageMimeSubtype(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.png')) return 'png';
    if (lower.endsWith('.webp')) return 'webp';
    if (lower.endsWith('.gif')) return 'gif';
    return 'jpeg';
  }

  @override
  Widget build(BuildContext context) {
    final hasImage =
        widget.coverImage != null && widget.coverImage!.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cover Image (optional)',
          style: TextStyle(
            color: context.textSecondaryColor,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                height: 110,
                width: double.infinity,
                child: CollectionCoverImage(
                  imageSource: widget.coverImage,
                  iconSize: 36,
                ),
              ),
            ),
            if (hasImage)
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () {
                    _urlCtrl.clear();
                    widget.onChanged(null);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _picking ? null : _pickFromDevice,
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(AppColors.primary),
              side: BorderSide(color: context.dividerColor),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
            icon: _picking
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.add_photo_alternate_outlined, size: 18),
            label: Text(_picking ? 'Loading image...' : 'Choose Image'),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _urlCtrl,
          style: TextStyle(color: context.textPrimaryColor, fontSize: 13),
          decoration: const InputDecoration(
            hintText: 'Or paste image URL (https://...)',
            prefixIcon: Icon(Icons.link, size: 18),
            isDense: true,
          ),
          onChanged: (value) {
            final trimmed = value.trim();
            widget.onChanged(trimmed.isEmpty ? null : trimmed);
          },
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _presetCoverImages.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, index) {
              final url = _presetCoverImages[index];
              final selected = widget.coverImage == url;
              return GestureDetector(
                onTap: () {
                  _urlCtrl.text = url;
                  widget.onChanged(url);
                },
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: selected
                          ? const Color(AppColors.primary)
                          : context.dividerColor,
                      width: selected ? 2.5 : 1,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: CollectionCoverImage(imageSource: url, iconSize: 18),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CollectionCard extends StatelessWidget {
  final CollectionModel collection;
  final VoidCallback onDelete;
  final ValueChanged<String> onRename;
  final ValueChanged<String?> onChangeCover;

  const _CollectionCard({
    required this.collection,
    required this.onDelete,
    required this.onRename,
    required this.onChangeCover,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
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
              _showChangeCoverDialog(context);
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
              _showRenameDialog(context);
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

  void _showChangeCoverDialog(BuildContext context) {
    String? selectedCover = collection.coverImage;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Change Cover Image'),
          content: SizedBox(
            width: 360,
            child: SingleChildScrollView(
              child: _CoverImagePickerField(
                coverImage: selectedCover,
                onChanged: (value) => setDialogState(() => selectedCover = value),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                onChangeCover(selectedCover);
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(AppColors.primary),
                foregroundColor: Colors.white,
              ),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showRenameDialog(BuildContext context) {
    final ctrl = TextEditingController(text: collection.name);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rename Collection'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: TextStyle(color: context.textPrimaryColor),
          decoration: const InputDecoration(hintText: 'New name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                onRename(ctrl.text.trim());
                Navigator.pop(ctx);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(AppColors.primary),
              foregroundColor: Colors.white,
            ),
            child: const Text('Rename'),
          ),
        ],
      ),
    );
  }
}
