import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ritim/Features/Play_Song_Page/Presentation/Bloc/loop_button_state_bloc/bloc.dart';
import 'package:ritim/Features/Play_Song_Page/Presentation/Bloc/loop_button_state_bloc/event.dart';
import 'package:ritim/Features/Play_Song_Page/Presentation/Bloc/loop_button_state_bloc/state.dart';
import 'package:ritim/Features/Play_Song_Page/Presentation/Bloc/song_control_bloc/audio_control_bloc.dart';

class LoopButton extends StatefulWidget {
  const LoopButton({super.key});

  @override
  State<LoopButton> createState() => _LoopButtonState();
}

class _LoopButtonState extends State<LoopButton> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoopButtonStateBloc, LoopButtonState>(
        builder: (context, state) {
      var loopStatus = state.loopButtonState;

      return IconButton(
          splashRadius: 24,
          onPressed: () {
            if (loopStatus) {
              BlocProvider.of<AudioControlBloc>(context)
                  .add(StopRepeatingEvent());
              BlocProvider.of<LoopButtonStateBloc>(context)
                  .add(SetLoopButtonStateEvent(loopButtonState: false));
            } else {
              BlocProvider.of<AudioControlBloc>(context).add(RepeatSongEvent());
              BlocProvider.of<LoopButtonStateBloc>(context)
                  .add(SetLoopButtonStateEvent(loopButtonState: true));
            }
          },
          icon: Icon(
              size: MediaQuery.of(context).size.height / 40,
              Icons.loop,
              color: loopStatus ? Colors.white : Colors.grey));
    });
  }
}
