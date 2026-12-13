import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../Playlist_Page/Presentation/Bloc/play_list_bloc/bloc.dart';
import '../../../Playlist_Page/Presentation/Bloc/play_list_bloc/event.dart';
import 'playing_page_album_song_list_shimmer.dart';
import '../../../../Core/Utils/widgets/no_image.dart';
import '../../../Singer_Page/Data/models/album_model.dart';
import '../../Data/song_model.dart';
import '../Bloc/play_button_state_bloc/bloc.dart';
import '../Bloc/play_button_state_bloc/event.dart';
import '../Bloc/song_control_bloc/audio_control_bloc.dart';

class ContainerAllSongsList extends StatefulWidget {
  final List<AlbumDataMusicModel> categoryAllSongs;
  final String songName;
  final String singerName;
  final int songID;
  final String translation;
  final String pageName;

  const ContainerAllSongsList(
      {super.key,
      required this.categoryAllSongs,
      required this.songName,
      required this.singerName,
      required this.songID,
      required this.translation,
      required this.pageName});

  @override
  State<ContainerAllSongsList> createState() => _ContainerAllSongsListState();
}

class _ContainerAllSongsListState extends State<ContainerAllSongsList>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  @override
  void initState() {
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      setState(() {});
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TabBar(
          unselectedLabelColor: Colors.grey,
          labelColor: Colors.red,
          tabs: [
            Tab(
              text: 'Songs List',
            ),
            Tab(
              text: 'Translate',
            )
          ],
          controller: tabController,
          indicatorSize: TabBarIndicatorSize.tab,
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: IndexedStack(
            index: tabController.index,
            children: [
              ListView.builder(
                scrollCacheExtent: ScrollCacheExtent.pixels(1000),
                itemCount: widget.categoryAllSongs.length,
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemBuilder: (BuildContext context, int index) {
                  return InkWell(
                    onTap: () {
                      SongDataModel songDataModel = SongDataModel(
                        id: widget.categoryAllSongs[index].id,
                        name: widget.categoryAllSongs[index].name,
                        imageSource: widget.categoryAllSongs[index].imageSource,
                        fileSource: widget.categoryAllSongs[index].fileSource,
                        minute: widget.categoryAllSongs[index].minute,
                        second: widget.categoryAllSongs[index].second,
                        singerName: widget.categoryAllSongs[index].singerName,
                        album: null,
                        albumId: widget.categoryAllSongs[index].albumId,
                        categories: null,
                      );

                      context.read<AudioControlBloc>().add(
                          PlaySelectedSongEvent(
                              currentSong: songDataModel,
                              currentAlbum: widget.categoryAllSongs,
                              playlistBloc: context.read<PlaylistBloc>(),
                              playButtonStateBloc:
                                  context.read<PlayButtonStateBloc>()));

                      context
                          .read<PlayButtonStateBloc>()
                          .add(SetPlayButtonStateEvent(playButtonState: true));

                      BlocProvider.of<PlaylistBloc>(context)
                          .add(SearchSongIDEvent(songID: widget.songID));
                    },
                    child: Container(
                      decoration: BoxDecoration(
                          color: widget.categoryAllSongs[index].name ==
                                  widget.songName
                              ? Colors.white30.withValues(alpha: 0.5)
                              : Colors.white30.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(15)),
                      margin: const EdgeInsets.only(
                        top: 15,
                      ),
                      child: Container(
                        margin: const EdgeInsets.only(right: 20, left: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              flex: 5,
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 1,
                                    child: Container(
                                      height: 50,
                                      width: 40,
                                      margin: const EdgeInsets.only(right: 5),
                                      child: CachedNetworkImage(
                                          fit: BoxFit.fill,
                                          imageUrl: widget
                                                  .categoryAllSongs[index]
                                                  .imageSource ??
                                              "",
                                          imageBuilder: (context,
                                                  imageProvider) =>
                                              Container(
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(15),
                                                  image: DecorationImage(
                                                      image: imageProvider,
                                                      fit: BoxFit.fill),
                                                ),
                                              ),
                                          placeholder: (context, url) =>
                                              PlayingPageAlbumSongListShimmer(),
                                          errorWidget: (context, url, error) =>
                                              NoImage()),
                                    ),
                                  ),
                                  const SizedBox(
                                    width: 5,
                                  ),
                                  Expanded(
                                    flex: 4,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          widget.categoryAllSongs[index].name!,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        if (widget.pageName != "SingerPage")
                                          Text(
                                            widget.categoryAllSongs[index]
                                                    .singerName ??
                                                "",
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.white54),
                                          )
                                      ],
                                    ),
                                  )
                                ],
                              ),
                            ),
                            widget.categoryAllSongs[index].name ==
                                    widget.songName
                                ? Expanded(
                                    flex: 1,
                                    child: SizedBox(
                                        height: 50,
                                        child: Icon(Icons.play_arrow)))
                                : Expanded(flex: 1, child: Container())
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              Center(
                child: Container(
                  padding: EdgeInsets.all(16),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: _parseAndBuildTranslation(widget.translation),
                    ),
                  ),
                ),
              )
            ],
          ),
        )
      ],
    );
  }

  List<Widget> _parseAndBuildTranslation(String rawText) {
    // با فرض اینکه هر خط ترکی و فارسی پشت هم اومده و با فاصله جدا شده
    final parts = rawText
        .split(RegExp(r'(?<=[آ-ی]) (?=[A-Z])')); // جداسازی بین فارسی و ترکی

    List<Widget> widgets = [];

    for (final part in parts) {
      final lines = part.trim().split(RegExp(r'\s{2,}|\n+'));

      for (int i = 0; i < lines.length; i += 2) {
        final turkish = lines[i].trim();
        final persian = (i + 1 < lines.length) ? lines[i + 1].trim() : "";

        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  turkish,
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16),
                ),
                SizedBox(height: 4),
                Text(
                  persian,
                  style: TextStyle(color: Colors.white70, fontSize: 15),
                ),
              ],
            ),
          ),
        );
      }
    }

    return widgets;
  }
}
