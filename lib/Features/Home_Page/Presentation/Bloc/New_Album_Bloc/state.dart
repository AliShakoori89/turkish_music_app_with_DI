
import 'package:equatable/equatable.dart';
import 'package:ritim/Features/Home_Page/Domain/entities/new_album_entity.dart';

enum NewAlbumStatus { initial, success, error, loading }

extension MusicStatusX on NewAlbumStatus {
  bool get isInitial => this == NewAlbumStatus.initial;
  bool get isSuccess => this == NewAlbumStatus.success;
  bool get isError => this == NewAlbumStatus.error;
  bool get isLoading => this == NewAlbumStatus.loading;
}

class NewAlbumState extends Equatable {
  const NewAlbumState({
    required this.status,
    required this.newAlbum,
  });

  static NewAlbumState initial() => const NewAlbumState(
    status: NewAlbumStatus.initial,
    newAlbum: [],
  );

  final NewAlbumStatus status;
  final List<NewAlbumEntity> newAlbum;

  @override
  List<Object?> get props => [status, newAlbum];

  NewAlbumState copyWith({
    NewAlbumStatus? status,
    List<NewAlbumEntity>? newAlbum,
  }) {
    return NewAlbumState(
      status: status ?? this.status,
      newAlbum: newAlbum ?? this.newAlbum,
    );
  }
}
