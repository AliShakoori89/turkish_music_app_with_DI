
import 'package:ritim/Features/Singer_Page/Data/dataSources/album_remote_data_source.dart';
import 'package:ritim/Features/Singer_Page/Domain/repositories/album_repository.dart';
import 'package:ritim/Features/Singer_Page/Data/models/album_model.dart';

class AlbumRepositoryImpl implements AlbumRepository {
  final AlbumRemoteDataSource _remoteDataSource;

  AlbumRepositoryImpl({
    required AlbumRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  @override
  Future<List<AlbumDataModel>> getAllAlbum(String char) async {
    return _remoteDataSource.getAllAlbum(char);
  }

  @override
  Future<List<AlbumDataModel>> getSingerAllAlbum(int singerID) async {
    final singerAllAlbum =
    await _remoteDataSource.getSingerAllAlbum(singerID);

    if (singerAllAlbum.data == null ||
        singerAllAlbum.data!.isEmpty) {
      return [];
    }

    final albums = List<AlbumDataModel>.from(singerAllAlbum.data!);

    albums.sort((a, b) {
      final yearA = _extractYearOrAlbum(a.name ?? '');
      final yearB = _extractYearOrAlbum(b.name ?? '');

      final parsedYearA = int.tryParse(yearA);
      final parsedYearB = int.tryParse(yearB);

      if (parsedYearA != null && parsedYearB != null) {
        return parsedYearB.compareTo(parsedYearA);
      }

      return yearA.compareTo(yearB);
    });

    return albums;
  }

  @override
  Future<List<AlbumDataMusicModel>> getAlbumAllSongsByID(
      int albumID,
      ) async {
    final albumData = await _remoteDataSource.getAlbumByID(albumID);

    return albumData.musics ?? [];
  }

  String _extractYearOrAlbum(String album) {
    final regExp = RegExp(r'\((\d{4})\)');
    final match = regExp.firstMatch(album);

    if (match != null) {
      return match.group(1)!;
    }

    return album;
  }
}
