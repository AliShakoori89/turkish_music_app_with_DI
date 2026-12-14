import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shaky_animated_listview/widgets/animated_listview.dart';
import 'package:ritim/Features/Home_Page/Presentation/Component/Singer_Container/singer_shimmer_container.dart';

import '../../../../../Core/Utils/widgets/title.dart';
import '../../../../../Core/Utils/widgets/under_image_singer_and_song_name.dart';
import '../../../../Singer_Page/Domain/entities/singer_entity.dart';
import '../../../../Singer_Page/Presentation/Component/artist_shimmer_container.dart';
import '../../../../Singer_Page/Presentation/Bloc/singer_bloc/bloc.dart';
import '../../../../Singer_Page/Presentation/Bloc/singer_bloc/event.dart';
import '../../../../Singer_Page/Presentation/Bloc/singer_bloc/state.dart';
import '../../../../Singer_Page/Presentation/singer_page.dart';
import '../custom_error_text.dart';

class SingerContainer extends StatefulWidget {
  const SingerContainer({super.key});

  @override
  State<SingerContainer> createState() => _SingerContainerState();
}

class _SingerContainerState extends State<SingerContainer> {
  @override
  void initState() {
    super.initState();

    final singerBloc = BlocProvider.of<SingerBloc>(context);
    singerBloc.add(GetFamousSingerEvent());
    singerBloc.add(GetAllSingerEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SingerBloc, SingerState>(
      builder: (context, state) {
        List<SingerEntity> artistList = state.famousSinger;
        List<SingerEntity> allSinger = state.allSinger;
        Orientation orientation = MediaQuery.of(context).orientation;

        if (state.status.isLoading && artistList.isEmpty) {
          return SingerShimmerContainer();
        } else if (state.status.isSuccess ||
            (state.status.isLoading && artistList.isNotEmpty)) {
          return Column(
            children: [
              const SizedBox(height: 10),
              TitleText(
                title: "Singer",
                haveSeeAll: true,
                destination: SeeAllDestination.singers,
                allSinger: allSinger,
              ),
              const SizedBox(height: 10),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2, vertical: 10),
                height: orientation == Orientation.portrait ? 120 : 150,
                width: double.infinity,
                child: AnimatedListView(
                  duration: 100,
                  scrollDirection: Axis.horizontal,
                  cacheExtent: 1000,
                  children: List.generate(artistList.length, (index) {
                    return InkWell(
                      customBorder: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      onTap: () {
                        context.push(
                          "/${SingerPage.routeName}",
                          extra: artistList[index],
                        );
                      },
                      child: SizedBox(
                        width: orientation == Orientation.portrait ? 80 : 120,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 3,
                              child: CachedNetworkImage(
                                imageUrl: artistList[index].imageSource ?? "",
                                imageBuilder: (context, imageProvider) =>
                                    Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      width: 1,
                                      color: Colors.purple.withValues(
                                        alpha: 0.5,
                                      ),
                                      strokeAlign:
                                          BorderSide.strokeAlignOutside,
                                    ),
                                    shape: BoxShape.circle,
                                    image: DecorationImage(
                                      image: imageProvider,
                                      fit: BoxFit.fitWidth,
                                    ),
                                  ),
                                ),
                                placeholder: (context, url) =>
                                    ArtistShimmerContainer(
                                  shimmerLength: artistList.length,
                                ),
                                errorWidget: (context, url, error) =>
                                    Icon(Icons.error),
                              ),
                            ),
                            SizedBox(height: 10),
                            Expanded(
                              flex: 1,
                              child: UnderImageSingerAndSongName(
                                singerName:
                                    artistList[index].name ?? "Unknown",
                                isArtist: false,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          );
        } else if (state.status.isError) {
          return CustomErrorText();
        }

        return SingerShimmerContainer();
      },
    );
  }
}

