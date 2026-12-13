import 'package:ritim/Features/Category_Songs_Page/Data/category_model.dart';
import 'package:ritim/Features/Category_Songs_Page/Data/dataSources/category_remote_data_source.dart';
import 'package:ritim/Features/Category_Songs_Page/Domain/repositories/category_repository.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryRemoteDataSource remoteDataSource;

  CategoryRepositoryImpl({
    required this.remoteDataSource,
  });

  @override
  Future<List<CategoryDataModel>> getAllCategory() {
    return remoteDataSource.getAllCategories();
  }
}
