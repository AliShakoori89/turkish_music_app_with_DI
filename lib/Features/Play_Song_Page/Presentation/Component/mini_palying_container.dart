import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ritim/Features/Play_Song_Page/Presentation/Component/play_button.dart';
import 'package:ritim/Features/Play_Song_Page/Domain/repositories/mini_player_repository.dart';
import '../../../../Core/DI/injection.dart';
import '../../../../Core/Utils/widgets/singer_name_track_name_image.dart';
import '../../../Playlist_Page/Presentation/Bloc/play_list_bloc/bloc.dart';
import '../../Data/song_model.dart';
import '../play_song_page.dart';
import '../Bloc/play_button_state_bloc/bloc.dart';
import '../Bloc/play_button_state_bloc/event.dart';
import '../Bloc/song_control_bloc/audio_control_bloc.dart';
import '../../Domain/entities/mini_player_entity.dart';

class MiniPlayingContainer extends StatefulWidget {
  const MiniPlayingContainer({super.key});

  @override
  State<MiniPlayingContainer> createState() => _MiniPlayingContainerState();
}

class _MiniPlayingContainerState extends State<MiniPlayingContainer>
    with SingleTickerProviderStateMixin {
  final MiniPlayerRepository currentSong =
  getIt<MiniPlayerRepository>();
  late AnimationController _appearanceController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _appearanceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _appearanceController,
      curve: Curves.easeIn,
    );
    _appearanceController.forward();
  }

  @override
  void dispose() {
    _appearanceController.dispose();
    super.dispose();
  }
  void _navigateToPlayer(BuildContext context) {
    BlocProvider.of<AudioControlBloc>(context).add(ResumeSongEvent());
    BlocProvider.of<PlayButtonStateBloc>(context)
        .add(SetPlayButtonStateEvent(playButtonState: true));

    SongDataModel songDataModel = SongDataModel(
        id: currentSong.song!.songID,
        name: currentSong.song!.songName,
        imageSource: currentSong.song!.songImagePath,
        fileSource: currentSong.song!.songFilePath,
        minute: currentSong.song!.minute,
        second: currentSong.song!.second,
        singerName: currentSong.song!.songsSingerName,
        album: null,
        albumId: currentSong.song!.albumID,
        categories: null,
        translation: currentSong.song!.translation);

    final albumSongList = currentSong.song!.songList == null
        ? <MiniPlayerSongEntity>[]
        : currentSong.song!.songList!;

    context.push(
      '/${PlaySongPage.routeName}',
      extra: {
        'songName': songDataModel.name,
        'songFile': songDataModel.fileSource,
        'songID': songDataModel.id!,
        'singerName': songDataModel.singerName,
        'songImage': songDataModel.imageSource!,
        'albumID': songDataModel.albumId ?? 0,
        'pageName': 'miniPlayingContainer',
        'albumSongList': albumSongList,
        'songDataModel': songDataModel,
        'categoryID': currentSong.song!.categoryID,
        'translation': songDataModel.translation ?? '',
        'isMiniPlaying': true
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: StreamBuilder(
        stream: currentSong.getMiniPlayerStream(),
        builder: (context, snapshot) {
          if (currentSong.song == null) {
            return const SizedBox.shrink();
          }

          return FadeTransition(
            opacity: _fadeAnimation,
            child: GestureDetector(
              onTap: () => _navigateToPlayer(context),
              onVerticalDragUpdate: (details) {
                if (details.primaryDelta! < -10) {
                  _navigateToPlayer(context);
                }
              },
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                height: 75,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xffb188ef).withValues(alpha: 0.15),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.15),
                          width: 1,
                        ),
                      ),
                      child: Stack(
                        children: [
                          // Ù†ÙˆØ§Ø± Ù¾ÛŒØ´Ø±ÙØª Ø¨Ø§Ø±ÛŒÚ© Ø¯Ø± Ù„Ø¨Ù‡ Ø¨Ø§Ù„Ø§ÛŒÛŒ
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              height: 2,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.1),
                              ),
                              child: FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor:
                                    1, // Ø§ÛŒÙ† Ø¨Ø§ÛŒØ¯ Ø¨Ù‡ Ø§Ø³ØªØ±ÛŒÙ… Ù…ÙˆØ²ÛŒÚ© ÙˆØµÙ„ Ø´ÙˆØ¯
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: Color(0xff05020a),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Color(0xff0f0917),
                                        blurRadius: 4,
                                        spreadRadius: 1,
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              // Ú©Ø§ÙˆØ± Ø¢Ù‡Ù†Ú¯ Ùˆ Ø§Ø·Ù„Ø§Ø¹Ø§Øª
                              Expanded(
                                child: SingerNameTrackNameImage(
                                  songName: currentSong.song!.songName ?? "",
                                  singerName:
                                      currentSong.song!.songsSingerName ?? "",
                                  imagePath:
                                      currentSong.song!.songImagePath ?? "",
                                  align: MainAxisAlignment.start,
                                ),
                              ),
                              // Ø¯Ú©Ù…Ù‡â€ŒÙ‡Ø§ÛŒ Ú©Ù†ØªØ±Ù„ÛŒ
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                        Icons.skip_previous_rounded,
                                        color: Colors.white70,
                                        size: 28),
                                    onPressed: () {
                                      if (currentSong.song?.songList != null) {
                                        context.read<AudioControlBloc>().add(
                                              PlayPreviousSongEvent(
                                                currentAlbum:
                                                currentSong.song!.songList!,
                                                singerName: currentSong.song!
                                                        .songsSingerName ??
                                                    "",
                                                playlistBloc: context
                                                    .read<PlaylistBloc>(),
                                                playButtonStateBloc:
                                                    context.read<
                                                        PlayButtonStateBloc>(),
                                              ),
                                            );
                                      }
                                    },
                                  ),
                                  PlayButton(),
                                  IconButton(
                                    icon: const Icon(Icons.skip_next_rounded,
                                        color: Colors.white70, size: 28),
                                    onPressed: () {
                                      if (currentSong.song?.songList != null) {
                                        context.read<AudioControlBloc>().add(
                                              PlayNextSongEvent(
                                                currentAlbum:
                                                currentSong.song!.songList!,
                                                singerName: currentSong.song!
                                                        .songsSingerName ??
                                                    "",
                                                playlistBloc: context
                                                    .read<PlaylistBloc>(),
                                                playButtonStateBloc:
                                                    context.read<
                                                        PlayButtonStateBloc>(),
                                              ),
                                            );
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
