import 'package:flutter/material.dart';
import '../../core/utils/extensions.dart';

/// Network image widget with a theme-aware loading placeholder and category
/// gradient fallback when offline or unreachable.
class PromptImage extends StatelessWidget {
  final String imageUrl;
  final String category;
  final double? width;
  final double? height;
  final double fallbackIconSize;

  const PromptImage({
    super.key,
    required this.imageUrl,
    required this.category,
    this.width,
    this.height,
    this.fallbackIconSize = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Image.network(
      imageUrl,
      width: width,
      height: height,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          width: width,
          height: height,
          color: context.chipBgColor,
          child: Center(
            child: Icon(
              Icons.image_outlined,
              size: fallbackIconSize * 0.7,
              color: context.textMutedColor.withAlpha(120),
            ),
          ),
        );
      },
      errorBuilder: (_, __, ___) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _gradientForCategory(category),
          ),
        ),
        child: Center(
          child: Icon(
            Icons.auto_awesome,
            color: Colors.white54,
            size: fallbackIconSize,
          ),
        ),
      ),
    );
  }

  static List<Color> _gradientForCategory(String category) {
    const map = {
      'Cinematic': [Color(0xFF6366F1), Color(0xFF4F46E5)],
      'Portrait': [Color(0xFF8B5CF6), Color(0xFF7C3AED)],
      'Product Photography': [Color(0xFFEC4899), Color(0xFFDB2777)],
      'Architecture': [Color(0xFFF97316), Color(0xFFEA580C)],
      'Fashion': [Color(0xFF14B8A6), Color(0xFF0D9488)],
      'Luxury Cars': [Color(0xFF3B82F6), Color(0xFF2563EB)],
      'Real Estate': [Color(0xFF22C55E), Color(0xFF16A34A)],
      'Food': [Color(0xFFEAB308), Color(0xFFCA8A04)],
      'Anime': [Color(0xFFEF4444), Color(0xFFDC2626)],
      'Flutter': [Color(0xFF3B82F6), Color(0xFF06B6D4)],
      'React': [Color(0xFF06B6D4), Color(0xFF0891B2)],
    };
    return map[category] ?? const [Color(0xFF6366F1), Color(0xFF8B5CF6)];
  }
}
