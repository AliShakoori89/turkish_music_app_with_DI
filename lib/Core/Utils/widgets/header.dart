import 'package:flutter/material.dart';

class AppHeader extends StatelessWidget {
  const AppHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(5),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.white.withAlpha(1)),
            ),
            child: Image.asset(
              "assets/logo/tMusic.png",
              width: 32,
              height: 32,
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Welcome to",
                style: TextStyle(
                  color: Colors.white.withAlpha(5),
                  fontSize: 12,
                  letterSpacing: 1,
                ),
              ),
              const Text(
                "Ritim",
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: "Dancing Script",
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      color: Color(0xffb188ef),
                      blurRadius: 15,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            onPressed: () {},
            icon: Icon(
              Icons.notifications_none_rounded,
              color: Colors.white.withAlpha(7),
            ),
          ),
        ],
      ),
    );
  }
}
