abstract class SingerEvent {
  List<Object> get props => [];
}

class GetFamousSingerEvent extends SingerEvent {}

class GetAllSingerEvent extends SingerEvent {}

class GetAllSingerNameEvent extends SingerEvent {}
