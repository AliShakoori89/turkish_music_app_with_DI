import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../Playlist_Page/Presentation/Bloc/play_list_bloc/bloc.dart';
import '../../../Playlist_Page/Presentation/Bloc/play_list_bloc/event.dart';
import '../../../Playlist_Page/Presentation/Bloc/play_list_bloc/state.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton(
      {super.key, required this.controller, required this.songID});

  final AnimationController controller;
  final int songID;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlaylistBloc, PlaylistState>(
      builder: (context, state) {
        return IconButton(
          icon: Icon(
            state.isFavorite ? Icons.favorite : Icons.favorite_border,
            color: Colors.red,
          ),
          onPressed: () {
            if (state.isFavorite) {
              context
                  .read<PlaylistBloc>()
                  .add(RemoveMusicFromPlaylistEvent(songID: songID));
            } else {
              context
                  .read<PlaylistBloc>()
                  .add(AddMusicToPlaylistEvent(songID: songID));
            }
          },
        );
      },
    );
  }
}
