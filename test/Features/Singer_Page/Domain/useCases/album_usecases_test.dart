import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/Features/Singer_Page/Data/models/album_model.dart';
import 'package:ritim/Features/Singer_Page/Domain/repositories/album_repository.dart';
import 'package:ritim/Features/Singer_Page/Domain/useCases/get_all_albums.dart';
import 'package:ritim/Features/Singer_Page/Domain/useCases/get_singer_all_albums.dart';
import 'package:ritim/Features/Singer_Page/Domain/useCases/get_album_all_songs.dart';

class FakeAlbumRepository implements AlbumRepository {
  String? receivedChar;
  int? receivedSingerId;
  int? receivedAlbumId;

  final albums = <AlbumDataModel>[
    AlbumDataModel(id: 1, name: 'Album 1'),
    AlbumDataModel(id: 2, name: 'Album 2'),
  ];

  final songs = <AlbumDataMusicModel>[
    AlbumDataMusicModel(id: 10, name: 'Song 1'),
    AlbumDataMusicModel(id: 11, name: 'Song 2'),
  ];

  @override
  Future<List<AlbumDataModel>> getAllAlbum(String char) async {
    receivedChar = char;
    return albums;
  }

  @override
  Future<List<AlbumDataModel>> getSingerAllAlbum(int singerID) async {
    receivedSingerId = singerID;
    return albums;
  }

  @override
  Future<List<AlbumDataMusicModel>> getAlbumAllSongsByID(int albumID) async {
    receivedAlbumId = albumID;
    return songs;
  }
}

void main() {
  late FakeAlbumRepository repository;

  setUp(() {
    repository = FakeAlbumRepository();
  });

  group('GetAllAlbums', () {
    test('should return albums and pass the requested character', () async {
      final useCase = GetAllAlbums(repository);

      final result = await useCase('A');

      expect(result, same(repository.albums));
      expect(repository.receivedChar, 'A');
    });
  });

  group('GetSingerAllAlbums', () {
    test('should return singer albums and pass singer ID', () async {
      final useCase = GetSingerAllAlbums(repository);

      final result = await useCase(25);

      expect(result, same(repository.albums));
      expect(repository.receivedSingerId, 25);
    });
  });

  group('GetAlbumAllSongs', () {
    test('should return album songs and pass album ID', () async {
      final useCase = GetAlbumAllSongs(repository);

      final result = await useCase(100);

      expect(result, same(repository.songs));
      expect(repository.receivedAlbumId, 100);
    });
  });
}
