import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../Playlist_Page/Presentation/Bloc/play_list_bloc/bloc.dart';
import 'package:ritim/Features/Singer_Page/Data/models/album_model.dart';
import '../Bloc/play_button_state_bloc/bloc.dart';
import '../Bloc/play_button_state_bloc/event.dart';
import '../Bloc/song_control_bloc/audio_control_bloc.dart';

class PreviousButton extends StatelessWidget {
  const PreviousButton({
    super.key,
    required this.albumSongs,
    required this.songID,
    required this.singerName,
  });

  final List<AlbumDataMusicModel> albumSongs;
  final int songID;
  final String singerName;

  @override
  Widget build(BuildContext context) {
    Orientation orientation = MediaQuery.of(context).orientation;

    return IconButton(
        onPressed: () {
          context.read<AudioControlBloc>().add(PlayPreviousSongEvent(
              currentAlbum: albumSongs,
              singerName: singerName,
              playlistBloc: context.read<PlaylistBloc>(),
              playButtonStateBloc: context.read<PlayButtonStateBloc>()));

          context
              .read<PlayButtonStateBloc>()
              .add(SetPlayButtonStateEvent(playButtonState: true));
        },
        icon: Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    offset: Offset(
                      1.0,
                      1.0,
                    ),
                    blurRadius: 10.0,
                    spreadRadius: 7.0,
                  ),
                  BoxShadow(
                      color: Colors.white.withValues(alpha: 0.2),
                      spreadRadius: 0),
                ]),
            child: Icon(
              size: orientation == Orientation.portrait
                  ? MediaQuery.of(context).size.height / 40
                  : MediaQuery.of(context).size.height / 20,
              Icons.skip_previous_rounded,
              color: Colors.white,
            )));
  }
}
