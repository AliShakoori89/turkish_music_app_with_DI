import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../Features/All_Singer_Page/Presentation/all_singer_page.dart';
import '../../../Features/New_Song_Page/Presentation/all_new_song_page.dart';
import '../../../Features/Singer_Page/Domain/entities/singer_entity.dart';

enum SeeAllDestination {
  singers,
  newSongs,
}

class TitleText extends StatelessWidget {
  final String title;
  final bool haveSeeAll;
  final SeeAllDestination? destination;
  final List<SingerEntity>? allSinger;

  const TitleText({
    super.key,
    required this.title,
    required this.haveSeeAll,
    this.destination,
    this.allSinger,
  });

  void _navigateToDestination(BuildContext context) {
    switch (destination) {
      case SeeAllDestination.singers:
        context.push(
          '/${AllSingerPage.routeName}',
          extra: allSinger ?? <SingerEntity>[],
        );

      case SeeAllDestination.newSongs:
        context.push('/${AllNewSongsPage.routeName}');

      case null:
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final orientation = MediaQuery.of(context).orientation;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontFamily: 'Salsa'),
        ),
        if (haveSeeAll && destination != null)
          InkWell(
            onTap: () => _navigateToDestination(context),
            child: Padding(
              padding: orientation != Orientation.portrait
                  ? const EdgeInsets.only(right: 50)
                  : EdgeInsets.zero,
              child: const Text(
                'see all >>',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ),
          )
        else
          const SizedBox.shrink(),
      ],
    );
  }
}
