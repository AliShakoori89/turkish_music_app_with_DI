abstract class LoopButtonEvent {
  List<Object> get props => [];
}

class SetLoopButtonStateEvent extends LoopButtonEvent {
  final bool loopButtonState;

  SetLoopButtonStateEvent({required this.loopButtonState});

  @override
  List<Object> get props => [loopButtonState];
}

class GetLoopButtonStateEvent extends LoopButtonEvent {}
