import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sleek_circular_slider/sleek_circular_slider.dart';
import '../Bloc/play_button_state_bloc/bloc.dart';
import '../Bloc/play_button_state_bloc/state.dart';
import 'playing_page_image_shimmer.dart';
import '../../../../Core/Utils/widgets/no_image.dart';
import '../Bloc/song_control_bloc/audio_control_bloc.dart';

class Progressbar extends StatefulWidget {
  const Progressbar(
      {super.key,
      required this.minute,
      required this.second,
      required this.songImage});

  final String minute;
  final String second;
  final String songImage;

  @override
  State<Progressbar> createState() => _ProgressbarState();
}

class _ProgressbarState extends State<Progressbar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    // Create an animation controller
    _controller = AnimationController(
      vsync: this, // vsync is set to this for performance reasons
      duration: Duration(seconds: 20), // Set the duration of the animation
    );

    // Repeat the animation indefinitely
    if (context.read<PlayButtonStateBloc>().state.playButtonState) {
      _controller.repeat();
    }
  }

  void _handleRotation(bool isPlaying) {
    if (isPlaying) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else {
      if (_controller.isAnimating) {
        _controller.stop();
      }
    }
  }

  @override
  void dispose() {
    // Dispose of the animation controller when the widget is disposed
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Orientation orientation = MediaQuery.of(context).orientation;

    return Column(
      children: [
        Expanded(
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: double.infinity,
                height: 450,
                child: StreamBuilder<Duration>(
                  stream:
                      BlocProvider.of<AudioControlBloc>(context).positionStream,
                  builder: (context, snapshot) {
                    final currentSeconds =
                        snapshot.data?.inSeconds.toDouble() ?? 0;
                    final totalSeconds = double.tryParse(widget.minute)! * 60 +
                        double.tryParse(widget.second)!;

                    return SleekCircularSlider(
                      appearance: CircularSliderAppearance(
                        customWidths: CustomSliderWidths(progressBarWidth: 10),
                      ),
                      min: 0,
                      max: totalSeconds > 0 ? totalSeconds : 1,
                      initialValue: currentSeconds.clamp(
                          0, totalSeconds > 0 ? totalSeconds : 1),
                      onChange: (val) {
                        BlocProvider.of<AudioControlBloc>(context)
                            .seekTo(Duration(seconds: val.toInt()));
                      },
                      innerWidget: (_) => const SizedBox.shrink(),
                    );
                  },
                ),
              ),
              // بخش تصویر چرخشی فوق‌العاده بهینه بدون ری‌بیلد کردن عکس
              RepaintBoundary(
                child: Padding(
                  padding: const EdgeInsets.all(45),
                  child: BlocListener<PlayButtonStateBloc, PlayButtonState>(
                    listener: (context, state) {
                      _handleRotation(state.playButtonState);
                    },
                    // استفاده از AnimatedBuilder و پارامتر child برای جلوگیری از ری‌بیلد ویجت عکس
                    child: AnimatedBuilder(
                      animation: _controller,
                      child: CachedNetworkImage(
                        imageUrl: widget.songImage,
                        imageBuilder: (context, imageProvider) => Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.5),
                                blurRadius: 20,
                                spreadRadius: 5,
                              )
                            ],
                            image: DecorationImage(
                                image: imageProvider, fit: BoxFit.cover),
                          ),
                        ),
                        placeholder: (context, url) =>
                            PlayingPageImageShimmer(),
                        errorWidget: (context, url, error) => NoImage(),
                      ),
                      builder: (context, cachedImageChild) {
                        return Transform.rotate(
                          angle: _controller.value *
                              2.0 *
                              3.141592653589793, // تبدیل مقدار انیمیشن به رادیان
                          child:
                              cachedImageChild, // عکسی که در بالا ساخته شده اینجا فقط می‌چرخد و دوباره رندر نمی‌شود
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        // بخش نمایش زمان
        Container(
          height: 30,
          margin: const EdgeInsets.symmetric(horizontal: 10),
          child: StreamBuilder<Duration>(
            stream: BlocProvider.of<AudioControlBloc>(context).positionStream,
            builder: (context, snapshot) {
              final duration = snapshot.data ?? Duration.zero;
              final currentMin = duration.inMinutes.toString().padLeft(2, "0");
              final currentSec =
                  (duration.inSeconds % 60).toString().padLeft(2, "0");

              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "$currentMin:$currentSec",
                    style: TextStyle(
                      fontSize: orientation == Orientation.portrait
                          ? MediaQuery.of(context).size.height / 60
                          : MediaQuery.of(context).size.height / 50,
                    ),
                  ),
                  Text(
                    "${widget.minute.padLeft(2, '0')}:${widget.second.padLeft(2, '0')}",
                    style: TextStyle(
                      fontSize: orientation == Orientation.portrait
                          ? MediaQuery.of(context).size.height / 60
                          : MediaQuery.of(context).size.height / 50,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
