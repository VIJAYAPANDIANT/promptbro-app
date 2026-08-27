import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_colors.dart';

class SkeletonLoader extends StatelessWidget {
  final double height;
  final double? width;
  final double borderRadius;

  const SkeletonLoader({
    super.key,
    required this.height,
    this.width,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: const Color(AppColors.surface),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    )
        .animate(onPlay: (controller) => controller.repeat())
        .shimmer(
          duration: 1500.ms,
          color: const Color(0x0DFFFFFF),
          angle: 45,
        );
  }
}

class SkeletonPromptCard extends StatelessWidget {
  final double imageHeight;

  const SkeletonPromptCard({super.key, this.imageHeight = 200});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(AppColors.surface),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonLoader(height: imageHeight, borderRadius: 0),
          const Padding(
            padding: EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonLoader(height: 14, borderRadius: 4),
                SizedBox(height: 6),
                SkeletonLoader(height: 14, width: 120, borderRadius: 4),
                SizedBox(height: 10),
                SkeletonLoader(height: 10, width: 80, borderRadius: 4),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
