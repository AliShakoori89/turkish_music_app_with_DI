import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Presentation/Component/recently_songs.dart';
import '../../../Core/Utils/widgets/custom_indicator.dart';
import '../../../Core/Utils/widgets/no_music_widget.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Presentation/Bloc/recently_play_song_bloc/bloc.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Presentation/Bloc/recently_play_song_bloc/event.dart';
import 'package:ritim/Features/Recently_Played_List_Page/Presentation/Bloc/recently_play_song_bloc/state.dart';

class RecentlyPlaylist extends StatefulWidget {
  const RecentlyPlaylist({super.key});

  @override
  State<RecentlyPlaylist> createState() => _RecentlyPlaylistState();
}

class _RecentlyPlaylistState extends State<RecentlyPlaylist> {

  @override
  void initState() {
    super.initState();

    context
        .read<RecentlyPlaySongBloc>()
        .add(GetAllPlayedSongsEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Container(
        margin: EdgeInsets.only(
          left: 10,
          right: 10,
          top: 10,
        ),
        child: BlocBuilder<RecentlyPlaySongBloc, RecentlyPlaySongState>(
          builder: (context, state) {
            if (state.status.isLoading) {
              return CustomIndicator();
            } else if (state.status.isSuccess) {
              return state.allRecentlySongs.isNotEmpty
                  ? RecentlySongs(
                      state: state,
                    )
                  : NoMusicWidget();
            } else if (state.status.isError) {
              return NoMusicWidget();
            }
            return NoMusicWidget();
          },
        ));
  }
}
