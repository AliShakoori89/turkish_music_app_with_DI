import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Core/Const/app_router.dart';
import 'Core/Servises/permission_service.dart';
import 'package:ritim/Core/Utils/helpers/audio_handler.dart';
import 'Core/Utils/widgets/error_internet_connection_page.dart';
import 'Features/Authentication_Page/Presentation/authenticate_page.dart';
import 'Features/Category_Songs_Page/Presentation/Bloc/category_bloc/bloc.dart';
import 'Features/Category_Songs_Page/Presentation/Bloc/category_item_bloc/bloc.dart';
import 'Features/Category_Songs_Page/Presentation/Bloc/category_songs_for_mini_player_bloc/bloc.dart';
import 'Features/Download_Page/Presentation/Bloc/download_bloc/bloc.dart';
import 'Features/Home_Page/Presentation/Bloc/New_Album_Bloc/bloc.dart';
import 'Features/Main_Page/Presentation/Bloc/internet_connection_bloc/bloc.dart';
import 'Features/Main_Page/Presentation/main_page.dart';
import 'Features/New_Song_Page/Presentation/Bloc/new_song_bloc/bloc.dart';
import 'Features/Play_Song_Page/Domain/repositories/mini_player_repository.dart';
import 'Features/Play_Song_Page/Presentation/Bloc/loop_button_state_bloc/bloc.dart';
import 'Features/Play_Song_Page/Presentation/Bloc/play_button_state_bloc/bloc.dart';
import 'Features/Play_Song_Page/Presentation/Bloc/song_control_bloc/audio_control_bloc.dart';
import 'Features/Playlist_Page/Presentation/Bloc/play_list_bloc/bloc.dart';
import 'Features/Privacy_Screen_Page/Presentation/privacy_screen.dart';
import 'Features/Profile_Page/Presentation/Bloc/user_bloc/fetch_user_bloc/bloc.dart';
import 'Features/Authentication_Page/Presentation/Bloc/login_user_bloc/bloc.dart';
import 'Features/Authentication_Page/Presentation/Bloc/login_user_exist_bloc/login_user_bloc.dart';
import 'Features/Authentication_Page/Presentation/Bloc/register_user_bloc/bloc.dart';
import 'Features/Authentication_Page/Presentation/Bloc/register_user_exist_bloc/reg_user_bloc.dart';
import 'Features/Recently_Played_List_Page/Presentation/Bloc/recently_play_song_bloc/bloc.dart';
import 'Features/Singer_Page/Presentation/Bloc/album_bloc/bloc.dart';
import 'Features/Singer_Page/Presentation/Bloc/singer_bloc/bloc.dart';
import 'Features/Song_Page/Presentation/Bloc/song_bloc/bloc.dart';
import 'Features/Privacy_Screen_Page/Domain/useCases/get_privacy_agreement.dart';
import 'Features/Privacy_Screen_Page/Domain/useCases/accept_privacy_policy.dart';
import 'Core/DI/injection.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

FutureOr<void> main() async {
  final MyAudioHandler audioHandler;

  WidgetsFlutterBinding.ensureInitialized();

  // Permissions
  await PermissionService.requestStorage();

  // Load env
  await dotenv.load(fileName: ".env");

  // Initialize dependency injection
  configureDependencies(
    notificationsPlugin: flutterLocalNotificationsPlugin,
  );

  // Init Audio Handler
  audioHandler = await AudioService.init(
    builder: () => MyAudioHandler(
      miniPlayerRepo: getIt<MiniPlayerRepository>(),
    ),
    config: AudioServiceConfig(
      androidNotificationChannelId: 'com.mycompany.myapp.channel.audio',
      androidNotificationChannelName: 'Music playback',
    ),
  );

  getIt.registerSingleton<MyAudioHandler>(audioHandler);

  final bool isAgreed = await getIt<GetPrivacyAgreement>()();

  final SharedPreferences prefs = await SharedPreferences.getInstance();
  bool isLoggedIn = (prefs.getString('accessToken') == null) ? false : true;

  // Define the callback for notification responses
  void onNotificationResponse(NotificationResponse response) {
    if (response.actionId == 'id_open') {
      // Add logic to open or play the file
    } else if (response.actionId == 'id_dismiss') {
      // Handle dismiss action if needed
    }
  }

  // Initialize notification settings
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
  );

  await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: onNotificationResponse,
  );

  runApp(
    // DevicePreview(
    //   enabled: !kReleaseMode,
    //   builder: (context) =>
    AppStartDecider(
        isLoggedIn: isLoggedIn, isAgreed: isAgreed, audioHandler: audioHandler),
    // )
  );
}

class AppStartDecider extends StatefulWidget {
  final bool isLoggedIn;
  final bool isAgreed;
  final MyAudioHandler audioHandler;

  const AppStartDecider({
    super.key,
    required this.isLoggedIn,
    required this.isAgreed,
    required this.audioHandler,
  });

  @override
  State<AppStartDecider> createState() => _AppStartDeciderState();
}

class _AppStartDeciderState extends State<AppStartDecider>
    with WidgetsBindingObserver {
  final Connectivity _connectivity = Connectivity();

  late StreamSubscription<ConnectivityResult> _connectivitySubscription;

  late bool isOffline = false;

  Widget? firstScreen;

  @override
  void initState() {
    _connectivitySubscription =
        _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
    checkInternetConnectionWithErrorHandling();

    requestNotificationPermission();
    WidgetsBinding.instance.addObserver(this);

    // === اینجاست که Delay اضافه می‌کنیم ===
    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        firstScreen = _decideFirstPage();
      });
    });

    super.initState();
  }

  @override
  void dispose() {
    _connectivitySubscription.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _updateConnectionStatus(ConnectivityResult result) async {
    setState(() {});
  }

  /// تعیین صفحه شروع
  Widget _decideFirstPage() {
    return widget.isAgreed
        ? isOffline
            ? widget.isLoggedIn
                ? MainPage()
                : AuthenticatePage()
            : const ErrorInternetConnectionPage()
        : TermsAndConditionsPage(
            acceptPrivacyPolicy: getIt<AcceptPrivacyPolicy>(),
          );
  }

  Future<void> checkInternetConnectionWithErrorHandling() async {
    ConnectivityResult result;
    try {
      result = await Connectivity().checkConnectivity();
    } on PlatformException {
      return;
    }

    isOffline = (result == ConnectivityResult.mobile ||
        result == ConnectivityResult.wifi ||
        result == ConnectivityResult.vpn);
  }

  void requestNotificationPermission() async {
    final plugin =
        flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (plugin != null) {
      await plugin.requestNotificationsPermission();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => getIt<RegisterUserBloc>()),
          BlocProvider(create: (_) => getIt<LoginUserBloc>()),
          BlocProvider(create: (_) => getIt<RegUserExistBloc>()),
          BlocProvider(create: (_) => getIt<LoginUserExistBloc>()),
          BlocProvider(create: (_) => getIt<FetchUserBloc>()),
          BlocProvider(
            create: (_) => getIt<SongBloc>(),
          ),
          BlocProvider(
            create: (_) => getIt<NewSongBloc>(),
          ),
          BlocProvider(
            create: (_) => getIt<NewAlbumBloc>(),
          ),
          BlocProvider(
            create: (_) => getIt<AlbumBloc>(),
          ),
          BlocProvider(
            create: (_) => getIt<SingerBloc>(),
          ),
          BlocProvider(
            create: (_) => getIt<InternetConnectionBloc>(),
          ),
          BlocProvider(
            create: (_) => getIt<AudioControlBloc>(),
          ),
          BlocProvider(
            create: (_) => getIt<CategoryBloc>(),
          ),
          BlocProvider(
            create: (_) => getIt<CategoryItemBloc>(),
          ),
          BlocProvider(
            create: (_) => getIt<CategorySongForMiniPlayerBloc>(),
          ),
          BlocProvider(create: (_) => getIt<PlaylistBloc>()),
          BlocProvider(
            create: (_) => getIt<DownloadBloc>(),
          ),
          BlocProvider(
            create: (_) => getIt<RecentlyPlaySongBloc>(),
          ),
          BlocProvider(
            create: (_) => getIt<PlayButtonStateBloc>(),
          ),
          BlocProvider(
            create: (_) => getIt<LoopButtonStateBloc>(),
          ),
        ],
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(brightness: Brightness.dark),
          themeMode: ThemeMode.dark,
          routerConfig: AppRouter(firstScreen).router,
        ));
  }
}
