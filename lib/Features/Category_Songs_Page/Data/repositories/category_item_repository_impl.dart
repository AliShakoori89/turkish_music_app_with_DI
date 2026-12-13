import 'package:ritim/Features/Category_Songs_Page/Data/category_model.dart';
import 'package:ritim/Features/Category_Songs_Page/Data/dataSources/category_remote_data_source.dart';
import 'package:ritim/Features/Category_Songs_Page/Domain/repositories/category_item_repository.dart';

class CategoryItemRepositoryImpl implements CategoryItemRepository {
  final CategoryRemoteDataSource remoteDataSource;

  CategoryItemRepositoryImpl({
    required this.remoteDataSource,
  });

  @override
  Future<CategoryDataModel> getCategorySongs(int categoryID) {
    return remoteDataSource.getCategorySongs(categoryID);
  }
}
