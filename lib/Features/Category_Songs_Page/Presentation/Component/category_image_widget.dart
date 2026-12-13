import 'package:flutter/material.dart';

class CategoryImageWidget extends StatelessWidget {
  const CategoryImageWidget({super.key, required this.imageSource});

  final String imageSource;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          image: DecorationImage(
              image: NetworkImage(imageSource), fit: BoxFit.fill, scale: 0.5)),
    );
  }
}
