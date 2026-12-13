import 'package:flutter/material.dart';
import '../../../Core/Utils/widgets/custom_page_with_cards.dart';
import '../../Recently_Played_List_Page/Presentation/recently_played_list.dart';

class SongPage extends StatelessWidget {
  static String routeName = "/musicPage";

  final List customIcon = [
    Icons.playlist_play_outlined,
    Icons.download,
  ];
  final List title = [
    "Playlist",
    "Downloads",
  ];

  SongPage({super.key});

  @override
  Widget build(BuildContext context) {
    Orientation orientation = MediaQuery.of(context).orientation;
    var width = double.infinity;

    return Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Container(
            height: double.infinity,
            margin: EdgeInsets.symmetric(
              horizontal: MediaQuery.of(context).size.width * 0.033,
            ),
            child: Column(
              children: [
                if (orientation == Orientation.portrait) ...[
                  Expanded(
                      flex: width < 400 ? 3 : 4,
                      child: CustomPageWithCards(
                          title: title,
                          customIcon: customIcon,
                          rowNumber: title.length,
                          customColor: Colors.white)),
                  const SizedBox(height: 20),
                ],
                const Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.0),
                    child: Text(
                      "Recently Playlist",
                      style: TextStyle(
                          color: Colors.grey, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                Expanded(
                  flex: 8,
                  child: RecentlyPlaylist(),
                ),
                SizedBox(
                  height: orientation == Orientation.portrait
                      ? MediaQuery.of(context).size.height * 0.09 + 50
                      : 20,
                )
              ],
            ),
          ),
        ));
  }
}
