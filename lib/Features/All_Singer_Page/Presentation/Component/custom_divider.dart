import 'package:flutter/material.dart';

class CustomDivider extends StatelessWidget {
  const CustomDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: MediaQuery.of(context).size.width / 8),
      child: SizedBox(
        width: MediaQuery.of(context).size.width / 2,
        child: const Divider(
          thickness: 0.2,
          color: Colors.grey,
        ),
      ),
    );
  }
}

