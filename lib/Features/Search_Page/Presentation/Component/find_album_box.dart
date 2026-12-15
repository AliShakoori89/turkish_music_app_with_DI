import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import '../../../Play_Song_Page/Data/song_model.dart';
import '../../../Play_Song_Page/Domain/entities/mini_player_entity.dart';
import '../../../Play_Song_Page/Presentation/play_song_page.dart';
import '../../../Singer_Page/Data/models/album_model.dart';
import '../../../Singer_Page/Presentation/Bloc/album_bloc/bloc.dart';
import '../../../Singer_Page/Presentation/Bloc/album_bloc/state.dart';

class FindAlbumBox extends StatelessWidget {
  const FindAlbumBox({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AlbumBloc, AlbumState>(builder: (context, state) {
      List<AlbumDataModel> allAlbum = state.allAlbum;

      if (state.searchStatus.isLoading) {
        return Center(
          child: LoadingAnimationWidget.staggeredDotsWave(
            color: const Color(0xffb188ef),
            size: 40,
          ),
        );
      } else if (state.searchStatus.isSuccess) {
        if (allAlbum.isEmpty) {
          return const _EmptyState(message: "No albums found");
        }
        return GridView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.8,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
          ),
          itemCount: allAlbum.length,
          itemBuilder: (context, index) {
            final album = allAlbum[index];
            return _AlbumGridItem(
              title: album.name ?? "Unknown Album",
              subtitle: album.singer?.name ?? "Unknown Artist",
              imageUrl: album.imageSource ?? "",
              onTap: () {
                if (album.musics != null && album.musics!.isNotEmpty) {
                  SongDataModel songDataModel = SongDataModel(
                    id: album.musics![0].id,
                    name: album.musics![0].name,
                    imageSource: album.imageSource,
                    fileSource: album.musics![0].fileSource,
                    minute: album.musics![0].minute,
                    second: album.musics![0].second,
                    singerName: album.singer!.name,
                    album: null,
                    albumId: album.id,
                    categories: <SongDataCategoriesModel>[],
                    translation: album.musics![0].translation,
                  );

                  context.push(
                    '/${PlaySongPage.routeName}',
                    extra: {
                      'songName': songDataModel.name,
                      'songFile': songDataModel.fileSource,
                      'songID': songDataModel.id!,
                      'singerName': songDataModel.singerName,
                      'songImage': album.imageSource,
                      'albumID': songDataModel.albumId!,
                      'pageName': "SearchPage",
                      'albumSongList': album.musics!
                          .map(
                            (music) => MiniPlayerSongEntity(
                          id: music.id,
                          name: music.name,
                          imageSource: music.imageSource,
                          fileSource: music.fileSource,
                          minute: music.minute,
                          second: music.second,
                          singerName: music.singerName,
                          categories: music.categories
                              ?.map(
                                (category) => MiniPlayerCategoryEntity(
                              id: category.id,
                              imageSource: category.imageSource,
                              title: category.title,
                              creationDate: category.creationDate,
                            ),
                          )
                              .toList(),
                          albumId: music.albumId,
                          album: music.album,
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
                }
              },
            );
          },
        );
      } else if (state.searchStatus.isError) {
        return const _EmptyState(
            message: "Something went wrong", icon: Icons.error_outline_rounded);
      }

      return const _EmptyState(message: "Search for your favorite albums");
    });
  }
}

class _AlbumGridItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imageUrl;
  final VoidCallback onTap;

  const _AlbumGridItem({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  imageUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (_, __) =>
                              Container(color: Colors.white24),
                          errorWidget: (_, __, ___) => Container(
                            color: Colors.white10,
                            child: const Icon(Icons.album_rounded,
                                color: Colors.white24, size: 40),
                          ),
                        )
                      : Container(
                          color: Colors.white10,
                          child: const Icon(Icons.album_rounded,
                              color: Colors.white24, size: 40),
                        ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.8)
                          ],
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
          ),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5), fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String message;
  final IconData icon;

  const _EmptyState({required this.message, this.icon = Icons.album_rounded});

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
