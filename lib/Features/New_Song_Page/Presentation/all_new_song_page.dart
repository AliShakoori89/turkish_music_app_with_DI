import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ritim/Core/Utils/widgets/dynamic_background.dart';
import '../../../Core/Utils/widgets/song_card.dart';
import '../../Play_Song_Page/Data/song_model.dart';
import '../../Play_Song_Page/Presentation/play_song_page.dart';
import '../../Play_Song_Page/Domain/entities/mini_player_entity.dart';
import 'Bloc/new_song_bloc/bloc.dart';
import 'Bloc/new_song_bloc/event.dart';
import 'Bloc/new_song_bloc/state.dart';

class AllNewSongsPage extends StatefulWidget {
  static String routeName = "AllNewSongsPage";

  const AllNewSongsPage({super.key});

  @override
  State<AllNewSongsPage> createState() => _AllNewSongsPageState();
}

class _AllNewSongsPageState extends State<AllNewSongsPage> {
  @override
  void initState() {
    super.initState();
    BlocProvider.of<NewSongBloc>(context).add(GetAllNewSongEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DynamicBackground(
        child: BlocBuilder<NewSongBloc, NewSongState>(
          builder: (context, state) {
            final allNewSongs = state.allNewSong;

            return CustomScrollView(
              slivers: [
                // Collapsing App Bar for New Songs
                SliverAppBar(
                  expandedHeight: 300,
                  pinned: true,
                  stretch: true,
                  backgroundColor: const Color(0xff192028),
                  flexibleSpace: FlexibleSpaceBar(
                    title: const Text(
                      'New Releases',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                        shadows: [Shadow(color: Colors.black, blurRadius: 10)],
                      ),
                    ),
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (allNewSongs.isNotEmpty)
                          CachedNetworkImage(
                            imageUrl: allNewSongs[0].imageSource!,
                            fit: BoxFit.cover,
                          )
                        else
                          Container(color: Colors.black),
                        // Overlay Gradient
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                const Color(0xff0f0f0f).withAlpha(8),
                                const Color(0xff0f0f0f),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: Colors.white),
                    onPressed: () => context.pop(),
                  ),
                ),

                // Song List
                if (state.status.isLoading)
                  const SliverFillRemaining(
                    child: Center(
                        child: CircularProgressIndicator(
                            color: Color(0xffb188ef))),
                  )
                else if (state.status.isSuccess && allNewSongs.isNotEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 120),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final song = allNewSongs[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: InkWell(
                              onTap: () {
                                SongDataModel songDataModel = SongDataModel(
                                  id: song.id,
                                  name: song.name,
                                  imageSource: song.imageSource,
                                  fileSource: song.fileSource,
                                  minute: song.minute,
                                  second: song.second,
                                  singerName: song.singerName,
                                  album: null,
                                  albumId: song.albumId,
                                  categories: null,
                                  translation: song.translation,
                                );

                                context.push(
                                  '/${PlaySongPage.routeName}',
                                  extra: {
                                    'songName': songDataModel.name,
                                    'songFile': songDataModel.fileSource,
                                    'songID': songDataModel.id!,
                                    'singerName': songDataModel.singerName,
                                    'songImage': songDataModel.imageSource,
                                    'albumID': songDataModel.albumId!,
                                    'pageName': "AllNewSongsPage",
                                    'albumSongList': state.allNewSong
                                        .map(
                                          (music) => MiniPlayerSongEntity(
                                            id: music.id,
                                            name: music.name,
                                            imageSource: music.imageSource,
                                            fileSource: music.fileSource,
                                            minute: music.minute,
                                            second: music.second,
                                            singerName: music.singerName,
                                            albumId: music.albumId,
                                            translation: music.translation,
                                          ),
                                        )
                                        .toList(),
                                    'songDataModel': songDataModel,
                                    'translation':
                                        songDataModel.translation ?? '',
                                    'categoryID': 0,
                                    'isMiniPlaying': false,
                                  },
                                );
                              },
                              child: Row(
                                children: [
                                  Text(
                                    (index + 1).toString().padLeft(2, '0'),
                                    style: TextStyle(
                                      color: Colors.white.withAlpha(3),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(width: 15),
                                  Expanded(
                                    child: SongCard(
                                      songName: song.name!,
                                      imgPath: song.imageSource!,
                                      singerName: song.singerName!,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                        childCount: allNewSongs.length,
                      ),
                    ),
                  )
                else if (state.status.isError)
                  const SliverFillRemaining(
                    child: Center(
                      child: Text("Error loading new songs",
                          style: TextStyle(color: Colors.white54)),
                    ),
                  )
                else
                  const SliverFillRemaining(
                    child: Center(
                      child: Text("No new songs found",
                          style: TextStyle(color: Colors.white54)),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
