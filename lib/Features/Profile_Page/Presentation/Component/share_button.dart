
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../Core/Utils/widgets/custom_card.dart';

class ShareButton extends StatelessWidget {
  const ShareButton({
    super.key,
    this.sharePlus,
  });

  final SharePlus? sharePlus;

  Future<void> _shareApp() async {
    await (sharePlus ?? SharePlus.instance).share(
      ShareParams(
        text: 'Discover Ritim, a Turkish music app! 🎵',
        subject: 'Ritim - Turkish Music',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _shareApp,
      child: const CustomCard(
        title: 'Share',
        customIcon: Icons.share,
        customColor: Colors.grey,
      ),
    );
  }
}
