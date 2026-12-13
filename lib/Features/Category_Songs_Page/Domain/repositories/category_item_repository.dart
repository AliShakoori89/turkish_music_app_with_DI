import 'package:ritim/Features/Category_Songs_Page/Data/category_model.dart';

abstract class CategoryItemRepository {
  Future<CategoryDataModel> getCategorySongs(int categoryID);
}
