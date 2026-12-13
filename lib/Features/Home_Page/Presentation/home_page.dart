import 'package:flutter/material.dart';
import '../../../Core/Utils/widgets/header.dart';
import 'Component/New_Song_Container/new_song_container.dart';
import 'Component/Singer_Container/singer_container.dart';
import 'Component/categories/category_item.dart';
import 'Component/New_Album_Container/new_album_contaner.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static String routeName = "HomePage";

  @override
  Widget build(BuildContext context) {
    Orientation orientation = MediaQuery.of(context).orientation;

    return SafeArea(
      child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Container(
            width: double.infinity,
            height: double.infinity,
            margin: EdgeInsets.only(
              top: 10,
              right: 10,
              left: 10,
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppHeader(),
                  NewMusicContainer(),
                  SingerContainer(),
                  NewAlbumContainer(),
                  CategoryItemContainer(),
                  SizedBox(
                    height: orientation == Orientation.portrait
                        ? MediaQuery.of(context).size.height * 0.08
                        : MediaQuery.of(context).size.height * 0.1,
                  )
                ],
              ),
            ),
          )),
    );
  }
}
