import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../Bloc/play_button_state_bloc/bloc.dart';
import '../Bloc/play_button_state_bloc/event.dart';
import '../Bloc/play_button_state_bloc/state.dart';
import '../Bloc/song_control_bloc/audio_control_bloc.dart';

class PlayButton extends StatefulWidget {
  const PlayButton({super.key});

  @override
  State<PlayButton> createState() => _PlayButtonState();
}

class _PlayButtonState extends State<PlayButton> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlayButtonStateBloc, PlayButtonState>(
        builder: (context, state) {
      Orientation orientation = MediaQuery.of(context).orientation;

      var playStatus = state.playButtonState;

      return IconButton(
          padding: const EdgeInsets.all(1),
          onPressed: () {
            if (playStatus) {
              BlocProvider.of<AudioControlBloc>(context).add(PauseSongEvent());
              BlocProvider.of<PlayButtonStateBloc>(context)
                  .add(SetPlayButtonStateEvent(playButtonState: false));
            } else {
              BlocProvider.of<AudioControlBloc>(context).add(ResumeSongEvent());
              BlocProvider.of<PlayButtonStateBloc>(context)
                  .add(SetPlayButtonStateEvent(playButtonState: true));
            }
          },
          icon: Container(
              padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 5),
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
              child: playStatus
                  ? Icon(Icons.pause,
                      color: Colors.white,
                      size: orientation == Orientation.portrait
                          ? MediaQuery.of(context).size.height / 25
                          : MediaQuery.of(context).size.height / 15)
                  : Icon(Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: orientation == Orientation.portrait
                          ? MediaQuery.of(context).size.height / 25
                          : MediaQuery.of(context).size.height / 15)));
    });
  }
}
