import 'package:flutter/material.dart';

class CustomErrorText extends StatelessWidget {
  const CustomErrorText({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'Can\'t load data. Please try again later !!!',
        style: TextStyle(color: Colors.grey),
      ),
    );
  }
}
