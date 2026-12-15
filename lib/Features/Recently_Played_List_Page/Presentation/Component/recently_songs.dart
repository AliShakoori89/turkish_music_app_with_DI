import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shaky_animated_listview/widgets/animated_listview.dart';

import '../../../Play_Song_Page/Domain/entities/mini_player_entity.dart';

import '../../../../Core/Utils/widgets/song_card.dart';
import '../../../Play_Song_Page/Data/song_model.dart';
import '../../../Play_Song_Page/Presentation/play_song_page.dart';
import '../Bloc/recently_play_song_bloc/state.dart';
import 'bottom_log.dart';

class RecentlySongs extends StatelessWidget {
  const RecentlySongs({super.key, required this.state});

  final RecentlyPlaySongState state;

  @override
  Widget build(BuildContext context) {
    final orientation = MediaQuery.of(context).orientation;

    return GestureDetector(
      child: AnimatedListView(
        scrollDirection: Axis.vertical,
        children: List.generate(
          state.allRecentlySongs.length,
          (index) => GestureDetector(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: [
                  Expanded(
                    child: SongCard(
                      songName: state.allRecentlySongs[index].name!,
                      imgPath: state.allRecentlySongs[index].imageSource!,
                      singerName:
                          state.allRecentlySongs[index].singerName ?? "",
                    ),
                  ),
                  IconButton(
                    onPressed: () => BottomDialog(
                      songImage:
                          state.allRecentlySongs[index].imageSource!,
                      songName: state.allRecentlySongs[index].name!,
                      singerName:
                          state.allRecentlySongs[index].singerName ?? "",
                      orientation: orientation,
                    ).showBottomDialog(context),
                    icon: const Icon(
                      Icons.more_vert,
                      color: Colors.white54,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
            onTap: () {
              final recentlyPlayedSong = state.allRecentlySongs[index];

              final songDataModel = SongDataModel(
                id: recentlyPlayedSong.id,
                name: recentlyPlayedSong.name,
                imageSource: recentlyPlayedSong.imageSource,
                fileSource: recentlyPlayedSong.fileSource,
                minute: recentlyPlayedSong.minute,
                second: recentlyPlayedSong.second,
                singerName: recentlyPlayedSong.singerName,
                album: null,
                albumId: recentlyPlayedSong.albumId,
                categories: null,
                translation: recentlyPlayedSong.translation,
              );

              final albumSongList = state.allRecentlySongs.map((song) {
                return MiniPlayerSongEntity(
                  id: song.id,
                  name: song.name,
                  imageSource: song.imageSource,
                  fileSource: song.fileSource,
                  minute: song.minute,
                  second: song.second,
                  singerName: song.singerName,
                  categories: [],
                  albumId: song.albumId,
                  album: '',
                  translation: song.translation,
                );
              }).toList();

              context.push(
                '/${PlaySongPage.routeName}',
                extra: {
                  'songName': songDataModel.name,
                  'songFile': songDataModel.fileSource,
                  'songID': songDataModel.id!,
                  'singerName': songDataModel.singerName,
                  'songImage': songDataModel.imageSource!,
                  'albumID': songDataModel.albumId!,
                  'pageName': "RecentlyPlaylist",
                  'albumSongList': albumSongList,
                  'songDataModel': songDataModel,
                  'categoryID': 0,
                  'translation': songDataModel.translation ?? '',
                  'isMiniPlaying': false,
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
