import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_pixels/image_pixels.dart';
import 'package:ritim/Features/Play_Song_Page/Domain/repositories/mini_player_repository.dart';
import '../../../Core/DI/injection.dart';
import '../../Playlist_Page/Presentation/Bloc/play_list_bloc/bloc.dart';
import '../../Playlist_Page/Presentation/Bloc/play_list_bloc/event.dart';
import 'package:ritim/Features/Singer_Page/Data/models/album_model.dart';
import '../../../data/data_base/models/save_song_model.dart';
import 'Bloc/play_button_state_bloc/bloc.dart';
import 'Bloc/play_button_state_bloc/event.dart';
import 'Bloc/song_control_bloc/audio_control_bloc.dart';
import 'Component/landscape/landscape_play_song_page.dart';
import 'Component/portrait/portrait_play_song_page.dart';
import 'package:ritim/Features/Play_Song_Page/Data/song_model.dart';
import 'package:ritim/Features/Play_Song_Page/Domain/entities/mini_player_entity.dart';

class PlaySongPage extends StatefulWidget {
  static String routeName = "PlaySongPage";

  final bool isMiniPlaying;

  const PlaySongPage({super.key, required this.isMiniPlaying});

  @override
  State<PlaySongPage> createState() => PlaySongPageState();
}

class PlaySongPageState extends State<PlaySongPage>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  int currentSongIndex = 0;
  final MiniPlayerRepository miniPlayerRepo =
  getIt<MiniPlayerRepository>();

  late final AnimationController _controller = AnimationController(
      duration: const Duration(milliseconds: 200), vsync: this, value: 1.0);

  @override
  void initState() {
    super.initState();
    // Deferring the Bloc event call until after the widget is fully built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final Map<String, dynamic> data =
          GoRouterState.of(context).extra as Map<String, dynamic>;
      SongDataModel songDataModel = data['songDataModel'];
      List<AlbumDataMusicModel> albumSongList =
          data['albumSongList'] as List<AlbumDataMusicModel>;

      final audioBloc = BlocProvider.of<AudioControlBloc>(context);

      if (widget.isMiniPlaying == false) {
        // بررسی: اگر آهنگ فعلی همین آهنگه، پخش رو دوباره شروع نکن
        if (audioBloc.state is! AudioPlayedState ||
            (audioBloc.state as AudioPlayedState).songModel.id !=
                songDataModel.id) {
          // فقط وقتی آهنگ متفاوتی انتخاب شده باشه:
          audioBloc.add(PlaySongEvent(
            currentSong: songDataModel,
            currentAlbum: albumSongList,
          ));
        }
      }

      String songName = data['songName'] as String;
      int songID = data['songID'] as int;
      String singerName = data['singerName'] as String;
      String songImage = data['songImage'] as String;
      String songFile = data['songFile'] as String;
      int categoryID = data["categoryID"] as int;
      int albumID = data['albumID'] as int;
      String translation = data['translation'] as String;
      List<AlbumDataMusicModel> songList =
          data['albumSongList'] as List<AlbumDataMusicModel>;


      final MiniPlayerEntity song = MiniPlayerEntity(
        songID: songID,
        songName: songName,
        songsSingerName: singerName,
        songImagePath: songImage,
        songFilePath: songFile,
        minute: songDataModel.minute,
        second: songDataModel.second,
        categoryID: categoryID,
        albumID: albumID,
        songList: songList.map(
              (item) => MiniPlayerSongEntity(
            id: item.id,
            name: item.name,
            imageSource: item.imageSource,
            fileSource: item.fileSource,
            minute: item.minute,
            second: item.second,
            singerName: item.singerName,
            albumId: item.albumId,
            album: item.album,
            translation: item.translation,
            categories: item.categories
                ?.map(
                  (category) => MiniPlayerCategoryEntity(
                id: category.id,
                imageSource: category.imageSource,
                title: category.title,
                musics: category.musics,
                creationDate: category.creationDate,
              ),
            )
                .toList(),
          ),
        ).toList(),
        translation: translation,
      );

      miniPlayerRepo.saveToMiniPlayer(song);

      miniPlayerRepo.saveToMiniPlayer(song);
      BlocProvider.of<PlaylistBloc>(context)
          .add(SearchSongIDEvent(songID: songID));

      context
          .read<PlayButtonStateBloc>()
          .add(SetPlayButtonStateEvent(playButtonState: true));

    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> data =
        GoRouterState.of(context).extra as Map<String, dynamic>;

    String songName = data['songName'] as String;
    int albumID = data['albumID'] as int;
    List<AlbumDataMusicModel> albumSongList =
        data['albumSongList'] as List<AlbumDataMusicModel>;
    String songImage = data['songImage'] as String;
    String pageName = data["pageName"] as String;
    int categoryID = data["categoryID"] as int;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        context.pop();
      },
      child: Scaffold(body: SafeArea(
        child: BlocBuilder<AudioControlBloc, AudioControlState>(
            builder: (context, state) {
          if (state is AudioPlayedState) {
            var songID = state.songModel.id;

            SaveSongModel recentlyPlayedSongIdModel = SaveSongModel(
                id: songID,
                singerName: state.songModel.singerName,
                audioFileAlbumId: albumID,
                audioFileSec: state.songModel.second,
                audioFileMin: state.songModel.minute,
                audioFilePath: state.songModel.fileSource,
                imageFilePath: songImage,
                songName: songName,
                translation: state.songModel.translation);

            return ImagePixels(
                imageProvider: NetworkImage(state.songModel.imageSource ?? ""),
                builder: (context, img) {
                  Orientation orientation = MediaQuery.of(context).orientation;

                  return Container(
                    width: double.infinity,
                    margin: EdgeInsets.only(
                        right: MediaQuery.of(context).size.width * 0.05,
                        left: MediaQuery.of(context).size.width * 0.05),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                          colors: [
                            Colors.black,
                            Colors.grey,
                            Colors.black,
                            Colors.black
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter),
                      image: DecorationImage(
                        image: NetworkImage(state.songModel.imageSource ?? ""),
                        fit: BoxFit.fitHeight,
                        colorFilter: ColorFilter.mode(
                            Colors.black.withValues(alpha: 0.2),
                            BlendMode.dstATop),
                      ),
                    ),
                    child: orientation == Orientation.portrait
                        ? PortraitPlaySongPage(
                            controller: _controller,
                            songID: state.songModel.id ?? 0,
                            songName: state.songModel.name ?? "Unknown",
                            singerName:
                                state.songModel.singerName ?? "Unknown Artist",
                            songFilePath: state.songModel.fileSource ?? "",
                            saveSongModel: recentlyPlayedSongIdModel,
                            minute: state.songModel.minute ?? "0",
                            second: state.songModel.second ?? "0",
                            songImagePath: state.songModel.imageSource ?? "",
                            albumAllSongsList: albumSongList,
                            albumID: albumID,
                            categoryID: categoryID,
                            translation: state.songModel.translation ??
                                "This song has no translation",
                            pageName: pageName,
                          )
                        : LandscapePlaySongPage(
                            controller: _controller,
                            songID: state.songModel.id ?? 0,
                            songName: state.songModel.name ?? "Unknown",
                            singerName:
                                state.songModel.singerName ?? "Unknown Artist",
                            songFilePath: state.songModel.fileSource ?? "",
                            saveSongModel: recentlyPlayedSongIdModel,
                            minute: state.songModel.minute ?? "0",
                            second: state.songModel.second ?? "0",
                            songImagePath: state.songModel.imageSource ?? "",
                            albumAllSongsList: albumSongList,
                            albumID: albumID,
                            categoryID: categoryID,
                            orientation: orientation,
                            pageName: pageName,
                            translation: state.songModel.translation ??
                                "This song has no translation"),
                  );
                });
          } else {
            return const Center(child: Text('Something went wrong'));
          }
        }),
      )),
    );
  }
}
