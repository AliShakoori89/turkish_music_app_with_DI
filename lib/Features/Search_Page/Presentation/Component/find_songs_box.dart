import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import '../../../Play_Song_Page/Data/song_model.dart';
import '../../../Play_Song_Page/Presentation/play_song_page.dart';
import '../../../Play_Song_Page/Domain/entities/mini_player_entity.dart';
import '../../../Song_Page/Domain/entities/song_entity.dart';
import '../../../Song_Page/Presentation/Bloc/song_bloc/bloc.dart';
import '../../../Song_Page/Presentation/Bloc/song_bloc/state.dart';

class FindSongsBox extends StatelessWidget {
  const FindSongsBox({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SongBloc, SongState>(builder: (context, state) {
      List<SongEntity> allSong = state.allSongList;

      if (state.searchStatus.isLoading) {
        return Center(
          child: LoadingAnimationWidget.staggeredDotsWave(
            color: const Color(0xffb188ef),
            size: 40,
          ),
        );
      } else if (state.searchStatus.isSuccess) {
        if (allSong.isEmpty) {
          return const _EmptyState(message: "No songs found");
        }
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          itemCount: allSong.length,
          itemBuilder: (context, index) {
            final song = allSong[index];
            return _SearchItemTile(
              title: song.name ?? "Unknown",
              subtitle: song.singerName ?? "Unknown Artist",
              imageUrl: song.imageSource ?? "",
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
                  albumId: song.id,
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
                    'songImage': songDataModel.imageSource!,
                    'albumID': songDataModel.albumId!,
                    'pageName': "SearchPage",
                    'albumSongList': <MiniPlayerSongEntity>[],
                    'songDataModel': songDataModel,
                    'categoryID': 0,
                    'translation': songDataModel.translation ?? '',
                    'isMiniPlaying': false
                  },
                );
              },
            );
          },
        );
      } else if (state.searchStatus.isError) {
        return const _EmptyState(
            message: "Something went wrong", icon: Icons.error_outline_rounded);
      }

      return const _EmptyState(message: "Search for your favorite music");
    });
  }
}

class _SearchItemTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imageUrl;
  final VoidCallback onTap;

  const _SearchItemTile({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Material(
              color: Colors.transparent,
              child: ListTile(
                onTap: onTap,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: imageUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: imageUrl,
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => Container(
                            color: Colors.white10,
                            child: const Icon(Icons.music_note_rounded,
                                color: Colors.white24),
                          ),
                        )
                      : Container(
                          width: 50,
                          height: 50,
                          color: Colors.white10,
                          child: const Icon(Icons.music_note_rounded,
                              color: Colors.white24),
                        ),
                ),
                title: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5), fontSize: 13),
                ),
                trailing: const Icon(Icons.play_circle_fill_rounded,
                    color: Color(0xffb188ef), size: 32),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String message;
  final IconData icon;

  const _EmptyState({required this.message, this.icon = Icons.search_rounded});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.white24),
          const SizedBox(height: 16),
          Text(
            message,
            style: const TextStyle(color: Colors.white38, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
