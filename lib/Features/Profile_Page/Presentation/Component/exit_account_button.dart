
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_exit_app/flutter_exit_app.dart';

import '../../../../Core/Utils/widgets/custom_card.dart';
import '../Bloc/user_bloc/fetch_user_bloc/bloc.dart';
import '../Bloc/user_bloc/fetch_user_bloc/event.dart';
import '../Bloc/user_bloc/fetch_user_bloc/state.dart';

class ExitAccountButton extends StatelessWidget {
  const ExitAccountButton({super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {

        final fetchUserBloc = context.read<FetchUserBloc>();

        showDialog(
          context: context,
          builder: (dialogContext) {
            return BlocListener<FetchUserBloc, FetchUserState>(
              bloc: fetchUserBloc,
              listenWhen: (previous, current) {
                return current.status == FetchUserStatus.logoutFailed ||
                    (current.status == FetchUserStatus.success &&
                        current.isExit);
              },
              listener: (dialogContext, state) {
                Navigator.of(dialogContext).pop();

                if (state.status == FetchUserStatus.success &&
                    state.isExit) {
                  FlutterExitApp.exitApp();
                  return;
                }

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Logout failed. Please try again.',
                    ),
                  ),
                );
              },
              child: BlocBuilder<FetchUserBloc, FetchUserState>(
                bloc: fetchUserBloc,
                builder: (context, state) {
                  debugPrint('ExitAccountButton builder status: ${state.status}');
                  final isLoading =
                      state.status == FetchUserStatus.loading;

                  return AlertDialog(
                    title: const Text(
                      'Exit',
                      style: TextStyle(color: Colors.white),
                    ),
                    titleTextStyle: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                      fontSize: 20,
                    ),
                    actionsOverflowButtonSpacing: 20,
                    content: isLoading
                        ? const Row(
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: Icon(
                            Icons.hourglass_empty,
                            size: 20,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text('Logging out...'),
                      ],
                    )
                        : const Text('Are you sure?'),
                    actions: [
                      ElevatedButton(
                        onPressed: isLoading
                            ? null
                            : () {
                          fetchUserBloc.add(ExitAccountEvent());
                        },
                        child: const Text('Yes'),
                      ),
                      ElevatedButton(
                        onPressed: isLoading
                            ? null
                            : () {
                          Navigator.of(dialogContext).pop();
                        },
                        child: const Text('No'),
                      ),
                    ],
                  );
                },
              ),
            );
          },
        );
      },
      child: const CustomCard(
        title: 'Exit Account',
        customIcon: Icons.person_off_outlined,
        customColor: Colors.grey,
      ),
    );
  }
}
