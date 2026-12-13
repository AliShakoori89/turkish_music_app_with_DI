import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class SingerShimmerContainer extends StatelessWidget {
  const SingerShimmerContainer({super.key});

  @override
  Widget build(BuildContext context) {
    Orientation orientation = MediaQuery.of(context).orientation;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(orientation == Orientation.portrait ? 7 : 15,
            (index) {
          return Shimmer.fromColors(
            baseColor: Colors.black12,
            highlightColor: Colors.grey[400]!,
            child: Container(
              margin: EdgeInsets.all(5),
              height: 70,
              width: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black12,
              ),
            ),
          );
        }),
      ),
    );
  }
}
