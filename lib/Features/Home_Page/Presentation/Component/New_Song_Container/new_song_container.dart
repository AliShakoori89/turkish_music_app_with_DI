
import 'package:flutter/material.dart';

import '../../../../../Core/Utils/widgets/title.dart';
import 'new_song.dart';

class NewMusicContainer extends StatelessWidget {
  const NewMusicContainer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        const TitleText(
          title: 'New Songs',
          haveSeeAll: true,
          destination: SeeAllDestination.newSongs,
        ),
        NewSong(),
        const SizedBox(height: 30),
      ],
    );
  }
}
