import 'package:equatable/equatable.dart';
import '../../../Data/models/album_model.dart';

enum AlbumStatus { initial, success, error, loading }

extension MusicStatusX on AlbumStatus {
  bool get isInitial => this == AlbumStatus.initial;
  bool get isSuccess => this == AlbumStatus.success;
  bool get isError => this == AlbumStatus.error;
  bool get isLoading => this == AlbumStatus.loading;
}

class AlbumState extends Equatable {
  const AlbumState({
    required this.status,
    required this.allAlbum,
    required this.singerAllAlbum,
    required this.albumLength,
    required this.albumAllSongs,
    this.searchStatus = AlbumStatus.initial,
  });

  static AlbumState initial() => AlbumState(
        status: AlbumStatus.initial,
        searchStatus: AlbumStatus.initial,
        allAlbum: const <AlbumDataModel>[],
        singerAllAlbum: const <AlbumDataModel>[],
        albumAllSongs: const <AlbumDataMusicModel>[],
        albumLength: 0,
      );

  final AlbumStatus status;

  // Search-specific state
  final AlbumStatus searchStatus;

  final List<AlbumDataModel> allAlbum;
  final List<AlbumDataModel> singerAllAlbum;
  final List<AlbumDataMusicModel> albumAllSongs;
  final int albumLength;

  @override
  List<Object?> get props => [
        status,
        searchStatus,
        allAlbum,
        singerAllAlbum,
        albumLength,
        albumAllSongs,
      ];

  AlbumState copyWith({
    AlbumStatus? status,
    AlbumStatus? searchStatus,
    List<AlbumDataModel>? allAlbum,
    List<AlbumDataModel>? singerAllAlbum,
    List<AlbumDataMusicModel>? albumAllSongs,
    int? albumLength,
  }) {
    return AlbumState(
      status: status ?? this.status,
      searchStatus: searchStatus ?? this.searchStatus,
      allAlbum: allAlbum ?? this.allAlbum,
      singerAllAlbum: singerAllAlbum ?? this.singerAllAlbum,
      albumLength: albumLength ?? this.albumLength,
      albumAllSongs: albumAllSongs ?? this.albumAllSongs,
    );
  }
}
