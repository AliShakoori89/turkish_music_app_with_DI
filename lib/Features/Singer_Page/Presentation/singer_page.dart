import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ritim/Core/Utils/widgets/dynamic_background.dart';
import 'package:ritim/Features/Singer_Page/Presentation/Component/Landscape_Mode/landscape_mode.dart';
import 'package:ritim/Features/Singer_Page/Presentation/Component/Portrait_Mode/portrait_mode.dart';
import '../../../Core/Utils/widgets/custom_indicator.dart';
import '../Domain/entities/singer_entity.dart';
import 'Bloc/album_bloc/bloc.dart';
import 'Bloc/album_bloc/event.dart';
import 'Bloc/album_bloc/state.dart';

class SingerPage extends StatefulWidget {
  static String routeName = "SingerPage";
  final SingerEntity artistDetail;

  const SingerPage({super.key, required this.artistDetail});

  @override
  State<SingerPage> createState() => _SingerPageState();
}

class _SingerPageState extends State<SingerPage> {
  @override
  void initState() {
    super.initState();

    // Accessing context in initState using a post-frame callback
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final artistDetail = widget.artistDetail;
      BlocProvider.of<AlbumBloc>(context)
          .add(ResetAlbumStateEvent()); // Reset state on navigation.
      BlocProvider.of<AlbumBloc>(context)
          .add(GetSingerAllAlbumEvent(id: artistDetail.id!));
    });
  }

  @override
  Widget build(BuildContext context) {
    final artistDetail = widget.artistDetail;

    Orientation orientation = MediaQuery.of(context).orientation;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        context.pop();
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: DynamicBackground(child:
            BlocBuilder<AlbumBloc, AlbumState>(builder: (context, state) {
          var singerAllAlbum = state.singerAllAlbum;

          if (state.status.isLoading) {
            return CustomIndicator();
          } else if (state.status.isSuccess) {
            return orientation == Orientation.portrait
                ? PortraitMode(
                    artistDetail: artistDetail,
                    singerAllAlbum: singerAllAlbum,
                    state: state,
                    orientation: orientation,
                  )
                : LandscapeMode(
                    artistDetail: artistDetail,
                    singerAllAlbum: singerAllAlbum,
                  );
          } else if (state.status.isError) {
            return Center(
              child: Text(
                'Can\'t load data. Please try again later !!!',
                style: TextStyle(color: Colors.grey),
              ),
            );
          } else {
            return Center(
              child: Text(
                'Can\'t load data. Please try again later !!!',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }
        })),
      ),
    );
  }
}

