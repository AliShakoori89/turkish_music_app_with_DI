import 'package:equatable/equatable.dart';

enum LoopButtonStatus { initial, success, error, loading }

extension LoopButtonStatusX on LoopButtonStatus {
  bool get isInitial => this == LoopButtonStatus.initial;
  bool get isSuccess => this == LoopButtonStatus.success;
  bool get isError => this == LoopButtonStatus.error;
  bool get isLoading => this == LoopButtonStatus.loading;
}

class LoopButtonState extends Equatable {
  const LoopButtonState({
    required this.status,
    required this.loopButtonState,
  });

  static LoopButtonState initial() => const LoopButtonState(
        status: LoopButtonStatus.initial,
        loopButtonState: false,
      );

  final LoopButtonStatus status;
  final bool loopButtonState;

  @override
  // TODO: implement props
  List<Object?> get props => [status, loopButtonState];

  LoopButtonState copyWith({LoopButtonStatus? status, bool? loopButtonState}) {
    return LoopButtonState(
        status: status ?? this.status,
        loopButtonState: loopButtonState ?? this.loopButtonState);
  }
}
