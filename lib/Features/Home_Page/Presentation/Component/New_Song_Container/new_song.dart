import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../custom_error_text.dart';
import 'new_music_shimmer_container.dart';
import 'package:ritim/Features/New_Song_Page/Domain/entities/new_song_entity.dart';
import 'package:ritim/Features/New_Song_Page/Presentation/Bloc/new_song_bloc/bloc.dart';
import 'package:ritim/Features/New_Song_Page/Presentation/Bloc/new_song_bloc/event.dart';
import 'package:ritim/Features/New_Song_Page/Presentation/Bloc/new_song_bloc/state.dart';
import '../../../../Play_Song_Page/Data/song_model.dart';
import '../../../../Play_Song_Page/Presentation/play_song_page.dart';
import '../../../../Play_Song_Page/Domain/entities/mini_player_entity.dart';

class NewSong extends StatefulWidget {
  const NewSong({super.key});

  @override
  State<NewSong> createState() => _NewSongState();
}

class _NewSongState extends State<NewSong> {
  @override
  void initState() {
    BlocProvider.of<NewSongBloc>(context).add(GetNewSongEvent());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    Orientation orientation = MediaQuery.of(context).orientation;

    return BlocBuilder<NewSongBloc, NewSongState>(builder: (context, state) {
      List<NewSongEntity> newSong = state.newSong;

      if (kDebugMode) {
        print(width);
      }

      if (state.status.isLoading) {
        return NewSongShimmerContainer();
      } else if (state.status.isSuccess) {
        return Padding(
            padding: const EdgeInsets.only(top: 10),
            child: CarouselSlider(
                options: CarouselOptions(
                  height: 200,
                  // height: orientation == Orientation.portrait
                  //     ? 200
                  //     : width < 700
                  //     ? 400
                  //     : width < 900
                  //     ? 500
                  //     : 200,
                  viewportFraction: orientation == Orientation.portrait
                      ? width < 700
                          ? 0.7
                          : 0.3
                      : 0.3,
                  enlargeStrategy: CenterPageEnlargeStrategy.zoom,
                  clipBehavior: Clip.hardEdge,
                  autoPlay: true,
                  enlargeCenterPage: true,
                  pageSnapping: true,
                  autoPlayInterval: const Duration(seconds: 10),
                  autoPlayAnimationDuration: const Duration(milliseconds: 2000),
                  autoPlayCurve: Curves.fastOutSlowIn,
                  pauseAutoPlayOnTouch: true,
                  onPageChanged: (index, reason) {
                    setState(() {});
                  },
                ),
                items: List.generate(newSong.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: InkWell(
                      onTap: () {
                        // context
                        //     .read<PlayButtonStateBloc>()
                        //     .add(SetPlayButtonStateEvent(playButtonState: true));

                        SongDataModel songDataModel = SongDataModel(
                            id: state.newSong[index].id,
                            name: state.newSong[index].name,
                            imageSource: state.newSong[index].imageSource,
                            fileSource: state.newSong[index].fileSource,
                            minute: state.newSong[index].minute,
                            second: state.newSong[index].second,
                            singerName: state.newSong[index].singerName,
                            album: null,
                            albumId: state.newSong[index].albumId,
                            categories: null,
                            translation: state.newSong[index].translation);

                        context.push(
                          '/${PlaySongPage.routeName}',
                          extra: {
                            'songName': songDataModel.name,
                            'songFile': songDataModel.fileSource,
                            'songID': songDataModel.id!,
                            'singerName': songDataModel.singerName,
                            'songImage': songDataModel.imageSource,
                            'albumID': songDataModel.albumId!,
                            'pageName': "NewSong",
                            'albumSongList': state.newSong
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
                            'categoryID': 0,
                            'translation': songDataModel.translation ?? '',
                            'isMiniPlaying': false
                          },
                        );
                      },
                      child: CachedNetworkImage(
                        imageUrl: newSong[index].imageSource!,
                        imageBuilder: (context, imageProvider) => Container(
                          width: orientation == Orientation.portrait
                              ? null
                              : MediaQuery.of(context).size.width / 2,
                          decoration: BoxDecoration(
                            border: Border.all(
                              width: 1,
                              color: Colors.purple.withValues(alpha: 0.5),
                              strokeAlign: BorderSide.strokeAlignOutside,
                            ),
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(25),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                // Ã˜Â¨ÃšÂ© ÃšÂ¯Ã˜Â±Ã˜Â§Ã™â€ Ã˜Â¯
                                Transform.scale(
                                  scale: 1.3,
                                  child: ImageFiltered(
                                    imageFilter: ImageFilter.blur(
                                      sigmaX: 30,
                                      sigmaY: 30,
                                    ),
                                    child: Image(
                                      image: imageProvider,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),

                                // Ã™â€žÃ˜Â§Ã›Å’Ã™â€¡ Ã˜ÂªÃ›Å’Ã˜Â±Ã™â€¡
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.black.withValues(alpha: 0.2),
                                        Colors.black.withValues(alpha: 0.8),
                                      ],
                                    ),
                                  ),
                                ),

                                // ÃšÂ©Ã˜Â§Ã™Ë†Ã˜Â± Ã˜Â§Ã˜ÂµÃ™â€žÃ›Å’
                                Center(
                                  child: Container(
                                    width: 220,
                                    height: 220,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black
                                              .withValues(alpha: 0.4),
                                          blurRadius: 30,
                                          offset: const Offset(0, 15),
                                        ),
                                      ],
                                      image: DecorationImage(
                                        image: imageProvider,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        placeholder: (context, url) =>
                            NewSongShimmerContainer(),
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.error),
                      ),
                    ),
                  );
                })));
      } else if (state.status.isError) {
        return CustomErrorText();
      } else {
        return NewSongShimmerContainer();
      }
    });
  }
}
