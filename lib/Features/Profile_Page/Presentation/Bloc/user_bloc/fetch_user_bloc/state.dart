
import 'package:equatable/equatable.dart';
import '../../../../../Authentication_Page/Domain/entities/user.dart';

enum FetchUserStatus {
  initial,
  success,
  error,
  loading,
  logoutFailed,
}

extension FetchUserStatusX on FetchUserStatus {
  bool get isInitial => this == FetchUserStatus.initial;
  bool get isSuccess => this == FetchUserStatus.success;
  bool get isError => this == FetchUserStatus.error;
  bool get isLoading => this == FetchUserStatus.loading;
}

class FetchUserState extends Equatable {
  const FetchUserState({
    required this.status,
    required this.user,
    required this.isExit,
  });

  static FetchUserState initial() => const FetchUserState(
    status: FetchUserStatus.initial,
    user: User(),
    isExit: false,
  );

  final FetchUserStatus status;
  final User user;
  final bool isExit;

  @override
  List<Object?> get props => [status, user, isExit];

  FetchUserState copyWith({
    FetchUserStatus? status,
    User? user,
    bool? isExit,
  }) {
    return FetchUserState(
      status: status ?? this.status,
      user: user ?? this.user,
      isExit: isExit ?? this.isExit,
    );
  }
}
