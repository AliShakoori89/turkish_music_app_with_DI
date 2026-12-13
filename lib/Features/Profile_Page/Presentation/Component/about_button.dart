
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../../Core/Utils/widgets/custom_divider.dart';

class AboutButton extends StatelessWidget {
  const AboutButton({
    super.key,
    this.versionProvider,
  });

  final Future<String> Function()? versionProvider;

  Future<String> _getAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    return packageInfo.version;
  }

  void _showAboutDialog(BuildContext context) {
    final versionFuture =
        versionProvider?.call() ?? _getAppVersion();

    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('About Ritim'),
          content: FutureBuilder<String>(
            future: versionFuture,
            builder: (context, snapshot) {
              String versionText;

              if (snapshot.connectionState == ConnectionState.waiting) {
                versionText = 'Loading...';
              } else if (snapshot.hasError) {
                versionText = 'Unavailable';
              } else {
                versionText = snapshot.data ?? 'Unknown';
              }

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _AboutInfoRow(
                    label: 'App version',
                    value: versionText,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Developed by',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const _AboutInfoRow(
                    label: 'Developer',
                    value: 'A. Shakoori',
                  ),
                  const _AboutInfoRow(
                    label: 'Developer',
                    value: 'P. Pourhakim',
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _showAboutDialog(context),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Padding(
                padding: const EdgeInsets.only(
                  top: 10,
                  left: 10,
                  right: 8,
                  bottom: 10,
                ),
                child: Row(
                  children: [
                    Image.asset(
                      'assets/custom_icons/about.png',
                      width: 20,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 10),
                    const Text('About'),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 20,
              ),
            ],
          ),
          const CustomDivider(dividerColor: Colors.grey),
        ],
      ),
    );
  }
}

class _AboutInfoRow extends StatelessWidget {
  const _AboutInfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
