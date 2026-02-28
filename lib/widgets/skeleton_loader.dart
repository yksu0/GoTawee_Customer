import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Reusable skeleton loader widget with shimmer animation
/// Use this for loading states across all screens
class SkeletonLoader extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;
  final bool isCircle;
  final Color? baseColor;
  final Color? highlightColor;

  const SkeletonLoader({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.borderRadius = 8,
    this.isCircle = false,
    this.baseColor,
    this.highlightColor,
  });

  /// Creates a circular skeleton (for avatars)
  const SkeletonLoader.circle({
    super.key,
    required double size,
    this.baseColor,
    this.highlightColor,
  })  : width = size,
        height = size,
        borderRadius = 0,
        isCircle = true;

  /// Creates a text line skeleton
  const SkeletonLoader.text({
    super.key,
    this.width = double.infinity,
    double? height,
    this.baseColor,
    this.highlightColor,
  })  : height = height ?? 14,
        borderRadius = 4,
        isCircle = false;

  @override
  State<SkeletonLoader> createState() => _SkeletonLoaderState();
}

class _SkeletonLoaderState extends State<SkeletonLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
    _animation = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = widget.baseColor ?? Colors.grey[300]!;
    final highlightColor = widget.highlightColor ?? Colors.grey[100]!;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            shape: widget.isCircle ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: widget.isCircle ? null : BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                baseColor,
                highlightColor,
                baseColor,
              ],
              stops: [
                (_animation.value - 0.3).clamp(0.0, 1.0),
                _animation.value.clamp(0.0, 1.0),
                (_animation.value + 0.3).clamp(0.0, 1.0),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Pre-built skeleton layouts for common UI patterns
class SkeletonLayouts {
  SkeletonLayouts._();

  /// Card skeleton with image, title, and description
  static Widget card({double? width}) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonLoader(height: 120, borderRadius: 12),
          const SizedBox(height: 12),
          const SkeletonLoader.text(width: 150),
          const SizedBox(height: 8),
          SkeletonLoader.text(width: 100, height: 12),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SkeletonLoader.text(width: 60),
              SkeletonLoader(width: 80, height: 32, borderRadius: 8),
            ],
          ),
        ],
      ),
    );
  }

  /// List item skeleton with avatar and text
  static Widget listItem() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Row(
        children: [
          const SkeletonLoader.circle(size: 50),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonLoader.text(width: 140),
                const SizedBox(height: 8),
                SkeletonLoader.text(width: 100, height: 12),
              ],
            ),
          ),
          const SkeletonLoader(width: 60, height: 24, borderRadius: 6),
        ],
      ),
    );
  }

  /// Order card skeleton
  static Widget orderCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SkeletonLoader.text(width: 120),
              SkeletonLoader(width: 80, height: 24, borderRadius: 8),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const SkeletonLoader.circle(size: 50),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SkeletonLoader.text(width: 150),
                    const SizedBox(height: 8),
                    SkeletonLoader.text(width: 80, height: 12),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const SkeletonLoader.text(width: 70),
              const Spacer(),
              SkeletonLoader(width: 70, height: 32, borderRadius: 8),
              const SizedBox(width: 8),
              SkeletonLoader(width: 60, height: 32, borderRadius: 8),
            ],
          ),
        ],
      ),
    );
  }

  /// Profile header skeleton
  static Widget profileHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.turfGreen.withValues(alpha: 0.8),
            AppColors.evergreen.withValues(alpha: 0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          SkeletonLoader.circle(
            size: 70,
            baseColor: Colors.white.withValues(alpha: 0.2),
            highlightColor: Colors.white.withValues(alpha: 0.4),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonLoader.text(
                  width: 140,
                  baseColor: Colors.white.withValues(alpha: 0.2),
                  highlightColor: Colors.white.withValues(alpha: 0.4),
                ),
                const SizedBox(height: 8),
                SkeletonLoader.text(
                  width: 180,
                  height: 12,
                  baseColor: Colors.white.withValues(alpha: 0.2),
                  highlightColor: Colors.white.withValues(alpha: 0.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Food/Menu item skeleton
  static Widget menuItem() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        children: [
          const SkeletonLoader(width: 80, height: 80, borderRadius: 12),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonLoader.text(width: 140),
                const SizedBox(height: 6),
                SkeletonLoader.text(width: double.infinity, height: 12),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SkeletonLoader.text(width: 70),
                    SkeletonLoader(width: 36, height: 36, borderRadius: 10),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Search result skeleton
  static Widget searchResult() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        children: [
          const SkeletonLoader(width: 60, height: 60, borderRadius: 10),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonLoader.text(width: 160),
                const SizedBox(height: 6),
                SkeletonLoader.text(width: 100, height: 12),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const SkeletonLoader.text(width: 40),
                    const SizedBox(width: 12),
                    SkeletonLoader.text(width: 60, height: 12),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Cart item skeleton
  static Widget cartItem() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        children: [
          const SkeletonLoader(width: 70, height: 70, borderRadius: 12),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonLoader.text(width: 140),
                const SizedBox(height: 6),
                SkeletonLoader.text(width: 100, height: 12),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SkeletonLoader.text(width: 70),
                    Row(
                      children: [
                        SkeletonLoader(width: 28, height: 28, borderRadius: 8),
                        const SizedBox(width: 12),
                        const SkeletonLoader.text(width: 24),
                        const SizedBox(width: 12),
                        SkeletonLoader(width: 28, height: 28, borderRadius: 8),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Horizontal scroll card skeleton (for deals, categories)
  static Widget horizontalCard({double width = 160, double height = 100}) {
    return Container(
      width: width,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonLoader(height: height, borderRadius: 16),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonLoader.text(width: 100),
                const SizedBox(height: 6),
                SkeletonLoader.text(width: 70, height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Tracking step skeleton
  static Widget trackingStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          const SkeletonLoader.circle(size: 40),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonLoader.text(width: 140),
                const SizedBox(height: 6),
                SkeletonLoader.text(width: 100, height: 12),
              ],
            ),
          ),
          const SkeletonLoader.text(width: 60),
        ],
      ),
    );
  }
}
