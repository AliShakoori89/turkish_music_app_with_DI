import 'package:equatable/equatable.dart';

enum UserStatus { initial, success, error, loading }

extension UserStatusX on UserStatus {
  bool get isInitial => this == UserStatus.initial;
  bool get isSuccess => this == UserStatus.success;
  bool get isError => this == UserStatus.error;
  bool get isLoading => this == UserStatus.loading;
}

class LoginUserState extends Equatable {
  const LoginUserState(
      {required this.status,
      required this.userExist,
      required this.firstLoginStatus,
      required this.secondRegisterStatus,
      required this.firstLoginMessage});

  static LoginUserState initial() => LoginUserState(
        status: UserStatus.initial,
        userExist: '',
        firstLoginStatus: false,
        firstLoginMessage: '',
        secondRegisterStatus: false,
      );

  final UserStatus status;
  final String userExist;
  final bool firstLoginStatus;
  final String firstLoginMessage;
  final bool secondRegisterStatus;

  @override
  // TODO: implement props
  List<Object?> get props => [
        status,
        userExist,
        firstLoginStatus,
        firstLoginMessage,
        secondRegisterStatus,
      ];

  LoginUserState copyWith(
      {UserStatus? status,
      String? userExist,
      bool? firstLoginStatus,
      bool? secondRegisterStatus,
      String? firstLoginMessage}) {
    return LoginUserState(
        status: status ?? this.status,
        userExist: userExist ?? this.userExist,
        firstLoginStatus: firstLoginStatus ?? this.firstLoginStatus,
        secondRegisterStatus: secondRegisterStatus ?? this.secondRegisterStatus,
        firstLoginMessage: firstLoginMessage ?? this.firstLoginMessage);
  }
}
