import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get_it/get_it.dart';

import '../../Features/Authentication_Page/Data/repositories/user_repository_impl.dart';
import '../../Features/Authentication_Page/Domain/useCases/check_user_exist.dart';
import '../../Features/Authentication_Page/Domain/useCases/first_step_login.dart';
import '../../Features/Authentication_Page/Domain/useCases/get_current_user.dart';
import '../../Features/Authentication_Page/Domain/useCases/logout_user.dart';
import '../../Features/Authentication_Page/Domain/useCases/request_public.dart';
import '../../Features/Authentication_Page/Domain/useCases/second_step_login.dart';
import '../../Features/Category_Songs_Page/Presentation/Bloc/category_bloc/bloc.dart';
import '../../Features/Category_Songs_Page/Presentation/Bloc/category_item_bloc/bloc.dart';
import '../../Features/Category_Songs_Page/Presentation/Bloc/category_songs_for_mini_player_bloc/bloc.dart';
import '../../Features/Download_Page/Presentation/Bloc/download_bloc/bloc.dart';
import '../../Features/Main_Page/Data/dataSources/internet_connection_data_source.dart';
import '../../Features/Main_Page/Data/repositories/internet_connection_repository_impl.dart';
import '../../Features/Main_Page/Domain/repositories/internet_connection_repository.dart';
import '../../Features/Main_Page/Domain/useCases/check_internet_connection.dart';
import '../../Features/Main_Page/Presentation/Bloc/internet_connection_bloc/bloc.dart';
import '../../Features/Play_Song_Page/Domain/mini_playing_container_repository.dart';
import '../../Features/Play_Song_Page/Presentation/Bloc/loop_button_state_bloc/bloc.dart';
import '../../Features/Play_Song_Page/Presentation/Bloc/play_button_state_bloc/bloc.dart';
import '../../Features/Play_Song_Page/Presentation/Bloc/song_control_bloc/audio_control_bloc.dart';
import '../../Features/Playlist_Page/Data/dataSources/playlist_remote_data_source.dart';
import '../../Features/Playlist_Page/Data/repositories/play_list_repository_impl.dart';
import '../../Features/Playlist_Page/Presentation/Bloc/play_list_bloc/bloc.dart';
import '../../Features/Singer_Page/Domain/repositories/album_repository.dart';
import '../../Features/Singer_Page/Data/repositories/album_repository_impl.dart';
import '../../Features/Singer_Page/Domain/useCases/get_all_albums.dart';
import '../../Features/Singer_Page/Domain/useCases/get_singer_all_albums.dart';
import '../../Features/Singer_Page/Domain/useCases/get_album_all_songs.dart';
import '../../Features/Singer_Page/Domain/repositories/singer_repository.dart';
import '../../Features/Singer_Page/Presentation/Bloc/album_bloc/bloc.dart';

import '../../Features/Singer_Page/Presentation/Bloc/singer_bloc/bloc.dart';
import '../../Features/Song_Page/Data/repositories/song_repository_impl.dart';
import '../../Features/Song_Page/Domain/repositories/song_repository.dart';
import '../../Features/Song_Page/Presentation/Bloc/song_bloc/bloc.dart';

import '../../Features/New_Song_Page/Data/dataSources/new_song_remote_data_source.dart';
import '../../Features/New_Song_Page/Data/repositories/new_song_repository_impl.dart';
import '../../Features/New_Song_Page/Domain/repositories/new_song_repository.dart';
import '../../Features/New_Song_Page/Domain/useCases/get_all_new_songs.dart';
import '../../Features/New_Song_Page/Presentation/Bloc/new_song_bloc/bloc.dart';

import '../../Features/Home_Page/Presentation/Bloc/New_Album_Bloc/bloc.dart';

import '../../Features/Authentication_Page/Domain/repositories/user_repository.dart';
import '../../Features/Profile_Page/Presentation/Bloc/user_bloc/fetch_user_bloc/bloc.dart';
import '../../Features/Authentication_Page/Presentation/Bloc/login_user_bloc/bloc.dart';
import '../../Features/Authentication_Page/Presentation/Bloc/login_user_exist_bloc/login_user_bloc.dart';
import '../../Features/Authentication_Page/Presentation/Bloc/register_user_bloc/bloc.dart';
import '../../Features/Authentication_Page/Presentation/Bloc/register_user_exist_bloc/reg_user_bloc.dart';
import 'package:ritim/Core/Utils/helpers/audio_handler.dart';

import '../../Features/Recently_Played_List_Page/Data/repositories/recently_play_song_repository_impl.dart';
import '../../Features/Recently_Played_List_Page/Domain/repositories/recently_play_song_repository.dart';

import '../../Features/Recently_Played_List_Page/Domain/useCases/get_recently_played_songs.dart';
import '../../Features/Recently_Played_List_Page/Domain/useCases/save_recently_played_song.dart';

import '../../Features/Playlist_Page/Domain/repositories/play_list_repository.dart';
import '../../Features/Playlist_Page/Domain/useCases/add_music_id_to_list.dart';
import '../../Features/Playlist_Page/Domain/useCases/add_to_play_list.dart';
import '../../Features/Playlist_Page/Domain/useCases/get_music_from_play_list.dart';
import '../../Features/Playlist_Page/Domain/useCases/is_music_in_playlist.dart';
import '../../Features/Playlist_Page/Domain/useCases/remove_from_play_list.dart';
import '../../Features/Playlist_Page/Domain/useCases/remove_music_id_from_list.dart';

import '../../Features/Singer_Page/Data/repositories/singer_repository_impl.dart';
import '../../Features/Singer_Page/Domain/useCases/get_all_singers.dart';
import '../../Features/Singer_Page/Domain/useCases/get_all_singer_names.dart';
import '../../Features/Singer_Page/Domain/useCases/get_famous_singers.dart';

import '../../Features/Download_Page/Data/dataSources/download_data_source.dart';
import '../../Features/Download_Page/Data/dataSources/download_notification_service.dart';
import '../../Features/Download_Page/Data/dataSources/download_notification_service_impl.dart';
import '../../Features/Download_Page/Data/repositories/download_repository_impl.dart';
import '../../Features/Download_Page/Domain/repositories/download_repository.dart';
import '../../Features/Download_Page/Domain/useCases/download_file.dart';

import '../../Features/Category_Songs_Page/Data/dataSources/category_remote_data_source.dart';
import '../../Features/Category_Songs_Page/Data/repositories/category_item_repository_impl.dart';
import '../../Features/Category_Songs_Page/Data/repositories/category_repository_impl.dart';
import '../../Features/Category_Songs_Page/Domain/repositories/category_item_repository.dart';
import '../../Features/Category_Songs_Page/Domain/repositories/category_repository.dart';
import '../../Features/Category_Songs_Page/Domain/useCases/get_all_categories.dart';
import '../../Features/Category_Songs_Page/Domain/useCases/get_category_songs.dart';

import '../../Features/Privacy_Screen_Page/Data/dataSources/privacy_local_data_source.dart';
import '../../Features/Privacy_Screen_Page/Data/repositories/privacy_repository_impl.dart';
import '../../Features/Privacy_Screen_Page/Domain/repositories/privacy_repository.dart';
import '../../Features/Privacy_Screen_Page/Domain/useCases/accept_privacy_policy.dart';
import '../../Features/Privacy_Screen_Page/Domain/useCases/get_privacy_agreement.dart';

import '../../Features/Home_Page/Data/dataSources/new_album_remote_data_source.dart';
import '../../Features/Home_Page/Data/repositories/new_album_repository_impl.dart';
import '../../Features/Home_Page/Domain/repositories/new_album_repository.dart';

import '../../Features/Recently_Played_List_Page/Data/dataSources/recently_played_local_data_source.dart';
import '../../Features/Recently_Played_List_Page/Data/dataSources/recently_played_local_data_source_impl.dart';

import '../../Features/Play_Song_Page/Data/dataSources/button_state_local_data_source.dart';
import '../../Features/Play_Song_Page/Data/repositories/loop_button_state_repository_impl.dart';
import '../../Features/Play_Song_Page/Data/repositories/play_button_state_repository_impl.dart';
import '../../Features/Play_Song_Page/Domain/repositories/loop_button_state_repository.dart';
import '../../Features/Play_Song_Page/Domain/repositories/play_button_state_repository.dart';
import '../../Features/Play_Song_Page/Domain/useCases/get_loop_button_state.dart';
import '../../Features/Play_Song_Page/Domain/useCases/set_loop_button_state.dart';
import '../../Features/Play_Song_Page/Domain/useCases/get_play_button_state.dart';
import '../../Features/Play_Song_Page/Domain/useCases/set_play_button_state.dart';

import '../../Features/Play_Song_Page/Data/dataSources/current_song_local_data_source.dart';
import '../../Features/Play_Song_Page/Data/repositories/current_song_repository_impl.dart';
import '../../Features/Play_Song_Page/Domain/repositories/current_song_repository.dart';
import '../../Features/Play_Song_Page/Domain/useCases/save_current_song.dart';

final GetIt getIt = GetIt.instance;

void configureDependencies({
  FlutterLocalNotificationsPlugin? notificationsPlugin,
}) {
  // Repositories

  getIt.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(),
  );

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

  getIt.registerLazySingleton<AlbumRepository>(
    () => AlbumRepositoryImpl(),
  );

  getIt.registerLazySingleton<NewSongRemoteDataSource>(
    () => NewSongRemoteDataSourceImpl(),
  );

  getIt.registerLazySingleton<NewSongRepository>(
    () => NewSongRepositoryImpl(getIt<NewSongRemoteDataSource>()),
  );

  getIt.registerLazySingleton<NewAlbumRemoteDataSource>(
    () => NewAlbumRemoteDataSourceImpl(),
  );

  getIt.registerLazySingleton<NewAlbumRepository>(
    () => NewAlbumRepositoryImpl(
      remoteDataSource: getIt<NewAlbumRemoteDataSource>(),
    ),
  );

  getIt.registerLazySingleton<SongRepository>(
    () => SongRepositoryImpl(),
  );

  getIt.registerFactory<CheckUserExist>(
    () => CheckUserExist(getIt<UserRepository>()),
  );

  // Blocs

  getIt.registerFactory<SongBloc>(
    () => SongBloc(getIt<SongRepository>()),
  );

  getIt.registerFactory<GetAllAlbums>(
    () => GetAllAlbums(getIt<AlbumRepository>()),
  );

  getIt.registerFactory<GetSingerAllAlbums>(
    () => GetSingerAllAlbums(getIt<AlbumRepository>()),
  );

  getIt.registerFactory<GetAlbumAllSongs>(
    () => GetAlbumAllSongs(getIt<AlbumRepository>()),
  );

  getIt.registerFactory<AlbumBloc>(
    () => AlbumBloc(
      getAllAlbums: getIt<GetAllAlbums>(),
      getSingerAllAlbums: getIt<GetSingerAllAlbums>(),
      getAlbumAllSongs: getIt<GetAlbumAllSongs>(),
    ),
  );

  getIt.registerFactory<GetAllNewSongs>(
    () => GetAllNewSongs(getIt<NewSongRepository>()),
  );

  getIt.registerFactory<NewSongBloc>(
    () => NewSongBloc(getIt<GetAllNewSongs>()),
  );

  getIt.registerFactory<NewAlbumBloc>(
    () => NewAlbumBloc(getIt<NewAlbumRepository>()),
  );

  getIt.registerFactory<RequestPublic>(
    () => RequestPublic(getIt<UserRepository>()),
  );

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

  // Category Songs Page - DataSource

  getIt.registerLazySingleton<CategoryRemoteDataSource>(
    () => CategoryRemoteDataSource(),
  );

  // Category Songs Page - Repositories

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

  // Category Songs Page - UseCases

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

  // Category Songs Page - Blocs

  getIt.registerFactory<CategoryBloc>(
    () => CategoryBloc(
      getIt<GetAllCategories>(),
    ),
  );

  getIt.registerFactory<CategoryItemBloc>(
    () => CategoryItemBloc(
      getIt<GetCategorySongs>(),
    ),
  );

  getIt.registerFactory<CategorySongForMiniPlayerBloc>(
    () => CategorySongForMiniPlayerBloc(
      getIt<GetCategorySongs>(),
    ),
  );

  getIt.registerLazySingleton<DownloadDataSource>(
    () => DownloadDataSource(),
  );

  getIt.registerLazySingleton<DownloadNotificationService>(
    () => DownloadNotificationServiceImpl(
      notificationsPlugin ?? FlutterLocalNotificationsPlugin(),
    ),
  );

  getIt.registerLazySingleton<DownloadRepository>(
    () => DownloadRepositoryImpl(
      dataSource: getIt<DownloadDataSource>(),
      notificationService: getIt<DownloadNotificationService>(),
    ),
  );

  getIt.registerLazySingleton<DownloadFile>(
    () => DownloadFile(getIt<DownloadRepository>()),
  );

  getIt.registerFactory<DownloadBloc>(
    () => DownloadBloc(getIt<DownloadFile>()),
  );

  getIt.registerLazySingleton<InternetConnectionDataSource>(
    () => InternetConnectionDataSource(),
  );

  getIt.registerLazySingleton<InternetConnectionRepository>(
    () => InternetConnectionRepositoryImpl(
      dataSource: getIt<InternetConnectionDataSource>(),
    ),
  );

  getIt.registerLazySingleton<CheckInternetConnection>(
    () => CheckInternetConnection(
      getIt<InternetConnectionRepository>(),
    ),
  );

  getIt.registerFactory<InternetConnectionBloc>(
    () => InternetConnectionBloc(
      getIt<CheckInternetConnection>(),
    ),
  );

  getIt.registerLazySingleton<PlaylistRemoteDataSource>(
    () => PlaylistRemoteDataSource(),
  );

  getIt.registerLazySingleton<PlayListRepository>(
    () => PlayListRepositoryImpl(
      dataSource: getIt<PlaylistRemoteDataSource>(),
    ),
  );

  getIt.registerFactory<AddToPlayList>(
    () => AddToPlayList(
      getIt<PlayListRepository>(),
    ),
  );

  getIt.registerFactory<RemoveFromPlayList>(
    () => RemoveFromPlayList(
      getIt<PlayListRepository>(),
    ),
  );

  getIt.registerFactory<GetMusicFromPlayList>(
    () => GetMusicFromPlayList(
      getIt<PlayListRepository>(),
    ),
  );

  getIt.registerFactory<AddMusicIDToList>(
    () => AddMusicIDToList(
      getIt<PlayListRepository>(),
    ),
  );

  getIt.registerFactory<RemoveMusicIDFromList>(
    () => RemoveMusicIDFromList(
      getIt<PlayListRepository>(),
    ),
  );

  getIt.registerFactory<IsMusicInPlaylist>(
    () => IsMusicInPlaylist(
      getIt<PlayListRepository>(),
    ),
  );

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

  getIt.registerLazySingleton<ButtonStateLocalDataSource>(
        () => ButtonStateLocalDataSource(),
  );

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

  getIt.registerLazySingleton<MiniPlayerRepo>(
        () => MiniPlayerRepo(),
  );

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

  getIt.registerLazySingleton<RecentlyPlayedLocalDataSource>(
        () => RecentlyPlayedLocalDataSourceImpl(),
  );

  getIt.registerLazySingleton<RecentlyPlaySongRepository>(
        () => RecentlyPlaySongRepositoryImpl(
      dataSource: getIt<RecentlyPlayedLocalDataSource>(),
    ),
  );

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

  getIt.registerLazySingleton<SingerRepository>(
    () => SingerRepositoryImpl(),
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

  getIt.registerFactory<SingerBloc>(
    () => SingerBloc(
      getFamousSingers: getIt<GetFamousSingers>(),
      getAllSingers: getIt<GetAllSingers>(),
      getAllSingerNames: getIt<GetAllSingerNames>(),
    ),
  );

  // Current Song - DataSource
  getIt.registerLazySingleton<CurrentSongLocalDataSource>(
        () => CurrentSongLocalDataSource(),
  );

// Current Song - Repository
  getIt.registerLazySingleton<CurrentSongRepository>(
        () => CurrentSongRepositoryImpl(
      getIt<CurrentSongLocalDataSource>(),
    ),
  );

// Current Song - UseCase
  getIt.registerFactory<SaveCurrentSong>(
        () => SaveCurrentSong(
      getIt<CurrentSongRepository>(),
    ),
  );

  getIt.registerFactory<AudioControlBloc>(
        () => AudioControlBloc(
      audioHandler: getIt<MyAudioHandler>(),
      saveRecentlyPlayedSong: getIt<SaveRecentlyPlayedSong>(),
      miniPlayerRepo: getIt<MiniPlayerRepo>(),
      saveCurrentSong: getIt<SaveCurrentSong>(),
    ),
  );

  // Privacy Screen Page - DataSource

  getIt.registerLazySingleton<PrivacyLocalDataSource>(
    () => PrivacyLocalDataSource(),
  );

  // Privacy Screen Page - Repository

  getIt.registerLazySingleton<PrivacyRepository>(
    () => PrivacyRepositoryImpl(
      localDataSource: getIt<PrivacyLocalDataSource>(),
    ),
  );

  // Privacy Screen Page - UseCases

  getIt.registerLazySingleton<GetPrivacyAgreement>(
    () => GetPrivacyAgreement(
      getIt<PrivacyRepository>(),
    ),
  );

  getIt.registerLazySingleton<AcceptPrivacyPolicy>(
    () => AcceptPrivacyPolicy(
      getIt<PrivacyRepository>(),
    ),
  );
}

