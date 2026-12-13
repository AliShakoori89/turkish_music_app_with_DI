import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:ritim/Features/All_Singer_Page/Presentation/Component/alphabet_widget.dart';
import 'package:ritim/Features/All_Singer_Page/Presentation/Component/custom_divider.dart';
import 'package:ritim/Features/All_Singer_Page/Presentation/Component/singer_name_widget.dart';
import '../../Singer_Page/Domain/entities/singer_entity.dart';
import '../../Singer_Page/Presentation/singer_page.dart';
import 'Component/singers_image_widget.dart';

class AllSingerPage extends StatefulWidget {
  static String routeName = "AllSingerPage";

  const AllSingerPage({super.key});

  @override
  State<AllSingerPage> createState() => _AllSingerPageState();
}

class _AllSingerPageState extends State<AllSingerPage> {
  final ItemScrollController _itemScrollController = ItemScrollController();
  final ItemPositionsListener _itemPositionsListener =
      ItemPositionsListener.create();

  @override
  Widget build(BuildContext context) {
    final extra = GoRouterState.of(context).extra;

    final List<SingerEntity> allSinger = extra is List<SingerEntity>
        ? List<SingerEntity>.of(extra)
        : <SingerEntity>[];

    allSinger.sort(
      (a, b) =>
          (a.name ?? '').toUpperCase().compareTo((b.name ?? '').toUpperCase()),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Singer'),
        centerTitle: true,
      ),
      body: allSinger.isEmpty
          ? const Center(
              child: Text('No singers found'),
            )
          : Stack(
              children: [
                Container(
                  margin: const EdgeInsets.all(20),
                  child: ScrollablePositionedList.builder(
                      itemScrollController: _itemScrollController,
                      itemPositionsListener: _itemPositionsListener,
                      itemCount: allSinger.length,
                      minCacheExtent: 2000,
                      itemBuilder: (context, index) => GestureDetector(
                            onTap: () {
                              context.push(
                                  "/${SingerPage.routeName}", // The path defined in GoRouter
                                  extra: allSinger[index]);
                            },
                            child: Padding(
                              padding: const EdgeInsets.only(top: 15, bottom: 15),
                              child: Container(
                                width: double.infinity,
                                height: MediaQuery.of(context).size.width / 7.5,
                                color: Colors.black,
                                child: Column(
                                  children: [
                                    Expanded(
                                      flex: 10,
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          SingersImageWidget(
                                            imgFileSource:
                                                allSinger[index].imageSource ??
                                                    "",
                                          ),
                                          const SizedBox(
                                            width: 15,
                                          ),
                                          SingerNameWidget(
                                              singerName:
                                                  allSinger[index].name ??
                                                      "Unknown"),
                                        ],
                                      ),
                                    ),
                                    const Expanded(flex: 1, child: CustomDivider())
                                  ],
                                ),
                              ),
                            ),
                          )),
                ),
                AlphabetWidget(
                  itemScrollController: _itemScrollController,
                  allSinger: allSinger,
                )
              ],
            ),
    );
  }
}


