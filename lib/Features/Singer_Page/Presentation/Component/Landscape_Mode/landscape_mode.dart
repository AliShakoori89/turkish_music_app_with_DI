import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../Play_Song_Page/Data/song_model.dart';
import '../../../../Play_Song_Page/Presentation/play_song_page.dart';
import '../../../Data/models/album_model.dart';
import '../../../Data/mappers/album_music_mapper.dart';
import '../../../Domain/entities/singer_entity.dart';
import '../../Bloc/album_bloc/bloc.dart';
import '../../Bloc/album_bloc/state.dart';
import '../singer_page_shimmer_container.dart';

class LandscapeMode extends StatelessWidget {
  const LandscapeMode(
      {super.key, required this.artistDetail, required this.singerAllAlbum});

  final SingerEntity artistDetail;
  final List<AlbumDataModel> singerAllAlbum;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AlbumBloc, AlbumState>(
      builder: (context, state) {
        var albums = state.singerAllAlbum;
        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              backgroundColor: const Color(0xff192028),
              flexibleSpace: FlexibleSpaceBar(
                title: Text(artistDetail.name ?? "Unknown"),
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    CachedNetworkImage(
                      imageUrl: artistDetail.imageSource ?? "",
                      fit: BoxFit.cover,
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            const Color(0xff0f0f0f).withValues(alpha: 0.8),
                            const Color(0xff0f0f0f),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 20,
                  crossAxisSpacing: 20,
                  childAspectRatio: 0.8,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final album = albums[index];
                    return _AlbumLandscapeItem(
                        album: album,
                        artistName: artistDetail.name ?? "Unknown");
                  },
                  childCount: albums.length,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AlbumLandscapeItem extends StatelessWidget {
  final AlbumDataModel album;
  final String artistName;

  const _AlbumLandscapeItem({required this.album, required this.artistName});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (album.musics != null && album.musics!.isNotEmpty) {
          SongDataModel songDataModel = SongDataModel(
            id: album.musics![0].id,
            name: album.musics![0].name,
            imageSource: album.musics![0].imageSource,
            fileSource: album.musics![0].fileSource!,
            minute: album.musics![0].minute,
            second: album.musics![0].second,
            singerName: artistName,
            albumId: album.id,
            translation: album.musics![0].translation,
          );

          context.push(
            '/${PlaySongPage.routeName}',
            extra: {
              'songName': songDataModel.name,
              'songFile': songDataModel.fileSource,
              'songID': songDataModel.id!,
              'singerName': artistName,
              'songImage': album.imageSource,
              'albumID': songDataModel.albumId!,
              'pageName': "SingerPage",
              'albumSongList': AlbumMusicMapper.toMiniPlayerSongs(album.musics!),
              'songDataModel': songDataModel,
              'categoryID': 0,
              'translation': songDataModel.translation ?? '',
              'isMiniPlaying': false,
            },
          );
        }
      },
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: CachedNetworkImage(
                imageUrl: album.imageSource!,
                fit: BoxFit.cover,
                placeholder: (context, url) => SingerPageShimmerContainer(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            album.name!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

