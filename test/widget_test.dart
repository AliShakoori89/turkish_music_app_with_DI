import 'package:audio_service/audio_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ritim/Core/DI/injection.dart';
import 'package:ritim/Core/Utils/helpers/audio_handler.dart';
import 'package:ritim/Features/Category_Songs_Page/Domain/repositories/category_item_repository.dart';
import 'package:ritim/Features/Category_Songs_Page/Domain/repositories/category_repository.dart';
import 'package:ritim/Features/Category_Songs_Page/Presentation/Bloc/category_bloc/bloc.dart';
import 'package:ritim/Features/Category_Songs_Page/Presentation/Bloc/category_item_bloc/bloc.dart';
import 'package:ritim/Features/Category_Songs_Page/Presentation/Bloc/category_songs_for_mini_player_bloc/bloc.dart';
import 'package:ritim/Features/Download_Page/Presentation/Bloc/download_bloc/bloc.dart';
import 'package:ritim/Features/Download_Page/Domain/repositories/download_repository.dart';

import 'package:ritim/Features/Home_Page/Domain/repositories/new_album_repository.dart';
import 'package:ritim/Features/Home_Page/Presentation/Bloc/New_Album_Bloc/bloc.dart';
import 'package:ritim/Features/Main_Page/Domain/repositories/internet_connection_repository.dart';
import 'package:ritim/Features/Main_Page/Presentation/Bloc/internet_connection_bloc/bloc.dart';

import 'package:ritim/Features/New_Song_Page/Domain/repositories/new_song_repository.dart';
import 'package:ritim/Features/New_Song_Page/Presentation/Bloc/new_song_bloc/bloc.dart';
import 'package:ritim/Features/Play_Song_Page/Domain/repositories/mini_player_repository.dart';
import 'package:ritim/Features/Play_Song_Page/Domain/useCases/save_mini_player.dart';
import 'package:ritim/Features/Play_Song_Page/Presentation/Bloc/song_control_bloc/audio_control_bloc.dart';
import 'package:ritim/Features/Playlist_Page/Presentation/Bloc/play_list_bloc/bloc.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Domain/repositories/recently_play_song_repository.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Domain/useCases/save_recently_played_song.dart';

import 'package:ritim/Features/Song_Page/Domain/repositories/song_repository.dart';
import 'package:ritim/Features/Song_Page/Presentation/Bloc/song_bloc/bloc.dart';

import 'package:ritim/Features/Singer_Page/Domain/repositories/album_repository.dart';
import 'package:ritim/Features/Singer_Page/Presentation/Bloc/album_bloc/bloc.dart';

import 'package:ritim/Features/Authentication_Page/Domain/repositories/user_repository.dart';

import 'package:ritim/Features/Profile_Page/Presentation/Bloc/user_bloc/fetch_user_bloc/bloc.dart';
import 'package:ritim/Features/Authentication_Page/Presentation/Bloc/login_user_bloc/bloc.dart';
import 'package:ritim/Features/Authentication_Page/Presentation/Bloc/login_user_exist_bloc/login_user_bloc.dart';
import 'package:ritim/Features/Authentication_Page/Presentation/Bloc/register_user_bloc/bloc.dart';
import 'package:ritim/Features/Authentication_Page/Presentation/Bloc/register_user_exist_bloc/reg_user_bloc.dart';
import 'package:ritim/Features/Playlist_Page/Domain/repositories/play_list_repository.dart';

import 'package:ritim/Features/Privacy_Screen_Page/Data/dataSources/privacy_local_data_source.dart';
import 'package:ritim/Features/Privacy_Screen_Page/Domain/repositories/privacy_repository.dart';
import 'package:ritim/Features/Privacy_Screen_Page/Domain/useCases/accept_privacy_policy.dart';
import 'package:ritim/Features/Privacy_Screen_Page/Domain/useCases/get_privacy_agreement.dart';

class FakeMyAudioHandler extends BaseAudioHandler implements MyAudioHandler {
  @override
  MiniPlayerRepository get miniPlayerRepo =>
      getIt<MiniPlayerRepository>();

  @override
  Future<void> stop() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    dotenv.testLoad(
      fileInput: 'MAP_APIKEY=test_api_key',
    );

    configureDependencies();
  });

  tearDown(() async {
    await getIt.reset();
  });

  group('Dependency Injection', () {
    test('should register SongRepository as singleton', () {
      final first = getIt<SongRepository>();
      final second = getIt<SongRepository>();

      expect(identical(first, second), isTrue);
    });

    test('should register AlbumRepository as singleton', () {
      final first = getIt<AlbumRepository>();
      final second = getIt<AlbumRepository>();

      expect(identical(first, second), isTrue);
    });

    test('should create a new SongBloc instance each time', () async {
      final first = getIt<SongBloc>();
      final second = getIt<SongBloc>();

      expect(identical(first, second), isFalse);

      await Future.wait([
        first.close(),
        second.close(),
      ]);
    });

    test('should create a new AlbumBloc instance each time', () async {
      final first = getIt<AlbumBloc>();
      final second = getIt<AlbumBloc>();

      expect(identical(first, second), isFalse);

      await Future.wait([
        first.close(),
        second.close(),
      ]);
    });

    test('should register NewSongRepository as singleton', () {
      final first = getIt<NewSongRepository>();
      final second = getIt<NewSongRepository>();

      expect(identical(first, second), isTrue);
    });

    test('should register NewAlbumRepository as singleton', () {
      final first = getIt<NewAlbumRepository>();
      final second = getIt<NewAlbumRepository>();

      expect(identical(first, second), isTrue);
    });

    test('should create a new NewSongBloc instance each time', () async {
      final first = getIt<NewSongBloc>();
      final second = getIt<NewSongBloc>();

      expect(identical(first, second), isFalse);

      await Future.wait([
        first.close(),
        second.close(),
      ]);
    });

    test('should create a new NewAlbumBloc instance each time', () async {
      final first = getIt<NewAlbumBloc>();
      final second = getIt<NewAlbumBloc>();

      expect(identical(first, second), isFalse);

      await Future.wait([
        first.close(),
        second.close(),
      ]);
    });

    // Authentication Repository

    test('should register UserRepository as singleton', () {
      final first = getIt<UserRepository>();
      final second = getIt<UserRepository>();

      expect(identical(first, second), isTrue);
    });

    // Authentication Blocs

    test('should create a new FetchUserBloc instance each time', () async {
      final first = getIt<FetchUserBloc>();
      final second = getIt<FetchUserBloc>();

      expect(identical(first, second), isFalse);

      await Future.wait([
        first.close(),
        second.close(),
      ]);
    });

    test('should create a new LoginUserBloc instance each time', () async {
      final first = getIt<LoginUserBloc>();
      final second = getIt<LoginUserBloc>();

      expect(identical(first, second), isFalse);

      await Future.wait([
        first.close(),
        second.close(),
      ]);
    });

    test(
      'should create a new LoginUserExistBloc instance each time',
      () async {
        final first = getIt<LoginUserExistBloc>();
        final second = getIt<LoginUserExistBloc>();

        expect(identical(first, second), isFalse);

        await Future.wait([
          first.close(),
          second.close(),
        ]);
      },
    );

    test('should create a new RegisterUserBloc instance each time', () async {
      final first = getIt<RegisterUserBloc>();
      final second = getIt<RegisterUserBloc>();

      expect(identical(first, second), isFalse);

      await Future.wait([
        first.close(),
        second.close(),
      ]);
    });

    test('should create a new RegUserExistBloc instance each time', () async {
      final first = getIt<RegUserExistBloc>();
      final second = getIt<RegUserExistBloc>();

      expect(identical(first, second), isFalse);

      await Future.wait([
        first.close(),
        second.close(),
      ]);
    });

    // Category Repositories

    test('should register CategoryRepository as singleton', () {
      final first = getIt<CategoryRepository>();
      final second = getIt<CategoryRepository>();

      expect(identical(first, second), isTrue);
    });

    test('should register CategoryItemRepository as singleton', () {
      final first = getIt<CategoryItemRepository>();
      final second = getIt<CategoryItemRepository>();

      expect(identical(first, second), isTrue);
    });

    // Category Blocs

    test('should create a new CategoryBloc instance each time', () async {
      final first = getIt<CategoryBloc>();
      final second = getIt<CategoryBloc>();

      expect(identical(first, second), isFalse);

      await Future.wait([
        first.close(),
        second.close(),
      ]);
    });

    test('should create a new CategoryItemBloc instance each time', () async {
      final first = getIt<CategoryItemBloc>();
      final second = getIt<CategoryItemBloc>();

      expect(identical(first, second), isFalse);

      await Future.wait([
        first.close(),
        second.close(),
      ]);
    });

    test(
      'should create a new CategorySongForMiniPlayerBloc instance each time',
      () async {
        final first = getIt<CategorySongForMiniPlayerBloc>();
        final second = getIt<CategorySongForMiniPlayerBloc>();

        expect(identical(first, second), isFalse);

        await Future.wait([
          first.close(),
          second.close(),
        ]);
      },
    );

    // Download Repository

    test('should register DownloadRepository as singleton', () {
      final first = getIt<DownloadRepository>();
      final second = getIt<DownloadRepository>();

      expect(identical(first, second), isTrue);
    });

    // Download Bloc

    test('should create a new DownloadBloc instance each time', () async {
      final first = getIt<DownloadBloc>();
      final second = getIt<DownloadBloc>();

      expect(identical(first, second), isFalse);

      await Future.wait([
        first.close(),
        second.close(),
      ]);
    });
  });

  // Main Page Repository

  test('should register InternetConnectionRepository as singleton', () {
    final first = getIt<InternetConnectionRepository>();
    final second = getIt<InternetConnectionRepository>();

    expect(identical(first, second), isTrue);
  });

  // Main Page Bloc

  test(
    'should create a new InternetConnectionBloc instance each time',
    () async {
      final first = getIt<InternetConnectionBloc>();
      final second = getIt<InternetConnectionBloc>();

      expect(identical(first, second), isFalse);

      await Future.wait([
        first.close(),
        second.close(),
      ]);
    },
  );

  // Playlist Repository

  test('should register PlayListRepository as singleton', () {
    final first = getIt<PlayListRepository>();
    final second = getIt<PlayListRepository>();

    expect(identical(first, second), isTrue);
  });

  // Playlist Bloc

  test('should create a new PlaylistBloc instance each time', () async {
    final first = getIt<PlaylistBloc>();
    final second = getIt<PlaylistBloc>();

    expect(identical(first, second), isFalse);

    await Future.wait([
      first.close(),
      second.close(),
    ]);
  });

  test(
    'should register RecentlyPlaySongRepository as singleton',
    () {
      final first = getIt<RecentlyPlaySongRepository>();
      final second = getIt<RecentlyPlaySongRepository>();

      expect(identical(first, second), isTrue);
    },
  );

  test(
    'should create a new AudioControlBloc instance each time',
    () async {
      final fakeAudioHandler = FakeMyAudioHandler();

      getIt.registerSingleton<MyAudioHandler>(fakeAudioHandler);

      final first = getIt<AudioControlBloc>();
      final second = getIt<AudioControlBloc>();

      expect(identical(first, second), isFalse);

      expect(identical(first.audioHandler, fakeAudioHandler), isTrue);
      expect(identical(second.audioHandler, fakeAudioHandler), isTrue);

      expect(
        first.saveRecentlyPlayedSong,
        isA<SaveRecentlyPlayedSong>(),
      );

      expect(
        identical(
          first.saveMiniPlayer,
          getIt<SaveMiniPlayer>(),
        ),
        isTrue,
      );

      await Future.wait([
        first.close(),
        second.close(),
      ]);
    },
  );

  // Privacy Screen Page

  test('should register PrivacyLocalDataSource as singleton', () {
    final first = getIt<PrivacyLocalDataSource>();
    final second = getIt<PrivacyLocalDataSource>();

    expect(identical(first, second), isTrue);
  });

  test('should register PrivacyRepository as singleton', () {
    final first = getIt<PrivacyRepository>();
    final second = getIt<PrivacyRepository>();

    expect(identical(first, second), isTrue);
  });

  test('should register GetPrivacyAgreement as singleton', () {
    final first = getIt<GetPrivacyAgreement>();
    final second = getIt<GetPrivacyAgreement>();

    expect(identical(first, second), isTrue);
  });

  test('should register AcceptPrivacyPolicy as singleton', () {
    final first = getIt<AcceptPrivacyPolicy>();
    final second = getIt<AcceptPrivacyPolicy>();

    expect(identical(first, second), isTrue);
  });
}
