import 'package:flutter/material.dart';
import '../../../../Core/Utils/widgets/custom_divider.dart';
import '../../../../Core/Utils/widgets/singer_name_track_name_image.dart';
import '../../../../Core/Utils/widgets/song_detail_list.dart';

class BottomDialog {
  final String songImage;
  final String songName;
  final String singerName;
  final Orientation orientation;

  BottomDialog(
      {required this.songImage,
      required this.songName,
      required this.singerName,
      required this.orientation});

  void showBottomDialog(BuildContext context) {
    showGeneralDialog(
      barrierLabel: "showGeneralDialog",
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      transitionDuration: const Duration(milliseconds: 400),
      context: context,
      pageBuilder: (context, _, __) {
        return Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.maxFinite,
              height: MediaQuery.of(context).size.height * 0.35,
              clipBehavior: Clip.antiAlias,
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SingerNameTrackNameImage(
                      songName: songName,
                      singerName: singerName,
                      imagePath: songImage,
                      align: MainAxisAlignment.center,
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    const SongDetailList(
                      customIcon: Icon(Icons.playlist_add),
                      title: "Add to playlist",
                    ),
                    const CustomDivider(
                      dividerColor: Colors.grey,
                    ),
                    const SongDetailList(
                      customIcon: Icon(Icons.share),
                      title: "Share",
                    ),
                    const CustomDivider(
                      dividerColor: Colors.grey,
                    ),
                    const SongDetailList(
                      customIcon: Icon(Icons.mic),
                      title: "Go to Artist",
                    ),
                    const CustomDivider(
                      dividerColor: Colors.grey,
                    ),
                    const SongDetailList(
                      customIcon: Icon(Icons.download),
                      title: "Download",
                    ),
                  ],
                ),
              ),
            ));
      },
      transitionBuilder: (_, animation1, __, child) {
        return SlideTransition(
          position: Tween(
            begin: const Offset(0, 1),
            end: const Offset(0, 0),
          ).animate(animation1),
          child: child,
        );
      },
    );
  }
}
