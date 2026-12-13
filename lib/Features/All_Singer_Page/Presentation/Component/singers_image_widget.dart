import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class SingersImageWidget extends StatelessWidget {
  const SingersImageWidget({
    super.key,
    required this.imgFileSource,
  });

  final String imgFileSource;

  @override
  Widget build(BuildContext context) {
    final imageSize = MediaQuery.of(context).size.width / 8;

    return CachedNetworkImage(
      imageUrl: imgFileSource,
      imageBuilder: (context, imageProvider) => Container(
        height: imageSize,
        width: imageSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          image: DecorationImage(
            image: imageProvider,
            fit: BoxFit.fill,
          ),
        ),
      ),
      errorWidget: (context, url, error) => const Icon(Icons.error),
    );
  }
}
