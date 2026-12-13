import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../Singer_Page/Presentation/Bloc/album_bloc/bloc.dart';
import '../../../Singer_Page/Presentation/Bloc/album_bloc/event.dart';
import '../../../Song_Page/Presentation/Bloc/song_bloc/bloc.dart';
import '../../../Song_Page/Presentation/Bloc/song_bloc/event.dart';
import 'debouncer.dart';

class SearchTextField extends StatelessWidget {
  const SearchTextField(
      {super.key,
      required this.songCharController,
      required this.searchFocus,
      required this.debouncer});

  final TextEditingController songCharController;
  final FocusNode searchFocus;
  final Debouncer debouncer;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
      height: 45,
      child: TextField(
        controller: songCharController,
        focusNode: searchFocus,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.black,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.black, width: 0.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.purple, width: 1),
          ),
          hintText: "Search for Items",
          prefixIcon: const Icon(Icons.search, color: Colors.white),
        ),
        onChanged: (val) {
          if (val.trim().isNotEmpty) {
            debouncer.run(() {
              BlocProvider.of<SongBloc>(context)
                  .add(FetchAllSongsEvent(char: val));
              BlocProvider.of<AlbumBloc>(context)
                  .add(GetAllAlbumEvent(char: val));
            });
          }
        },
      ),
    );
  }
}
