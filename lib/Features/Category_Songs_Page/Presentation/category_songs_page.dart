import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ritim/Core/Utils/widgets/dynamic_background.dart';
import '../../../Core/Utils/widgets/custom_indicator.dart';
import '../../../Core/Utils/widgets/song_card.dart';
import '../../Play_Song_Page/Data/song_model.dart';
import '../../Play_Song_Page/Presentation/play_song_page.dart';
import '../../Play_Song_Page/Domain/entities/mini_player_entity.dart';
import 'package:ritim/Features/Category_Songs_Page/Data/category_model.dart';
import 'package:ritim/Features/Category_Songs_Page/Presentation/Bloc/category_item_bloc/bloc.dart';
import 'package:ritim/Features/Category_Songs_Page/Presentation/Bloc/category_item_bloc/event.dart';
import 'package:ritim/Features/Category_Songs_Page/Presentation/Bloc/category_item_bloc/state.dart';

class CategorySongPage extends StatefulWidget {
  static String routeName = "CategorySongPage";

  final String imageSource;
  final String categoryName;
  final int categoryID;

  const CategorySongPage({
    super.key,
    required this.imageSource,
    required this.categoryName,
    required this.categoryID,
  });

  @override
  State<CategorySongPage> createState() => _CategorySongPageState();
}

class _CategorySongPageState extends State<CategorySongPage> {
  @override
  void initState() {
    super.initState();
    BlocProvider.of<CategoryItemBloc>(context).add(ResetCategorySongsEvent());
    BlocProvider.of<CategoryItemBloc>(context)
        .add(GetCategorySongsByIDEvent(categoryID: widget.categoryID));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DynamicBackground(
        child: BlocBuilder<CategoryItemBloc, CategoryItemState>(
          builder: (context, state) {
            List<CategoryMusicsModel>? categoryAllSongs = state.category.musics;

            return CustomScrollView(
              slivers: [
                // Collapsing App Bar
                SliverAppBar(
                  expandedHeight: 300,
                  pinned: true,
                  stretch: true,
                  backgroundColor: const Color(0xff192028),
                  flexibleSpace: FlexibleSpaceBar(
                    title: Text(
                      widget.categoryName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        shadows: [Shadow(color: Colors.black, blurRadius: 10)],
                      ),
                    ),
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        CachedNetworkImage(
                          imageUrl: widget.imageSource,
                          fit: BoxFit.cover,
                        ),
                        // Overlay Gradient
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
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: Colors.white),
                    onPressed: () => context.pop(),
                  ),
                ),

                // Loading or Song List
                if (state.status.isLoading)
                  const SliverFillRemaining(
                    child: Center(child: CustomIndicator()),
                  )
                else if (state.status.isSuccess && categoryAllSongs != null)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 120),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final song = categoryAllSongs[index];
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
                                    'albumID': songDataModel.albumId ?? 0,
                                    'pageName': "CategorySongPage",
                                    'albumSongList': state.category.musics!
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
                                        album: music.album?.name,
                                        translation: music.translation,
                                      ),
                                    )
                                        .toList(),
                                    'songDataModel': songDataModel,
                                    'categoryID': widget.categoryID,
                                    'translation':
                                        songDataModel.translation ?? '',
                                    'isMiniPlaying': false
                                  },
                                );
                              },
                              child: Row(
                                children: [
                                  Text(
                                    (index + 1).toString().padLeft(2, '0'),
                                    style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.3),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(width: 15),
                                  Expanded(
                                    child: SongCard(
                                      songName: song.name!,
                                      imgPath: song.imageSource!,
                                      singerName: song.singerName ?? '',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                        childCount: categoryAllSongs.length,
                      ),
                    ),
                  )
                else
                  const SliverFillRemaining(
                    child: Center(
                      child: Text(
                        "No songs found in this category",
                        style: TextStyle(color: Colors.white54),
                      ),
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
