import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../Core/Utils/widgets/custom_indicator.dart';
import '../../../Core/Utils/widgets/song_card.dart';
import '../../Play_Song_Page/Data/song_model.dart';
import '../../Play_Song_Page/Presentation/play_song_page.dart';
import '../../Play_Song_Page/Domain/entities/mini_player_entity.dart';
import 'Bloc/play_list_bloc/bloc.dart';
import 'Bloc/play_list_bloc/event.dart';
import 'Bloc/play_list_bloc/state.dart';

class PlaylistPage extends StatefulWidget {
  static String routeName = "PlaylistPage";

  const PlaylistPage({super.key});

  @override
  State<PlaylistPage> createState() => _PlaylistPageState();
}

class _PlaylistPageState extends State<PlaylistPage> {
  @override
  void initState() {
    super.initState();
    context.read<PlaylistBloc>().add(GetAllMusicInPlaylistEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text("Playlist"),
          centerTitle: true,
        ),
        body: Container(
          margin: EdgeInsets.only(left: 5, right: 5),
          child: BlocBuilder<PlaylistBloc, PlaylistState>(
              builder: (context, state) {
            if (state.status.isLoading) {
              return CustomIndicator();
            } else if (state.status.isSuccess) {
              return ListView.builder(
                  scrollCacheExtent: ScrollCacheExtent.pixels(1000),
                  scrollDirection: Axis.vertical,
                  itemCount: state.playlistSongs.length,
                  itemBuilder: (BuildContext context, int index) {
                    return GestureDetector(
                      onTap: () {
                        SongDataModel songDataModel = SongDataModel(
                            id: state.playlistSongs[index].id,
                            name: state.playlistSongs[index].name,
                            imageSource: state.playlistSongs[index].imageSource,
                            fileSource: state.playlistSongs[index].fileSource,
                            minute: state.playlistSongs[index].minute,
                            second: state.playlistSongs[index].second,
                            singerName: state.playlistSongs[index].singerName,
                            album: null,
                            albumId: state.playlistSongs[index].albumId,
                            categories: null,
                            translation:
                                state.playlistSongs[index].translation);

                        List<MiniPlayerSongEntity> playListSongs = [];
                        for (int i = 0; i < state.playlistSongs.length; i++) {
                          MiniPlayerSongEntity albumDataMusicModel =
                              MiniPlayerSongEntity(
                                  id: state.playlistSongs[i].id,
                                  name: state.playlistSongs[i].name,
                                  imageSource:
                                      state.playlistSongs[i].imageSource,
                                  fileSource: state.playlistSongs[i].fileSource,
                                  singerName: state.playlistSongs[i].singerName,
                                  categories: null,
                                  album: null,
                                  albumId: state.playlistSongs[i].albumId,
                                  second: state.playlistSongs[i].second,
                                  minute: state.playlistSongs[i].minute,
                                  translation:
                                      state.playlistSongs[i].translation);

                          playListSongs.add(albumDataMusicModel);
                        }

                        context.push(
                          '/${PlaySongPage.routeName}',
                          extra: {
                            'songName': songDataModel.name,
                            'songFile': songDataModel.fileSource,
                            'songID': songDataModel.id!,
                            'singerName': songDataModel.singerName,
                            'songImage': songDataModel.imageSource!,
                            'albumID': songDataModel.albumId!,
                            'pageName': "PlaylistPage",
                            'albumSongList': playListSongs,
                            'songDataModel': songDataModel,
                            'categoryID': 0,
                            'translation': songDataModel.translation ?? '',
                            'isMiniPlaying': false
                          },
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: SongCard(
                                songName: state.playlistSongs[index].name!,
                                imgPath:
                                    state.playlistSongs[index].imageSource!,
                                singerName:
                                    state.playlistSongs[index].singerName!,
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                BlocProvider.of<PlaylistBloc>(context).add(
                                    RemoveMusicFromPlaylistEvent(
                                        songID:
                                            state.playlistSongs[index].id!));
                              },
                              icon: const Icon(Icons.close,
                                  color: Colors.white54, size: 20),
                            )
                          ],
                        ),
                      ),
                    );
                  });
            } else if (state.status.isError) {
              return Center(
                child: Text("Error"),
              );
            }
            return Container();
          }),
        ));
  }
}
