import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shaky_animated_listview/widgets/animated_gridview.dart';
import 'package:ritim/Core/Utils/widgets/title.dart';
import 'package:ritim/Features/Home_Page/Presentation/Bloc/New_Album_Bloc/state.dart';
import '../../../../Play_Song_Page/Domain/entities/mini_player_entity.dart';
import '../../Bloc/New_Album_Bloc/bloc.dart';
import '../../Bloc/New_Album_Bloc/event.dart';
import '../New_Song_Container/new_music_shimmer_container.dart';
import '../../../../../Core/Utils/widgets/under_image_singer_and_song_name.dart';
import '../../../../Play_Song_Page/Data/song_model.dart';
import '../../../../Play_Song_Page/Presentation/play_song_page.dart';
import '../custom_error_text.dart';
import 'new_album_shimmer_container.dart';

class NewAlbumContainer extends StatefulWidget {
  const NewAlbumContainer({super.key});

  @override
  State<NewAlbumContainer> createState() => _NewAlbumContainerState();
}

class _NewAlbumContainerState extends State<NewAlbumContainer> {
  @override
  void initState() {
    BlocProvider.of<NewAlbumBloc>(context).add(GetNewAlbumEvent());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    Orientation orientation = MediaQuery.of(context).orientation;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(height: 10),
        TitleText(title: "New Album", haveSeeAll: false),
        Padding(
            padding: EdgeInsets.only(
              top: 30,
              left: MediaQuery.of(context).size.width * 0.09,
              right: MediaQuery.of(context).size.width * 0.09,
            ),
            child: BlocBuilder<NewAlbumBloc, NewAlbumState>(
                builder: (context, state) {
              var newAlbum = state.newAlbum;
              var width = MediaQuery.of(context).size.width;

              if (state.status.isLoading) {
                return NewAlbumShimmerContainer();
              } else if (state.status.isSuccess) {
                return SizedBox(
                  height: orientation == Orientation.portrait
                      ? width < 500
                          ? 350
                          : 500
                      : 300,
                  child: orientation == Orientation.portrait
                      ? AnimatedGridView(
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          mainAxisExtent: width < 500 ? 180 : 250,
                          crossAxisSpacing: 50,
                          cacheExtent: 1000,
                          children: List.generate(newAlbum.length, (index) {
                            return GestureDetector(
                              onTap: () {
                                final List<MiniPlayerSongEntity> newAlbumMusics =
                                    [];

                                for (int i = 0; i < newAlbum.length; i++) {
                                  MiniPlayerSongEntity albumsMusic =
                                      MiniPlayerSongEntity(
                                          id: state
                                              .newAlbum[index].musics![i].id,
                                          name: state
                                              .newAlbum[index].musics![i].name,
                                          imageSource: state.newAlbum[index]
                                              .musics![i].imageSource,
                                          fileSource: state.newAlbum[index]
                                              .musics![i].fileSource!,
                                          minute: state.newAlbum[index]
                                              .musics![i].minute,
                                          second: state.newAlbum[index]
                                              .musics![i].second,
                                          singerName:
                                              state
                                                  .newAlbum[index].singer!.name,
                                          album: null,
                                          albumId: state
                                              .newAlbum[index].musics![i].id,
                                          categories: null,
                                          translation: state.newAlbum[index]
                                              .musics![i].translation);

                                  newAlbumMusics.add(albumsMusic);
                                }

                                SongDataModel firstSong = SongDataModel(
                                    id: state.newAlbum[index].musics!.first.id,
                                    name: state
                                        .newAlbum[index].musics!.first.name,
                                    imageSource: state.newAlbum[index].musics!
                                        .first.imageSource,
                                    fileSource: state.newAlbum[index].musics!
                                        .first.fileSource,
                                    minute: state
                                        .newAlbum[index].musics!.first.minute,
                                    second: state
                                        .newAlbum[index].musics!.first.second,
                                    singerName:
                                        state.newAlbum[index].singer!.name,
                                    album: null,
                                    albumId:
                                        state.newAlbum[index].musics!.first.id,
                                    categories: null,
                                    translation: state.newAlbum[index].musics!
                                        .first.translation);

                                context.push(
                                  '/${PlaySongPage.routeName}',
                                  extra: {
                                    'songName': newAlbumMusics.first.name,
                                    'songFile': newAlbumMusics.first.fileSource,
                                    'songID': newAlbumMusics.first.id!,
                                    'singerName':
                                        newAlbumMusics.first.singerName,
                                    'songImage':
                                        newAlbumMusics.first.imageSource,
                                    'albumID': newAlbumMusics.first.albumId!,
                                    'pageName': "NewAlbumContainer",
                                    'albumSongList': newAlbumMusics,
                                    'songDataModel': firstSong,
                                    'categoryID': 0,
                                    'translation':
                                        newAlbumMusics.first.translation ?? '',
                                    'isMiniPlaying': false
                                  },
                                );
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                      flex: 5,
                                      child: CachedNetworkImage(
                                        imageUrl: newAlbum[index].imageSource!,
                                        imageBuilder:
                                            (context, imageProvider) =>
                                                Container(
                                          decoration: BoxDecoration(
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.purple
                                                      .withValues(alpha: 0.5),
                                                  blurRadius: 10.0,
                                                ),
                                              ],
                                              borderRadius:
                                                  BorderRadius.circular(15),
                                              image: DecorationImage(
                                                  image: NetworkImage(
                                                      newAlbum[index]
                                                          .imageSource!),
                                                  fit: BoxFit.fill)),
                                          width: double.infinity,
                                        ),
                                        placeholder: (context, url) =>
                                            NewSongShimmerContainer(),
                                        errorWidget: (context, url, error) =>
                                            Icon(Icons.error),
                                      )),
                                  Expanded(
                                    flex: 2,
                                    child: UnderImageSingerAndSongName(
                                        singerName:
                                            newAlbum[index].singer?.name,
                                        albumName: newAlbum[index].name,
                                        isArtist: true),
                                  ),
                                ],
                              ),
                            );
                          }))
                      : AnimatedGridView(
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 4,
                          mainAxisExtent: 220,
                          crossAxisSpacing: 20,
                          cacheExtent: 1000,
                          children: List.generate(newAlbum.length, (index) {
                            return GestureDetector(
                              onTap: () {
                                final List<MiniPlayerSongEntity> newAlbumMusics =
                                    [];

                                for (int i = 0;
                                    i < state.newAlbum[index].musics!.length;
                                    i++) {
                                  MiniPlayerSongEntity albumsMusic =
                                      MiniPlayerSongEntity(
                                          id: state
                                              .newAlbum[index].musics![i].id,
                                          name: state
                                              .newAlbum[index].musics![i].name,
                                          imageSource: state.newAlbum[index]
                                              .musics![i].imageSource,
                                          fileSource: state.newAlbum[index]
                                              .musics![i].fileSource!,
                                          minute: state.newAlbum[index]
                                              .musics![i].minute,
                                          second: state.newAlbum[index]
                                              .musics![i].second,
                                          singerName:
                                              state
                                                  .newAlbum[index].singer!.name,
                                          album: null,
                                          albumId: state
                                              .newAlbum[index].musics![i].id,
                                          categories: null,
                                          translation: state.newAlbum[index]
                                              .musics![i].translation);

                                  newAlbumMusics.add(albumsMusic);
                                }

                                SongDataModel firstSong = SongDataModel(
                                    id: state.newAlbum[index].musics!.first.id,
                                    name: state
                                        .newAlbum[index].musics!.first.name,
                                    imageSource: state.newAlbum[index].musics!
                                        .first.imageSource,
                                    fileSource: state.newAlbum[index].musics!
                                        .first.fileSource!,
                                    minute: state
                                        .newAlbum[index].musics!.first.minute,
                                    second: state
                                        .newAlbum[index].musics!.first.second,
                                    singerName:
                                        state.newAlbum[index].singer!.name,
                                    album: null,
                                    albumId:
                                        state.newAlbum[index].musics!.first.id,
                                    categories: null,
                                    translation: state.newAlbum[index].musics!
                                        .first.translation);

                                context.push(
                                  '/${PlaySongPage.routeName}',
                                  extra: {
                                    'songName': newAlbumMusics.first.name,
                                    'songFile': newAlbumMusics.first.fileSource,
                                    'songID': newAlbumMusics.first.id!,
                                    'singerName':
                                        newAlbumMusics.first.singerName,
                                    'songImage':
                                        newAlbumMusics.first.imageSource,
                                    'albumID': newAlbumMusics.first.albumId!,
                                    'pageName': "NewAlbumContainer",
                                    'albumSongList': newAlbumMusics,
                                    'songDataModel': firstSong,
                                    'categoryID': 0,
                                    'translation':
                                        newAlbumMusics.first.translation ?? '',
                                    'isMiniPlaying': false
                                  },
                                );
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                      flex: 4,
                                      child: CachedNetworkImage(
                                        imageUrl: newAlbum[index].imageSource!,
                                        imageBuilder:
                                            (context, imageProvider) =>
                                                Container(
                                          decoration: BoxDecoration(
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.purple
                                                      .withValues(alpha: 0.5),
                                                  blurRadius: 10.0,
                                                ),
                                              ],
                                              borderRadius:
                                                  BorderRadius.circular(15),
                                              image: DecorationImage(
                                                  image: NetworkImage(
                                                      newAlbum[index]
                                                          .imageSource!),
                                                  fit: BoxFit.fill)),
                                          width: double.infinity,
                                        ),
                                        placeholder: (context, url) =>
                                            NewSongShimmerContainer(),
                                        errorWidget: (context, url, error) =>
                                            Icon(Icons.error),
                                      )),
                                  Expanded(
                                    flex: 1,
                                    child: UnderImageSingerAndSongName(
                                        singerName:
                                            newAlbum[index].singer?.name,
                                        albumName: newAlbum[index].name,
                                        isArtist: true),
                                  ),
                                ],
                              ),
                            );
                          })),
                );
              } else if (state.status.isError) {
                if (kDebugMode) {
                  print('state.status.isError');
                }
                return CustomErrorText();
              }
              return NewAlbumShimmerContainer();
            })),
        const SizedBox(
          height: 10,
        ),
      ],
    );
  }
}
