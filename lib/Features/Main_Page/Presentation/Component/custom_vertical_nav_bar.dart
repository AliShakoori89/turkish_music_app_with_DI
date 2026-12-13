import 'dart:ui';
import 'package:flutter/material.dart';

class CustomVerticalNavBar extends StatefulWidget {
  final int currentRoute;
  final Function(int) onItemSelected;

  const CustomVerticalNavBar({
    super.key,
    required this.currentRoute,
    required this.onItemSelected,
  });

  @override
  State<CustomVerticalNavBar> createState() => _CustomVerticalNavBarState();
}

class _CustomVerticalNavBarState extends State<CustomVerticalNavBar>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _controller;
  late Animation<double> _expandAnimation;

  final List<Map<String, dynamic>> _items = [
    {'icon': Icons.home_rounded, 'label': 'Home'},
    {'icon': Icons.person_rounded, 'label': 'Profile'},
    {'icon': Icons.library_music_rounded, 'label': 'Library'},
    {'icon': Icons.search_rounded, 'label': 'Search'},
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _expandAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
      reverseCurve: Curves.fastOutSlowIn,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleMenu() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 70,
      height: 300,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // بخش پس‌زمینه که به سمت بالا باز می‌شود
          AnimatedBuilder(
            animation: _expandAnimation,
            builder: (context, child) {
              return Positioned(
                bottom: 0,
                child: Container(
                  width: 60,
                  height: 60 + (_expandAnimation.value * 250),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.15),
                        width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                      child: Container(),
                    ),
                  ),
                ),
              );
            },
          ),

          // آیکون‌ها در ستون عمودی
          Padding(
            padding: const EdgeInsets.only(bottom: 0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (_isExpanded)
                  ...List.generate(_items.length, (index) {
                    return Expanded(
                      child: ScaleTransition(
                        scale: _expandAnimation,
                        child: IconButton(
                          icon: Icon(
                            _items[index]['icon'],
                            color: widget.currentRoute == index
                                ? const Color(0xffb188ef)
                                : Colors.white70,
                            size: 26,
                          ),
                          onPressed: () {
                            widget.onItemSelected(index);
                            _toggleMenu();
                          },
                        ),
                      ),
                    );
                  }),

                // دکمه اصلی (آیکون صفحه فعلی)
                GestureDetector(
                  onTap: _toggleMenu,
                  child: Container(
                    width: 60,
                    height: 60,
                    alignment: Alignment.center,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (child, anim) => RotationTransition(
                        turns: anim,
                        child: FadeTransition(opacity: anim, child: child),
                      ),
                      child: Icon(
                        _isExpanded
                            ? Icons.close_rounded
                            : _items[widget.currentRoute]['icon'],
                        key: ValueKey(_isExpanded),
                        color: const Color(0xffb188ef),
                        size: 30,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
