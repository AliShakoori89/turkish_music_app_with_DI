import '../../Domain/entities/singer_entity.dart';
import '../models/singer_model.dart';

class SingerMapper {
  const SingerMapper._();

  static SingerEntity toEntity(SingerDataModel model) {
    return SingerEntity(
      id: model.id,
      name: model.name,
      imageSource: model.imageSource,
      isBest: model.isBest,
    );
  }
}
