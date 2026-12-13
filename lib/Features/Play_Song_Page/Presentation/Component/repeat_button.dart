import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../Bloc/song_control_bloc/audio_control_bloc.dart';

class RepeatButton extends StatefulWidget {
  const RepeatButton({super.key});

  @override
  State<RepeatButton> createState() => _RepeatButtonState();
}

class _RepeatButtonState extends State<RepeatButton> {
  bool repeat = false;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      splashRadius: 24,
      onPressed: () {
        setState(() {
          repeat = !repeat;
        });
        if (repeat) {
          BlocProvider.of<AudioControlBloc>(context).add(RepeatSongEvent());
        } else {
          BlocProvider.of<AudioControlBloc>(context).add(StopRepeatingEvent());
        }
      },
      icon: repeat
          ? Icon(
              size: MediaQuery.of(context).size.height / 40,
              Icons.repeat,
              color: Colors.white,
            )
          : Icon(Icons.repeat,
              size: MediaQuery.of(context).size.height / 40,
              color: Colors.grey),
    );
  }
}
