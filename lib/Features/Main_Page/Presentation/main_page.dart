import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../../Core/DI/injection.dart';
import '../../Home_Page/Presentation/home_page.dart';
import '../../Play_Song_Page/Presentation/Component/mini_palying_container.dart';
import '../../Play_Song_Page/Domain/repositories/mini_player_repository.dart';
import '../../Profile_Page/Presentation/profile_page.dart';
import '../../Recently_Played_List_Page/Presentation/Bloc/recently_play_song_bloc/bloc.dart';
import '../../Recently_Played_List_Page/Presentation/Bloc/recently_play_song_bloc/event.dart';
import '../../Search_Page/Presentation/search_page.dart';
import '../../Song_Page/Presentation/song_page.dart';
import 'Component/custom_vertical_nav_bar.dart';
import '../../../Core/Utils/widgets/dynamic_background.dart';

class MainPage extends StatefulWidget {
  static const routeName = "MainPage";

  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int currentRoute = 0;
  DateTime? lastPressedAt;
  final MiniPlayerRepository miniPlayerRepo =
  getIt<MiniPlayerRepository>();

  @override
  void initState() {
    super.initState();
    miniPlayerRepo.loadLastSong();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;

          final now = DateTime.now();
          if (lastPressedAt == null ||
              now.difference(lastPressedAt!) > const Duration(seconds: 2)) {
            lastPressedAt = now;
            Fluttertoast.showToast(
              msg: "Press back again to exit",
              backgroundColor: Colors.black87,
              textColor: Colors.white,
            );
          } else {
            SystemNavigator.pop();
          }
        },
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          body: DynamicBackground(
            child: Stack(
              children: [
                IndexedStack(
                  index: currentRoute,
                  children: [
                    const HomePage(key: PageStorageKey('HomePage')),
                    const ProfilePage(key: PageStorageKey('ProfilePage')),
                    SongPage(key: const PageStorageKey('SongPage')),
                    const SearchPage(key: PageStorageKey('SearchPage')),
                  ],
                ),
                // دکمه شناور ناوبری با مدیریت موقعیت
                StreamBuilder(
                  stream: miniPlayerRepo.getMiniPlayerStream(),
                  builder: (context, snapshot) {
                    // اگر آهنگ در حال پخش باشد، دکمه را بالاتر می‌بریم
                    bool hasSong = miniPlayerRepo.song != null;
                    return AnimatedPositioned(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutBack,
                      bottom: hasSong ? 110 : 30,
                      right: 20,
                      child: CustomVerticalNavBar(
                        currentRoute: currentRoute,
                        onItemSelected: (index) {
                          setState(() {
                            currentRoute = index;
                          });

                          if (index == 2) {
                            context
                                .read<RecentlyPlaySongBloc>()
                                .add(GetAllPlayedSongsEvent());
                          }
                        },
                      ),
                    );
                  },
                ),
                MiniPlayingContainer(),
              ],
            ),
          ),
        ));
  }
}
