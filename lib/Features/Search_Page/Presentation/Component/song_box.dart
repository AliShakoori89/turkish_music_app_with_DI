import 'package:flutter/material.dart';

import 'find_songs_box.dart';

class SongBox extends StatelessWidget {
  const SongBox({super.key});

  @override
  Widget build(BuildContext context) {
    Orientation orientation = MediaQuery.of(context).orientation;

    return Container(
      height: orientation == Orientation.portrait
          ? 300
          : MediaQuery.of(context).size.width / 2,
      margin: EdgeInsets.only(
        left: 10,
        right: orientation == Orientation.portrait ? 10 : 100,
        top: 20,
      ),
      decoration: BoxDecoration(border: Border.all(color: Colors.purple)),
      child: const FindSongsBox(),
    );
  }
}
