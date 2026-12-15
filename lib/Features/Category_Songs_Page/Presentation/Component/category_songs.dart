import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../Core/Utils/widgets/song_card.dart';
import '../../../Play_Song_Page/Data/song_model.dart';
import '../../../Play_Song_Page/Presentation/play_song_page.dart';
import '../../../Play_Song_Page/Domain/entities/mini_player_entity.dart';
import '../../Data/category_model.dart';
import '../Bloc/category_item_bloc/state.dart';

class CategorySongs extends StatefulWidget {
  const CategorySongs(
      {super.key,
      required this.categoryAllSongs,
      required this.state,
      required this.categoryID});

  final List<CategoryMusicsModel> categoryAllSongs;
  final CategoryItemState state;
  final int categoryID;

  @override
  State<CategorySongs> createState() => _CategorySongsState();
}

class _CategorySongsState extends State<CategorySongs> {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
        shrinkWrap: true,
        physics: const ClampingScrollPhysics(),
        itemCount: widget.categoryAllSongs.length,
        itemBuilder: (context, index) {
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
                  translation: widget.categoryAllSongs[index].translation);

              context.push(
                '/${PlaySongPage.routeName}',
                extra: {
                  'songName': songDataModel.name,
                  'songFile': songDataModel.fileSource,
                  'songID': songDataModel.id!,
                  'singerName': songDataModel.singerName,
                  'songImage': songDataModel.imageSource,
                  'albumID': songDataModel.albumId!,
                  'pageName': "CategorySongPage",
                  'albumSongList': widget.state.category.musics!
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
                  'translation': songDataModel.translation ?? '',
                  'isMiniPlaying': false
                },
              );
            },
            child: Padding(
              padding: EdgeInsets.only(bottom: 15),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                      padding: EdgeInsets.only(top: 10),
                      child: SizedBox(
                          width: 15, child: Text((index + 1).toString()))),
                  SizedBox(
                    width: 10,
                  ),
                  Expanded(
                    child: SongCard(
                      songName: widget.categoryAllSongs[index].name!,
                      imgPath: widget.categoryAllSongs[index].imageSource!,
                      singerName: widget.categoryAllSongs[index].singerName!,
                    ),
                  )
                ],
              ),
            ),
          );
        });
  }
}
