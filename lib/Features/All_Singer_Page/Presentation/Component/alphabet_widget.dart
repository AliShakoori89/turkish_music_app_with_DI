import 'package:flutter/material.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../../../Singer_Page/Domain/entities/singer_entity.dart';

class AlphabetWidget extends StatefulWidget {
  const AlphabetWidget({
    super.key,
    required this.itemScrollController,
    required this.allSinger,
  });

  final ItemScrollController itemScrollController;
  final List<SingerEntity> allSinger;

  @override
  State<AlphabetWidget> createState() => _AlphabetWidgetState();
}

class _AlphabetWidgetState extends State<AlphabetWidget> {
  final List<String> alphabets =
      List.generate(26, (index) => String.fromCharCode(index + 65));

  String selectedAlphabet = '';

  void setSearchIndex(String searchLetter) {
    final searchIndex = widget.allSinger.indexWhere(
      (element) => (element.name ?? '').toUpperCase().startsWith(searchLetter),
    );

    if (searchIndex >= 0 && widget.itemScrollController.isAttached) {
      widget.itemScrollController.jumpTo(index: searchIndex);
    }

    setState(() {
      selectedAlphabet = searchLetter;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: alphabets
              .map(
                (alphabet) => InkWell(
                  onTap: () => setSearchIndex(alphabet),
                  child: Text(
                    alphabet,
                    style: TextStyle(
                      fontSize: selectedAlphabet == alphabet ? 30 : 20,
                      color: selectedAlphabet == alphabet
                          ? Colors.purple
                          : Colors.white,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

