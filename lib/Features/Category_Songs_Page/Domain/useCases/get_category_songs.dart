import 'package:ritim/Features/Category_Songs_Page/Data/category_model.dart';
import 'package:ritim/Features/Category_Songs_Page/Domain/repositories/category_item_repository.dart';

class GetCategorySongs {
  final CategoryItemRepository repository;

  GetCategorySongs(this.repository);

  Future<CategoryDataModel> call(int categoryID) {
    return repository.getCategorySongs(categoryID);
  }
}
