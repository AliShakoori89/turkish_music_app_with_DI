
import 'package:dio/dio.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get_it/get_it.dart';

import 'package:ritim/Core/Utils/helpers/audio_handler.dart';

import '../Network/api_client.dart';

// Authentication - Data
import '../../Features/Authentication_Page/Data/dataSources/user_remote_data_source.dart';
import '../../Features/Authentication_Page/Data/repositories/user_repository_impl.dart';

// Authentication - Domain
import '../../Features/Authentication_Page/Domain/repositories/user_repository.dart';
import '../../Features/Authentication_Page/Domain/useCases/check_user_exist.dart';
import '../../Features/Authentication_Page/Domain/useCases/first_step_login.dart';
import '../../Features/Authentication_Page/Domain/useCases/get_current_user.dart';
import '../../Features/Authentication_Page/Domain/useCases/logout_user.dart';
import '../../Features/Authentication_Page/Domain/useCases/request_public.dart';
import '../../Features/Authentication_Page/Domain/useCases/second_step_login.dart';

// Authentication - Presentation
import '../../Features/Authentication_Page/Presentation/Bloc/login_user_bloc/bloc.dart';
import '../../Features/Authentication_Page/Presentation/Bloc/login_user_exist_bloc/login_user_bloc.dart';
import '../../Features/Authentication_Page/Presentation/Bloc/register_user_bloc/bloc.dart';
import '../../Features/Authentication_Page/Presentation/Bloc/register_user_exist_bloc/reg_user_bloc.dart';
import '../../Features/Profile_Page/Presentation/Bloc/user_bloc/fetch_user_bloc/bloc.dart';

// Category Songs
import '../../Features/Category_Songs_Page/Data/dataSources/category_remote_data_source.dart';
import '../../Features/Category_Songs_Page/Data/repositories/category_item_repository_impl.dart';
import '../../Features/Category_Songs_Page/Data/repositories/category_repository_impl.dart';
import '../../Features/Category_Songs_Page/Domain/repositories/category_item_repository.dart';
import '../../Features/Category_Songs_Page/Domain/repositories/category_repository.dart';
import '../../Features/Category_Songs_Page/Domain/useCases/get_all_categories.dart';
import '../../Features/Category_Songs_Page/Domain/useCases/get_category_songs.dart';
import '../../Features/Category_Songs_Page/Presentation/Bloc/category_bloc/bloc.dart';
import '../../Features/Category_Songs_Page/Presentation/Bloc/category_item_bloc/bloc.dart';
import '../../Features/Category_Songs_Page/Presentation/Bloc/category_songs_for_mini_player_bloc/bloc.dart';

// Download
import '../../Features/Download_Page/Data/dataSources/download_data_source.dart';
import '../../Features/Download_Page/Data/dataSources/download_notification_service.dart';
import '../../Features/Download_Page/Data/dataSources/download_notification_service_impl.dart';
import '../../Features/Download_Page/Data/repositories/download_repository_impl.dart';
import '../../Features/Download_Page/Domain/repositories/download_repository.dart';
import '../../Features/Download_Page/Domain/useCases/download_file.dart';
import '../../Features/Download_Page/Presentation/Bloc/download_bloc/bloc.dart';

// Home
import '../../Features/Home_Page/Data/dataSources/new_album_remote_data_source.dart';
import '../../Features/Home_Page/Data/repositories/new_album_repository_impl.dart';
import '../../Features/Home_Page/Domain/repositories/new_album_repository.dart';
import '../../Features/Home_Page/Domain/useCases/get_new_album.dart';
import '../../Features/Home_Page/Presentation/Bloc/New_Album_Bloc/bloc.dart';

// Main
import '../../Features/Main_Page/Data/dataSources/internet_connection_data_source.dart';
import '../../Features/Main_Page/Data/repositories/internet_connection_repository_impl.dart';
import '../../Features/Main_Page/Domain/repositories/internet_connection_repository.dart';
import '../../Features/Main_Page/Domain/useCases/check_internet_connection.dart';
import '../../Features/Main_Page/Presentation/Bloc/internet_connection_bloc/bloc.dart';

// New Songs
import '../../Features/New_Song_Page/Data/dataSources/new_song_remote_data_source.dart';
import '../../Features/New_Song_Page/Data/repositories/new_song_repository_impl.dart';
import '../../Features/New_Song_Page/Domain/repositories/new_song_repository.dart';
import '../../Features/New_Song_Page/Domain/useCases/get_all_new_songs.dart';
import '../../Features/New_Song_Page/Presentation/Bloc/new_song_bloc/bloc.dart';

// Play Song
import '../../Features/Play_Song_Page/Data/dataSources/button_state_local_data_source.dart';
import '../../Features/Play_Song_Page/Data/dataSources/current_song_local_data_source.dart';
import '../../Features/Play_Song_Page/Data/repositories/current_song_repository_impl.dart';
import '../../Features/Play_Song_Page/Data/repositories/loop_button_state_repository_impl.dart';
import '../../Features/Play_Song_Page/Data/repositories/play_button_state_repository_impl.dart';
import '../../Features/Play_Song_Page/Domain/repositories/current_song_repository.dart';
import '../../Features/Play_Song_Page/Domain/repositories/loop_button_state_repository.dart';
import '../../Features/Play_Song_Page/Domain/repositories/play_button_state_repository.dart';
import '../../Features/Play_Song_Page/Domain/useCases/get_loop_button_state.dart';
import '../../Features/Play_Song_Page/Domain/useCases/get_play_button_state.dart';
import '../../Features/Play_Song_Page/Domain/useCases/save_current_song.dart';
import '../../Features/Play_Song_Page/Domain/useCases/set_loop_button_state.dart';
import '../../Features/Play_Song_Page/Domain/useCases/set_play_button_state.dart';
import '../../Features/Play_Song_Page/Presentation/Bloc/loop_button_state_bloc/bloc.dart';
import '../../Features/Play_Song_Page/Presentation/Bloc/play_button_state_bloc/bloc.dart';
import '../../Features/Play_Song_Page/Presentation/Bloc/song_control_bloc/audio_control_bloc.dart';
import '../../Features/Play_Song_Page/Data/dataSources/mini_player_local_data_source.dart';
import '../../Features/Play_Song_Page/Data/repositories/mini_player_repository_impl.dart';
import '../../Features/Play_Song_Page/Domain/repositories/mini_player_repository.dart';
import '../../Features/Play_Song_Page/Domain/useCases/save_mini_player.dart';

// Playlist
import '../../Features/Playlist_Page/Data/dataSources/playlist_remote_data_source.dart';
import '../../Features/Playlist_Page/Data/repositories/play_list_repository_impl.dart';
import '../../Features/Playlist_Page/Domain/repositories/play_list_repository.dart';
import '../../Features/Playlist_Page/Domain/useCases/add_music_id_to_list.dart';
import '../../Features/Playlist_Page/Domain/useCases/add_to_play_list.dart';
import '../../Features/Playlist_Page/Domain/useCases/get_music_from_play_list.dart';
import '../../Features/Playlist_Page/Domain/useCases/is_music_in_playlist.dart';
import '../../Features/Playlist_Page/Domain/useCases/remove_from_play_list.dart';
import '../../Features/Playlist_Page/Domain/useCases/remove_music_id_from_list.dart';
import '../../Features/Playlist_Page/Presentation/Bloc/play_list_bloc/bloc.dart';

// Privacy
import '../../Features/Privacy_Screen_Page/Data/dataSources/privacy_local_data_source.dart';
import '../../Features/Privacy_Screen_Page/Data/repositories/privacy_repository_impl.dart';
import '../../Features/Privacy_Screen_Page/Domain/repositories/privacy_repository.dart';
import '../../Features/Privacy_Screen_Page/Domain/useCases/accept_privacy_policy.dart';
import '../../Features/Privacy_Screen_Page/Domain/useCases/get_privacy_agreement.dart';

// Recently Played
import '../../Features/Recently_Played_List_Page/Data/dataSources/recently_played_local_data_source.dart';
import '../../Features/Recently_Played_List_Page/Data/dataSources/recently_played_local_data_source_impl.dart';
import '../../Features/Recently_Played_List_Page/Data/repositories/recently_play_song_repository_impl.dart';
import '../../Features/Recently_Played_List_Page/Domain/repositories/recently_play_song_repository.dart';
import '../../Features/Recently_Played_List_Page/Domain/useCases/get_recently_played_songs.dart';
import '../../Features/Recently_Played_List_Page/Domain/useCases/save_recently_played_song.dart';
import '../../Features/Recently_Played_List_Page/Presentation/Bloc/recently_play_song_bloc/bloc.dart';

// Search
import '../../Features/Search_Page/Data/dataSources/search_remote_data_source.dart';
import '../../Features/Search_Page/Domain/Repositories/search_repository.dart';
import '../../Features/Search_Page/Presentation/Bloc/search_bloc/bloc.dart';

// Singer and Album
import '../../Features/Singer_Page/Data/dataSources/album_remote_data_source.dart';
import '../../Features/Singer_Page/Data/dataSources/singer_remote_data_source.dart';
import '../../Features/Singer_Page/Data/repositories/album_repository_impl.dart';
import '../../Features/Singer_Page/Data/repositories/singer_repository_impl.dart';
import '../../Features/Singer_Page/Domain/repositories/album_repository.dart';
import '../../Features/Singer_Page/Domain/repositories/singer_repository.dart';
import '../../Features/Singer_Page/Domain/useCases/get_album_all_songs.dart';
import '../../Features/Singer_Page/Domain/useCases/get_all_albums.dart';
import '../../Features/Singer_Page/Domain/useCases/get_all_singer_names.dart';
import '../../Features/Singer_Page/Domain/useCases/get_all_singers.dart';
import '../../Features/Singer_Page/Domain/useCases/get_famous_singers.dart';
import '../../Features/Singer_Page/Domain/useCases/get_singer_all_albums.dart';
import '../../Features/Singer_Page/Presentation/Bloc/album_bloc/bloc.dart';
import '../../Features/Singer_Page/Presentation/Bloc/singer_bloc/bloc.dart';

// Song
import '../../Features/Song_Page/Data/dataSources/song_remote_data_source.dart';
import '../../Features/Song_Page/Data/repositories/song_repository_impl.dart';
import '../../Features/Song_Page/Domain/repositories/song_repository.dart';
import '../../Features/Song_Page/Presentation/Bloc/song_bloc/bloc.dart';

final GetIt getIt = GetIt.instance;

void configureDependencies({
  FlutterLocalNotificationsPlugin? notificationsPlugin,
}) {
  // ============================================================
  // CORE
  // ============================================================

  getIt.registerLazySingleton<Dio>(
    ApiClient.createDio,
  );

  // ============================================================
  // DATA SOURCES
  // ============================================================

  // Authentication
  getIt.registerLazySingleton<UserRemoteDataSource>(
        () => UserRemoteDataSource(
      dio: getIt<Dio>(),
    ),
  );

  // Category Songs
  getIt.registerLazySingleton<CategoryRemoteDataSource>(
        () => CategoryRemoteDataSource(
      dio: getIt<Dio>(),
    ),
  );

  // Download
  getIt.registerLazySingleton<DownloadDataSource>(
        () => DownloadDataSource(
      dio: getIt<Dio>(),
    ),
  );

  getIt.registerLazySingleton<DownloadNotificationService>(
        () => DownloadNotificationServiceImpl(
      notificationsPlugin ?? FlutterLocalNotificationsPlugin(),
    ),
  );

  // Home
  getIt.registerLazySingleton<NewAlbumRemoteDataSource>(
        () => NewAlbumRemoteDataSourceImpl(
      dio: getIt<Dio>(),
    ),
  );

  // Main
  getIt.registerLazySingleton<InternetConnectionDataSource>(
        () => InternetConnectionDataSource(),
  );

  // New Songs
  getIt.registerLazySingleton<NewSongRemoteDataSource>(
        () => NewSongRemoteDataSourceImpl(
      dio: getIt<Dio>(),
    ),
  );

  // Play Song
  getIt.registerLazySingleton<ButtonStateLocalDataSource>(
        () => ButtonStateLocalDataSource(),
  );

  getIt.registerLazySingleton<MiniPlayerLocalDataSource>(
        () => MiniPlayerLocalDataSource(),
  );

  getIt.registerLazySingleton<CurrentSongLocalDataSource>(
        () => CurrentSongLocalDataSource(),
  );

  // Playlist
  getIt.registerLazySingleton<PlaylistRemoteDataSource>(
        () => PlaylistRemoteDataSource(
      dio: getIt<Dio>(),
    ),
  );

  // Recently Played
  getIt.registerLazySingleton<RecentlyPlayedLocalDataSource>(
        () => RecentlyPlayedLocalDataSourceImpl(),
  );

  getIt.registerFactory<RecentlyPlaySongBloc>(
        () => RecentlyPlaySongBloc(
      recentlyPlaySongRepository: getIt<RecentlyPlaySongRepository>(),
      getRecentlyPlayedSongs: getIt<GetRecentlyPlayedSongs>(),
      saveRecentlyPlayedSong: getIt<SaveRecentlyPlayedSong>(),
    ),
  );

  // Search
  getIt.registerLazySingleton<SearchRemoteDataSource>(
        () => SearchRemoteDataSourceImpl(
      dio: getIt<Dio>(),
    ),
  );

  // Singer and Album
  getIt.registerLazySingleton<AlbumRemoteDataSource>(
        () => AlbumRemoteDataSourceImpl(
      dio: getIt<Dio>(),
    ),
  );

  getIt.registerLazySingleton<SingerRemoteDataSource>(
        () => SingerRemoteDataSourceImpl(
      dio: getIt<Dio>(),
    ),
  );

  // Song
  getIt.registerLazySingleton<SongRemoteDataSource>(
        () => SongRemoteDataSourceImpl(
      dio: getIt<Dio>(),
    ),
  );

  // Privacy
  getIt.registerLazySingleton<PrivacyLocalDataSource>(
        () => PrivacyLocalDataSource(),
  );

  // ============================================================
  // REPOSITORIES
  // ============================================================

  // Authentication
  getIt.registerLazySingleton<UserRepository>(
        () => UserRepositoryImpl(
      remoteDataSource: getIt<UserRemoteDataSource>(),
    ),
  );

  // Category Songs
  getIt.registerLazySingleton<CategoryRepository>(
        () => CategoryRepositoryImpl(
      remoteDataSource: getIt<CategoryRemoteDataSource>(),
    ),
  );

  getIt.registerLazySingleton<CategoryItemRepository>(
        () => CategoryItemRepositoryImpl(
      remoteDataSource: getIt<CategoryRemoteDataSource>(),
    ),
  );

  // Download
  getIt.registerLazySingleton<DownloadRepository>(
        () => DownloadRepositoryImpl(
      dataSource: getIt<DownloadDataSource>(),
      notificationService: getIt<DownloadNotificationService>(),
    ),
  );

  // Home
  getIt.registerLazySingleton<NewAlbumRepository>(
        () => NewAlbumRepositoryImpl(
      remoteDataSource: getIt<NewAlbumRemoteDataSource>(),
    ),
  );

  // Main
  getIt.registerLazySingleton<InternetConnectionRepository>(
        () => InternetConnectionRepositoryImpl(
      dataSource: getIt<InternetConnectionDataSource>(),
    ),
  );

  // New Songs
  getIt.registerLazySingleton<NewSongRepository>(
        () => NewSongRepositoryImpl(
      getIt<NewSongRemoteDataSource>(),
    ),
  );

  // Play Song
  getIt.registerLazySingleton<LoopButtonStateRepository>(
        () => LoopButtonStateRepositoryImpl(
      localDataSource: getIt<ButtonStateLocalDataSource>(),
    ),
  );

  getIt.registerLazySingleton<PlayButtonStateRepository>(
        () => PlayButtonStateRepositoryImpl(
      localDataSource: getIt<ButtonStateLocalDataSource>(),
    ),
  );

  getIt.registerLazySingleton<CurrentSongRepository>(
        () => CurrentSongRepositoryImpl(
      getIt<CurrentSongLocalDataSource>(),
    ),
  );

  getIt.registerLazySingleton<MiniPlayerRepository>(
        () => MiniPlayerRepositoryImpl(
      getIt<MiniPlayerLocalDataSource>(),
    ),
  );

  getIt.registerLazySingleton<SaveMiniPlayer>(
        () => SaveMiniPlayer(getIt<MiniPlayerRepository>()),
  );

  // Playlist
  getIt.registerLazySingleton<PlayListRepository>(
        () => PlayListRepositoryImpl(
      dataSource: getIt<PlaylistRemoteDataSource>(),
    ),
  );

  // Recently Played
  getIt.registerLazySingleton<RecentlyPlaySongRepository>(
        () => RecentlyPlaySongRepositoryImpl(
      dataSource: getIt<RecentlyPlayedLocalDataSource>(),
    ),
  );

  // Search
  getIt.registerLazySingleton<SearchRepository>(
        () => SearchRepository(
      remoteDataSource: getIt<SearchRemoteDataSource>(),
    ),
  );

  // Singer and Album
  getIt.registerLazySingleton<AlbumRepository>(
        () => AlbumRepositoryImpl(
      remoteDataSource: getIt<AlbumRemoteDataSource>(),
    ),
  );

  getIt.registerLazySingleton<SingerRepository>(
        () => SingerRepositoryImpl(
      remoteDataSource: getIt<SingerRemoteDataSource>(),
    ),
  );

  // Song
  getIt.registerLazySingleton<SongRepository>(
        () => SongRepositoryImpl(
      remoteDataSource: getIt<SongRemoteDataSource>(),
    ),
  );

  // Privacy
  getIt.registerLazySingleton<PrivacyRepository>(
        () => PrivacyRepositoryImpl(
      localDataSource: getIt<PrivacyLocalDataSource>(),
    ),
  );

  // ============================================================
  // USE CASES
  // ============================================================

  // Authentication
  getIt.registerFactory<GetCurrentUser>(
        () => GetCurrentUser(getIt<UserRepository>()),
  );

  getIt.registerFactory<FirstStepLogin>(
        () => FirstStepLogin(getIt<UserRepository>()),
  );

  getIt.registerFactory<SecondStepLogin>(
        () => SecondStepLogin(getIt<UserRepository>()),
  );

  getIt.registerFactory<LogoutUser>(
        () => LogoutUser(getIt<UserRepository>()),
  );

  getIt.registerFactory<CheckUserExist>(
        () => CheckUserExist(getIt<UserRepository>()),
  );

  getIt.registerFactory<RequestPublic>(
        () => RequestPublic(getIt<UserRepository>()),
  );

  // Category Songs
  getIt.registerLazySingleton<GetAllCategories>(
        () => GetAllCategories(
      getIt<CategoryRepository>(),
    ),
  );

  getIt.registerLazySingleton<GetCategorySongs>(
        () => GetCategorySongs(
      getIt<CategoryItemRepository>(),
    ),
  );

  // Download
  getIt.registerLazySingleton<DownloadFile>(
        () => DownloadFile(getIt<DownloadRepository>()),
  );

  // Home
  getIt.registerLazySingleton<GetNewAlbum>(
        () => GetNewAlbum(getIt<NewAlbumRepository>()),
  );

  // Main
  getIt.registerLazySingleton<CheckInternetConnection>(
        () => CheckInternetConnection(
      getIt<InternetConnectionRepository>(),
    ),
  );

  // New Songs
  getIt.registerFactory<GetAllNewSongs>(
        () => GetAllNewSongs(getIt<NewSongRepository>()),
  );

  // Play Song
  getIt.registerLazySingleton<GetLoopButtonState>(
        () => GetLoopButtonState(getIt<LoopButtonStateRepository>()),
  );

  getIt.registerLazySingleton<SetLoopButtonState>(
        () => SetLoopButtonState(getIt<LoopButtonStateRepository>()),
  );

  getIt.registerLazySingleton<GetPlayButtonState>(
        () => GetPlayButtonState(getIt<PlayButtonStateRepository>()),
  );

  getIt.registerLazySingleton<SetPlayButtonState>(
        () => SetPlayButtonState(getIt<PlayButtonStateRepository>()),
  );

  getIt.registerFactory<SaveCurrentSong>(
        () => SaveCurrentSong(
      getIt<CurrentSongRepository>(),
    ),
  );

  // Playlist
  getIt.registerFactory<AddToPlayList>(
        () => AddToPlayList(getIt<PlayListRepository>()),
  );

  getIt.registerFactory<RemoveFromPlayList>(
        () => RemoveFromPlayList(getIt<PlayListRepository>()),
  );

  getIt.registerFactory<GetMusicFromPlayList>(
        () => GetMusicFromPlayList(getIt<PlayListRepository>()),
  );

  getIt.registerFactory<AddMusicIDToList>(
        () => AddMusicIDToList(getIt<PlayListRepository>()),
  );

  getIt.registerFactory<RemoveMusicIDFromList>(
        () => RemoveMusicIDFromList(getIt<PlayListRepository>()),
  );

  getIt.registerFactory<IsMusicInPlaylist>(
        () => IsMusicInPlaylist(getIt<PlayListRepository>()),
  );

  // Recently Played
  getIt.registerFactory<GetRecentlyPlayedSongs>(
        () => GetRecentlyPlayedSongs(
      getIt<RecentlyPlaySongRepository>(),
    ),
  );

  getIt.registerFactory<SaveRecentlyPlayedSong>(
        () => SaveRecentlyPlayedSong(
      getIt<RecentlyPlaySongRepository>(),
    ),
  );

  // Singer and Album
  getIt.registerFactory<GetAllAlbums>(
        () => GetAllAlbums(getIt<AlbumRepository>()),
  );

  getIt.registerFactory<GetSingerAllAlbums>(
        () => GetSingerAllAlbums(getIt<AlbumRepository>()),
  );

  getIt.registerFactory<GetAlbumAllSongs>(
        () => GetAlbumAllSongs(getIt<AlbumRepository>()),
  );

  getIt.registerFactory<GetFamousSingers>(
        () => GetFamousSingers(getIt<SingerRepository>()),
  );

  getIt.registerFactory<GetAllSingers>(
        () => GetAllSingers(getIt<SingerRepository>()),
  );

  getIt.registerFactory<GetAllSingerNames>(
        () => GetAllSingerNames(getIt<SingerRepository>()),
  );

  // Privacy
  getIt.registerLazySingleton<GetPrivacyAgreement>(
        () => GetPrivacyAgreement(getIt<PrivacyRepository>()),
  );

  getIt.registerLazySingleton<AcceptPrivacyPolicy>(
        () => AcceptPrivacyPolicy(getIt<PrivacyRepository>()),
  );

  // ============================================================
  // BLOCS
  // ============================================================

  // Authentication
  getIt.registerFactory<FetchUserBloc>(
        () => FetchUserBloc(
      getCurrentUser: getIt<GetCurrentUser>(),
      logoutUser: getIt<LogoutUser>(),
    ),
  );

  getIt.registerFactory<LoginUserBloc>(
        () => LoginUserBloc(
      firstStepLogin: getIt<FirstStepLogin>(),
      secondStepLogin: getIt<SecondStepLogin>(),
    ),
  );

  getIt.registerFactory<LoginUserExistBloc>(
        () => LoginUserExistBloc(getIt<CheckUserExist>()),
  );

  getIt.registerFactory<RegisterUserBloc>(
        () => RegisterUserBloc(getIt<RequestPublic>()),
  );

  getIt.registerFactory<RegUserExistBloc>(
        () => RegUserExistBloc(getIt<CheckUserExist>()),
  );

  // Category Songs
  getIt.registerFactory<CategoryBloc>(
        () => CategoryBloc(getIt<GetAllCategories>()),
  );

  getIt.registerFactory<CategoryItemBloc>(
        () => CategoryItemBloc(getIt<GetCategorySongs>()),
  );

  getIt.registerFactory<CategorySongForMiniPlayerBloc>(
        () => CategorySongForMiniPlayerBloc(getIt<GetCategorySongs>()),
  );

  // Download
  getIt.registerFactory<DownloadBloc>(
        () => DownloadBloc(getIt<DownloadFile>()),
  );

  // Home
  getIt.registerFactory<NewAlbumBloc>(
        () => NewAlbumBloc(getIt<GetNewAlbum>()),
  );

  // Main
  getIt.registerFactory<InternetConnectionBloc>(
        () => InternetConnectionBloc(
      getIt<CheckInternetConnection>(),
    ),
  );

  // New Songs
  getIt.registerFactory<NewSongBloc>(
        () => NewSongBloc(getIt<GetAllNewSongs>()),
  );

  // Play Song
  getIt.registerFactory<LoopButtonStateBloc>(
        () => LoopButtonStateBloc(
      getLoopButtonState: getIt<GetLoopButtonState>(),
      setLoopButtonState: getIt<SetLoopButtonState>(),
    ),
  );

  getIt.registerFactory<PlayButtonStateBloc>(
        () => PlayButtonStateBloc(
      getPlayButtonState: getIt<GetPlayButtonState>(),
      setPlayButtonState: getIt<SetPlayButtonState>(),
    ),
  );

  getIt.registerFactory<AudioControlBloc>(
        () => AudioControlBloc(
      audioHandler: getIt<MyAudioHandler>(),
      saveRecentlyPlayedSong: getIt<SaveRecentlyPlayedSong>(),
      saveMiniPlayer: getIt<SaveMiniPlayer>(),
      saveCurrentSong: getIt<SaveCurrentSong>(),
    ),
  );

  // Playlist
  getIt.registerFactory<PlaylistBloc>(
        () => PlaylistBloc(
      addToPlayList: getIt<AddToPlayList>(),
      removeFromPlayList: getIt<RemoveFromPlayList>(),
      getMusicFromPlayList: getIt<GetMusicFromPlayList>(),
      addMusicIDToList: getIt<AddMusicIDToList>(),
      removeMusicIDFromList: getIt<RemoveMusicIDFromList>(),
      isMusicInPlaylist: getIt<IsMusicInPlaylist>(),
    ),
  );

  // Search
  getIt.registerFactory<SearchWordBloc>(
        () => SearchWordBloc(getIt<SearchRepository>()),
  );

  // Singer and Album
  getIt.registerFactory<AlbumBloc>(
        () => AlbumBloc(
      getAllAlbums: getIt<GetAllAlbums>(),
      getSingerAllAlbums: getIt<GetSingerAllAlbums>(),
      getAlbumAllSongs: getIt<GetAlbumAllSongs>(),
    ),
  );

  getIt.registerFactory<SingerBloc>(
        () => SingerBloc(
      getFamousSingers: getIt<GetFamousSingers>(),
      getAllSingers: getIt<GetAllSingers>(),
      getAllSingerNames: getIt<GetAllSingerNames>(),
    ),
  );

  // Song
  getIt.registerFactory<SongBloc>(
        () => SongBloc(getIt<SongRepository>()),
  );
}
