import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';

/// Displays a collection's cover image from a data URI or network URL,
/// falling back to the default PromptBro gradient when unset or invalid.
class CollectionCoverImage extends StatelessWidget {
  final String? imageSource;
  final double iconSize;

  const CollectionCoverImage({
    super.key,
    required this.imageSource,
    this.iconSize = 48,
  });

  @override
  Widget build(BuildContext context) {
    final source = imageSource?.trim();
    if (source == null || source.isEmpty) {
      return _buildFallback();
    }

    if (source.startsWith('data:image/')) {
      final bytes = _decodeDataUri(source);
      if (bytes != null) {
        return Image.memory(
          bytes,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildFallback(),
        );
      }
      return _buildFallback();
    }

    return Image.network(
      source,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      loadingBuilder: (_, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return _buildFallback();
      },
      errorBuilder: (_, __, ___) => _buildFallback(),
    );
  }

  Uint8List? _decodeDataUri(String dataUri) {
    final commaIndex = dataUri.indexOf(',');
    if (commaIndex == -1) return null;
    try {
      return base64Decode(dataUri.substring(commaIndex + 1));
    } catch (_) {
      return null;
    }
  }

  Widget _buildFallback() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.collections_bookmark,
          size: iconSize,
          color: Colors.white38,
        ),
      ),
    );
  }
}
