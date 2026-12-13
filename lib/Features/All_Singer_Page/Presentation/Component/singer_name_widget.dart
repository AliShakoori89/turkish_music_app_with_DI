import 'package:flutter/material.dart';

class SingerNameWidget extends StatelessWidget {
  const SingerNameWidget({super.key, required this.singerName});
  final String singerName;

  @override
  Widget build(BuildContext context) {
    return Text(
      singerName,
      style: const TextStyle(fontSize: 15, color: Colors.white),
    );
  }
}
