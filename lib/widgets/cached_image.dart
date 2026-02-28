import 'package:flutter/material.dart';
import 'skeleton_loader.dart';

/// Optimized image widget with loading skeleton and error handling
/// Supports both asset and network images with caching behavior
class CachedImage extends StatefulWidget {
  final String imagePath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double borderRadius;
  final Widget? errorWidget;
  final bool showLoadingSkeleton;

  const CachedImage({
    super.key,
    required this.imagePath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = 0,
    this.errorWidget,
    this.showLoadingSkeleton = true,
  });

  @override
  State<CachedImage> createState() => _CachedImageState();
}

class _CachedImageState extends State<CachedImage> {
  bool _isLoading = true;

  @override
  Widget build(BuildContext context) {
    final isNetworkImage = widget.imagePath.startsWith('http');

    Widget imageWidget;

    if (isNetworkImage) {
      imageWidget = Image.network(
        widget.imagePath,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded || frame != null) {
            if (_isLoading) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) setState(() => _isLoading = false);
              });
            }
            return child;
          }
          return _buildLoadingSkeleton();
        },
        errorBuilder: (context, error, stackTrace) => _buildErrorWidget(),
      );
    } else {
      imageWidget = Image.asset(
        widget.imagePath,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded || frame != null) {
            return child;
          }
          return _buildLoadingSkeleton();
        },
        errorBuilder: (context, error, stackTrace) => _buildErrorWidget(),
      );
    }

    if (widget.borderRadius > 0) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        child: imageWidget,
      );
    }

    return imageWidget;
  }

  Widget _buildLoadingSkeleton() {
    if (!widget.showLoadingSkeleton) {
      return SizedBox(width: widget.width, height: widget.height);
    }
    return SkeletonLoader(
      width: widget.width ?? double.infinity,
      height: widget.height ?? 100,
      borderRadius: widget.borderRadius,
    );
  }

  Widget _buildErrorWidget() {
    return widget.errorWidget ??
        Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(widget.borderRadius),
          ),
          child: Icon(
            Icons.image_not_supported_outlined,
            size: (widget.height ?? 100) * 0.4,
            color: Colors.grey[400],
          ),
        );
  }
}
