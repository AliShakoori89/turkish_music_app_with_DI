import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../Play_Song_Page/Data/song_model.dart';
import '../../../../Play_Song_Page/Presentation/play_song_page.dart';
import '../../../Data/models/album_model.dart';
import '../../../Data/mappers/album_music_mapper.dart';
import '../../../Domain/entities/singer_entity.dart';
import '../../Bloc/album_bloc/state.dart';
import '../singer_page_shimmer_container.dart';

class PortraitMode extends StatelessWidget {
  const PortraitMode({
    super.key,
    required this.artistDetail,
    required this.singerAllAlbum,
    required this.state,
    required this.orientation,
  });

  final SingerEntity artistDetail;
  final List<AlbumDataModel> singerAllAlbum;
  final AlbumState state;
  final Orientation orientation;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverAppBar(
          expandedHeight: 350,
          pinned: true,
          stretch: true,
          backgroundColor: const Color(0xff192028),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: Colors.white),
            onPressed: () => context.pop(),
          ),
          flexibleSpace: FlexibleSpaceBar(
            stretchModes: const [
              StretchMode.zoomBackground,
              StretchMode.blurBackground,
            ],
            title: Text(
              artistDetail.name ?? "Unknown",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 22,
                shadows: [Shadow(color: Colors.black, blurRadius: 15)],
              ),
            ),
            background: Stack(
              fit: StackFit.expand,
              children: [
                CachedNetworkImage(
                  imageUrl: artistDetail.imageSource ?? "",
                  fit: BoxFit.cover,
                ),
                // Modern Gradient Overlay
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        const Color(0xff0f0f0f).withValues(alpha: 0.5),
                        const Color(0xff0f0f0f).withValues(alpha: 0.9),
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                const Text(
                  "Albums",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  "${singerAllAlbum.length} Items",
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5), fontSize: 14),
                ),
              ],
            ),
          ),
        ),
        state.status.isLoading
            ? SliverFillRemaining(child: SingerPageShimmerContainer())
            : SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 20,
                    crossAxisSpacing: 15,
                    childAspectRatio: 0.75,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final album = singerAllAlbum[index];
                      return _AlbumCard(
                        album: album,
                        artistName: artistDetail.name ?? "Unknown",
                      );
                    },
                    childCount: singerAllAlbum.length,
                  ),
                ),
              ),
      ],
    );
  }
}

class _AlbumCard extends StatelessWidget {
  final AlbumDataModel album;
  final String artistName;

  const _AlbumCard({required this.album, required this.artistName});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (album.musics != null && album.musics!.isNotEmpty) {
          SongDataModel songDataModel = SongDataModel(
            id: album.musics![0].id,
            name: album.musics![0].name,
            imageSource: album.musics![0].imageSource,
            fileSource: album.musics![0].fileSource,
            minute: album.musics![0].minute,
            second: album.musics![0].second,
            singerName: artistName,
            album: null,
            albumId: album.id,
            categories: null,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xffb188ef).withValues(alpha: 0.1),
                    blurRadius: 10,
                    spreadRadius: 1,
                  )
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: CachedNetworkImage(
                  imageUrl: album.imageSource!,
                  fit: BoxFit.cover,
                  placeholder: (context, url) =>
                      Container(color: Colors.white10),
                  errorWidget: (context, url, error) => const Icon(Icons.error),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            album.name!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          Text(
            artistName,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

