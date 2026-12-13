import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:ritim/Features/Singer_Page/Data/models/album_model.dart';
import '../../../../../data/data_base/models/save_song_model.dart';
import '../container_all_songs_list.dart';
import '../download_button.dart';
import '../favorite.dart';
import '../loop_button.dart';
import '../next_button.dart';
import '../play_button.dart';
import '../play_list_button.dart';
import '../previous_button.dart';
import '../progressbar.dart';
import '../repeat_button.dart';
import '../title.dart';

class PortraitPlaySongPage extends StatefulWidget {
  const PortraitPlaySongPage(
      {super.key,
      required this.songName,
      required this.singerName,
      required this.songID,
      required this.controller,
      required this.songFilePath,
      required this.saveSongModel,
      required this.minute,
      required this.second,
      required this.songImagePath,
      required this.albumAllSongsList,
      required this.albumID,
      required this.categoryID,
      required this.translation,
      required this.pageName});

  final String songName;
  final String singerName;
  final String songFilePath;
  final String songImagePath;
  final String minute;
  final String second;
  final SaveSongModel saveSongModel;
  final int songID;
  final int albumID;
  final AnimationController controller;
  final int categoryID;
  final List<AlbumDataMusicModel> albumAllSongsList;
  final String translation;
  final String pageName;

  @override
  State<PortraitPlaySongPage> createState() => _PortraitPlaySongPageState();
}

class _PortraitPlaySongPageState extends State<PortraitPlaySongPage> {
  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
        child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomTitle(
                  title: "Now Playing",
                  heightSize: 50,
                ),
                SizedBox(
                  height: 50,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          widget.songName,
                          style: TextStyle(
                              fontSize: MediaQuery.of(context).size.height / 60,
                              color: Colors.white),
                        ),
                        Text(
                          widget.singerName,
                          style: TextStyle(
                              fontSize: MediaQuery.of(context).size.height / 70,
                              color: Colors.white60),
                        ),
                      ],
                    ),
                    Spacer(
                      flex: 10,
                    ),
                    FavoriteButton(
                      controller: widget.controller,
                      songID: widget.songID,
                    ),
                  ],
                ),
                SizedBox(
                  height: 500,
                  width: double.infinity,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 1,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            DownloadButton(
                                songFilePath: widget.songFilePath,
                                songName: widget.songName,
                                songModel: widget.saveSongModel),
                            RepeatButton()
                          ],
                        ),
                      ),
                      Expanded(
                        flex: 10,
                        child: Progressbar(
                          minute: widget.minute,
                          second: widget.second,
                          songImage: widget.songImagePath,
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            PreviousButton(
                                albumSongs: widget.albumAllSongsList,
                                songID: widget.songID,
                                singerName: widget.singerName),
                            PlayButton(),
                            NextButton(
                              albumSongs: widget.albumAllSongsList,
                              songID: widget.songID,
                              singerName: widget.singerName,
                            )
                          ],
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Padding(
                          padding: EdgeInsets.only(left: 15),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [PlayListButton(), LoopButton()],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                ContainerAllSongsList(
                  singerName: widget.singerName,
                  categoryAllSongs: widget.albumAllSongsList,
                  songName: widget.songName,
                  songID: widget.songID,
                  translation: widget.translation,
                  pageName: widget.pageName,
                )
              ],
            )));
  }
}
