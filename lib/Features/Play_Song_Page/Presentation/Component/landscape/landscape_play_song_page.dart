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

class LandscapePlaySongPage extends StatelessWidget {
  const LandscapePlaySongPage({
    super.key,
    required this.songName,
    required this.singerName,
    required this.songFilePath,
    required this.songImagePath,
    required this.minute,
    required this.second,
    required this.saveSongModel,
    required this.songID,
    required this.albumID,
    required this.controller,
    required this.categoryID,
    required this.albumAllSongsList,
    required this.orientation,
    required this.pageName,
    required this.translation,
  });

  final String songName;
  final String singerName;
  final String songFilePath;
  final String songImagePath;
  final String minute;
  final String second;
  final String pageName;
  final SaveSongModel saveSongModel;
  final int songID;
  final int albumID;
  final AnimationController controller;
  final int categoryID;
  final Orientation orientation;
  final List<AlbumDataMusicModel> albumAllSongsList;
  final String translation;

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          children: [
            // بخش سمت چپ: پلیر و تصویر چرخشی
            Expanded(
              flex: 5,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(30),
                  border:
                      Border.all(color: Colors.white.withValues(alpha: 0.1)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Progressbar(
                    minute: minute,
                    second: second,
                    songImage: songImagePath,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 20),
            // بخش سمت راست: اطلاعات آهنگ، کنترل‌ها و لیست
            Expanded(
              flex: 6,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // اطلاعات آهنگ و دکمه فیوریت
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              songName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              singerName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.white.withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                      FavoriteButton(
                        controller: controller,
                        songID: songID,
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  // کنترل‌های پخش
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.03),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        DownloadButton(
                          songFilePath: songFilePath,
                          songName: songName,
                          songModel: saveSongModel,
                        ),
                        RepeatButton(),
                        PreviousButton(
                          albumSongs: albumAllSongsList,
                          songID: songID,
                          singerName: singerName,
                        ),
                        PlayButton(),
                        NextButton(
                          albumSongs: albumAllSongsList,
                          songID: songID,
                          singerName: singerName,
                        ),
                        const PlayListButton(),
                        LoopButton(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 15),
                  // لیست آهنگ‌ها (بخش باقی‌مانده)
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: ContainerAllSongsList(
                            singerName: singerName,
                            categoryAllSongs: albumAllSongsList,
                            songName: songName,
                            songID: songID,
                            translation: translation,
                            pageName: pageName,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
