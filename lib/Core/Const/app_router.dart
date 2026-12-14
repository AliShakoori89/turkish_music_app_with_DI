import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../Features/Main_Page/Presentation/main_page.dart';
import '../../Features/Home_Page/Presentation/home_page.dart';
import '../../Features/Authentication_Page/Presentation/authenticate_page.dart';
import '../../Features/Search_Page/Presentation/search_page.dart';
import '../../Features/All_Singer_Page/Presentation/all_singer_page.dart';
import '../../Features/New_Song_Page/Presentation/all_new_song_page.dart';
import '../../Features/Download_Page/Presentation/download_page.dart';
import '../../Features/Playlist_Page/Presentation/playlist_page.dart';
import '../../Features/Singer_Page/Presentation/singer_page.dart';
import '../../Features/Singer_Page/Domain/entities/singer_entity.dart';
import '../../Features/Category_Songs_Page/Presentation/category_songs_page.dart';
import '../../Features/Play_Song_Page/Presentation/play_song_page.dart';
import '../Utils/widgets/custom_indicator.dart';

class AppRouter {
  final Widget? firstScreen;

  AppRouter(this.firstScreen);

  late final GoRouter router = GoRouter(routes: [
    GoRoute(
        path: "/",
        builder: (context, state) {
          // Ø§Ú¯Ø± Ù‡Ù†ÙˆØ² delay ØªÙ…Ø§Ù… Ù†Ø´Ø¯Ù‡ â†’ Ù„ÙˆØ¯Ø± Ù†Ø´Ø§Ù† Ø¨Ø¯Ù‡
          if (firstScreen == null) {
            return const Scaffold(
              body: Center(
                child: CustomIndicator(),
              ),
            );
          }

          return firstScreen!;
        },
        routes: [
          GoRoute(
            path: MainPage.routeName,
            builder: (context, state) {
              return MainPage();
            },
          ),
          GoRoute(
            path: AuthenticatePage.routeName,
            builder: (context, state) {
              return AuthenticatePage();
            },
          ),
          GoRoute(
            path: HomePage.routeName,
            builder: (context, state) {
              return HomePage();
            },
          ),
          GoRoute(
            path: SingerPage.routeName,
            builder: (context, state) {
              final singer = state.extra as SingerEntity;
              return SingerPage(artistDetail: singer);
            },
          ),
          GoRoute(
            path: SearchPage.routeName,
            builder: (context, state) {
              return SearchPage();
            },
          ),
          GoRoute(
              path: AllSingerPage.routeName,
              builder: (context, state) {
                return AllSingerPage();
              }),
          GoRoute(
              path: AllNewSongsPage.routeName,
              builder: (context, state) {
                return AllNewSongsPage();
              }),
          GoRoute(
              path: DownloadPage.routeName,
              builder: (context, state) {
                return DownloadPage();
              }),
          GoRoute(
              path: PlaylistPage.routeName,
              builder: (context, state) {
                return PlaylistPage();
              }),
          GoRoute(
            path: 'CategorySongPage',
            name: CategorySongPage.routeName,
            builder: (context, state) {
              final extra = state.extra;
              if (extra is! Map ||
                  !extra.containsKey('imageSource') ||
                  !extra.containsKey('categoryName') ||
                  !extra.containsKey('categoryID')) {
                throw Exception(
                    "Invalid or missing `extra` data for CategorySongPage.");
              }

              return CategorySongPage(
                imageSource: extra['imageSource'] as String,
                categoryName: extra['categoryName'] as String,
                categoryID: extra['categoryID'] as int,
              );
            },
          ),
          GoRoute(
            path: 'PlaySongPage',
            name: PlaySongPage.routeName,
            pageBuilder: (context, state) {
              return CustomTransitionPage(
                transitionDuration: Duration(seconds: 1),
                child: PlaySongPage(isMiniPlaying: false),
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                  const begin = Offset(0.0, 1.0); // Bottom to top transition
                  const end = Offset.zero;
                  const curve = Curves.easeOut;

                  var tween = Tween(begin: begin, end: end)
                      .chain(CurveTween(curve: curve));
                  return SlideTransition(
                    position: animation.drive(tween),
                    child: child,
                  );
                },
              );
            },
          ),
        ]),
  ]);
}

