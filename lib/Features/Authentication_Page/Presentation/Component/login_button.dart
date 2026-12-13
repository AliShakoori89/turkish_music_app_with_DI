import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:otp_timer_button/otp_timer_button.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../../Main_Page/Presentation/main_page.dart';
import '../Bloc/login_user_bloc/bloc.dart';
import '../Bloc/login_user_bloc/event.dart';
import '../Bloc/login_user_bloc/state.dart';

class LoginButton extends StatefulWidget {
  const LoginButton({
    super.key,
    required this.buttonTitle,
    required this.width,
    required this.emailFormKey,
    required this.emailController,
    required this.state,
    required this.controller,
  });

  final String buttonTitle;
  final double width;
  final GlobalKey<FormState> emailFormKey;
  final TextEditingController emailController;
  final int state;
  final OtpTimerButtonController controller;

  @override
  State<LoginButton> createState() => _LoginButtonState();
}

class _LoginButtonState extends State<LoginButton> {
  bool _isLoading = false;
  String message = '';
  int _timerSeconds = 0;
  Timer? _timer;

  void _startTimer() {
    _timer?.cancel();
    setState(() {
      _timerSeconds = 30;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_timerSeconds > 0) {
          _timerSeconds--;
        } else {
          _timer?.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _handleFirstStepSuccess(BuildContext context) {
    Fluttertoast.showToast(
      msg: 'Sent code to your email successfully.',
      backgroundColor: const Color(0xFF00B01E),
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A).withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xffb188ef).withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.mark_email_read_outlined,
                        color: Color(0xffb188ef), size: 32),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Verification',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close, color: Colors.white70),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "We've sent a 6-digit code to your email. Please enter it below to continue.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 14, color: Colors.white60, height: 1.5),
                  ),
                  const SizedBox(height: 32),
                  BlocListener<LoginUserBloc, LoginUserState>(
                    listener: (context, state) {
                      if (state.status.isLoading) return;

                      setState(() {
                        _isLoading = false;
                      });

                      if (state.status.isSuccess &&
                          state.secondRegisterStatus) {
                        Fluttertoast.showToast(
                          msg: "Authentication Success... Welcome.",
                          backgroundColor: const Color(0xFF00B01E),
                        );
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (_) => MainPage()),
                        );
                      } else if (state.status.isSuccess &&
                          !state.secondRegisterStatus) {
                        Fluttertoast.showToast(
                          msg: "Verification code is not correct.",
                          backgroundColor: const Color(0xFFC20808),
                        );
                      } else if (state.status.isError) {
                        Fluttertoast.showToast(
                          msg: "Something went wrong.",
                          backgroundColor: const Color(0xFFC20808),
                        );
                      }
                    },
                    child: PinCodeTextField(
                      appContext: context,
                      length: 6,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      autoFocus: true,
                      textStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                      ),
                      pinTheme: PinTheme(
                        shape: PinCodeFieldShape.box,
                        borderRadius: BorderRadius.circular(12),
                        fieldHeight: 50,
                        fieldWidth: 42,
                        activeColor: const Color(0xffb188ef),
                        selectedColor: Colors.white,
                        inactiveColor: Colors.white24,
                        activeFillColor: Colors.white.withValues(alpha: 0.1),
                        selectedFillColor: Colors.white.withValues(alpha: 0.15),
                        inactiveFillColor: Colors.white.withValues(alpha: 0.05),
                      ),
                      cursorColor: const Color(0xffb188ef),
                      animationType: AnimationType.scale,
                      animationDuration: const Duration(milliseconds: 300),
                      enableActiveFill: true,
                      onCompleted: (code) {
                        context.read<LoginUserBloc>().add(
                              SecondLoginEvent(
                                email: widget.emailController.text,
                                verificationToken: code,
                              ),
                            );
                        setState(() {
                          _isLoading = true;
                        });
                      },
                      onChanged: (_) {},
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Didn't receive the code? ",
                        style: TextStyle(color: Colors.white54, fontSize: 13),
                      ),
                      OtpTimerButton(
                        controller: widget.controller,
                        onPressed: () {
                          widget.controller.startTimer();
                          _startTimer();
                          context.read<LoginUserBloc>().add(
                                FirstLoginEvent(
                                    email: widget.emailController.text),
                              );
                        },
                        text: const Text(
                          'Resend',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        duration: 30,
                        backgroundColor: Colors.transparent,
                        textColor: const Color(0xffb188ef),
                        buttonType: ButtonType.text_button,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LoginUserBloc, LoginUserState>(
      listener: (context, state) {
        if (state.status.isLoading) {
          setState(() {
            _isLoading = true;
          });
        } else if (state.status.isSuccess) {
          setState(() {
            _isLoading = false;
          });

          if (state.firstLoginStatus) {
            _startTimer();
            _handleFirstStepSuccess(context);
          } else {
            if (state.firstLoginMessage
                .contains('رکورد با مشخصات وارد شده یافت نشد')) {
              message = 'No user found with this email.';
            }

            Fluttertoast.showToast(
              msg: message,
              backgroundColor: const Color(0xFFC20808),
            );
          }
        } else if (state.status.isError) {
          setState(() {
            _isLoading = false;
          });

          Fluttertoast.showToast(
            msg: state.firstLoginMessage,
            backgroundColor: const Color(0xFFC20808),
          );
        }
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaY: 15, sigmaX: 15),
          child: InkWell(
            onTap: _isLoading || _timerSeconds > 0
                ? null
                : () {
                    if (widget.emailFormKey.currentState!.validate()) {
                      context.read<LoginUserBloc>().add(
                            FirstLoginEvent(email: widget.emailController.text),
                          );
                      setState(() {
                        _isLoading = true;
                      });
                    }
                  },
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            child: Container(
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _timerSeconds > 0
                        ? 'Wait $_timerSeconds s'
                        : widget.buttonTitle,
                    style: TextStyle(
                      color: _timerSeconds > 0
                          ? Colors.white38
                          : Colors.white.withAlpha(200),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  if (_isLoading) ...[
                    const SizedBox(width: 10),
                    LoadingAnimationWidget.staggeredDotsWave(
                      color: Colors.white,
                      size: 16,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
