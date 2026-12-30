import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/extensions.dart';
import '../../shared/widgets/collection_cover_image.dart';

const List<String> presetCollectionCoverImages = [
  'https://picsum.photos/seed/img001/400/600',
  'https://picsum.photos/seed/img002/400/600',
  'https://picsum.photos/seed/img004/400/600',
  'https://picsum.photos/seed/img009/400/600',
  'https://picsum.photos/seed/img015/400/600',
  'https://picsum.photos/seed/img024/400/300',
];

/// Modal dialog for creating a new collection with optional cover image.
class CreateCollectionDialog extends StatefulWidget {
  final void Function(String name, String description, String? coverImage)
      onCreate;

  const CreateCollectionDialog({super.key, required this.onCreate});

  @override
  State<CreateCollectionDialog> createState() => _CreateCollectionDialogState();
}

class _CreateCollectionDialogState extends State<CreateCollectionDialog> {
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
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      title: const Text('New Collection'),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CoverImagePickerField(
                coverImage: _coverImage,
                onChanged: (value) => setState(() => _coverImage = value),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _nameCtrl,
                autofocus: true,
                style: TextStyle(color: context.textPrimaryColor),
                decoration: const InputDecoration(
                  hintText: 'Collection name',
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _descCtrl,
                style: TextStyle(color: context.textPrimaryColor),
                decoration: const InputDecoration(
                  hintText: 'Description (optional)',
                  isDense: true,
                ),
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
class CoverImagePickerField extends StatefulWidget {
  final String? coverImage;
  final ValueChanged<String?> onChanged;

  const CoverImagePickerField({
    super.key,
    required this.coverImage,
    required this.onChanged,
  });

  @override
  State<CoverImagePickerField> createState() => _CoverImagePickerFieldState();
}

class _CoverImagePickerFieldState extends State<CoverImagePickerField> {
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
        const SizedBox(height: 6),
        Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                height: 92,
                width: double.infinity,
                child: CollectionCoverImage(
                  imageSource: widget.coverImage,
                  iconSize: 32,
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
        const SizedBox(height: 8),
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
              padding: const EdgeInsets.symmetric(vertical: 8),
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
        const SizedBox(height: 8),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: presetCollectionCoverImages.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, index) {
              final url = presetCollectionCoverImages[index];
              final selected = widget.coverImage == url;
              return GestureDetector(
                onTap: () {
                  _urlCtrl.text = url;
                  widget.onChanged(url);
                },
                child: Container(
                  width: 44,
                  height: 44,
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

/// Shows a dialog to update a collection's cover image.
void showChangeCollectionCoverDialog({
  required BuildContext context,
  required String? initialCover,
  required ValueChanged<String?> onSave,
}) {
  String? selectedCover = initialCover;
  showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        title: const Text('Change Cover Image'),
        content: SizedBox(
          width: 360,
          child: SingleChildScrollView(
            child: CoverImagePickerField(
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
              onSave(selectedCover);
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

/// Shows a dialog to rename an existing collection.
void showRenameCollectionDialog({
  required BuildContext context,
  required String currentName,
  required ValueChanged<String> onRename,
}) {
  final ctrl = TextEditingController(text: currentName);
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
