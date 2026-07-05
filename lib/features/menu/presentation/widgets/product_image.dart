import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    this.image,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.iconSize = 20,
    this.borderRadius,
  });

  final String? image;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double iconSize;
  final BorderRadius? borderRadius;

  static bool isNetworkUrl(String value) {
    final lower = value.trim().toLowerCase();
    return lower.startsWith('http://') || lower.startsWith('https://');
  }

  static Uint8List? decodeBase64(String value) {
    try {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return null;

      final payload = trimmed.contains(',')
          ? trimmed.split(',').last.trim()
          : trimmed;

      return base64Decode(payload);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget child;

    if (image == null || image!.trim().isEmpty) {
      child = _placeholder();
    } else {
      final value = image!.trim();

      if (isNetworkUrl(value)) {
        child = Image.network(
          value,
          fit: fit,
          width: width,
          height: height,
          loadingBuilder: (context, imageChild, progress) {
            if (progress == null) return imageChild;
            return _placeholder(showLoader: true);
          },
          errorBuilder: (_, _, _) => _placeholder(),
        );
      } else {
        final bytes = decodeBase64(value);
        if (bytes == null) {
          child = _placeholder();
        } else {
          child = Image.memory(
            bytes,
            fit: fit,
            width: width,
            height: height,
            errorBuilder: (_, _, _) => _placeholder(),
          );
        }
      }
    }

    if (borderRadius != null) {
      child = ClipRRect(borderRadius: borderRadius!, child: child);
    }

    if (width != null || height != null) {
      child = SizedBox(width: width, height: height, child: child);
    }

    return child;
  }

  Widget _placeholder({bool showLoader = false}) {
    return ColoredBox(
      color: AppColors.surfaceMuted,
      child: Center(
        child: showLoader
            ? SizedBox(
                width: iconSize * 0.8,
                height: iconSize * 0.8,
                child: const CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(
                Icons.fastfood_rounded,
                size: iconSize,
                color: AppColors.textTertiary,
              ),
      ),
    );
  }
}
