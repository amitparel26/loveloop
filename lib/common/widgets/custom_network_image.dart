import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:love_loop/config/styles.dart';

/// Shows a network url, or a local file path picked from the gallery.
class CustomNetworkImage extends StatelessWidget {
  const CustomNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.borderRadius,
  });

  final String? url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    Widget child;
    final src = url ?? '';
    if (src.isEmpty) {
      child = _placeholder();
    } else if (src.startsWith('http')) {
      child = CachedNetworkImage(
        imageUrl: src,
        fit: fit,
        width: width,
        height: height,
        placeholder: (_, __) => _placeholder(loading: true),
        errorWidget: (_, __, ___) => _placeholder(),
      );
    } else {
      child = Image.file(File(src),
          fit: fit,
          width: width,
          height: height,
          errorBuilder: (_, __, ___) => _placeholder());
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: child);
    }
    return child;
  }

  Widget _placeholder({bool loading = false}) {
    return Container(
      width: width,
      height: height,
      color: AppColours.bgBodyColor,
      alignment: Alignment.center,
      child: loading
          ? const CircularProgressIndicator(
              strokeWidth: 2, color: AppColours.primary)
          : Icon(Icons.person, color: AppColours.textPlaceHolderColor, size: 48),
    );
  }
}
