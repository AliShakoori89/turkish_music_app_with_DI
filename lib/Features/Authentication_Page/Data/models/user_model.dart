
import '../../Domain/entities/user.dart';

class UserModel {
  Data? data;
  bool? success;
  String? message;
  int? lastPage;

  UserModel({
    this.data,
    this.success,
    this.message,
    this.lastPage,
  });

  UserModel.fromJson(Map<String, dynamic> json) {
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
    success = json['success'];
    message = json['message'];
    lastPage = json['lastPage'];
  }

  factory UserModel.fromEntity(User user) {
    return UserModel(
      data: Data(
        id: user.id,
        email: user.email,
        isAdmin: user.isAdmin,
        creationDate: user.creationDate,
      ),
      success: true,
    );
  }

  User toEntity() {
    return User(
      id: data?.id,
      email: data?.email,
      isAdmin: data?.isAdmin,
      creationDate: data?.creationDate,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = <String, dynamic>{};

    if (data != null) {
      json['data'] = data!.toJson();
    }

    json['success'] = success;
    json['message'] = message;
    json['lastPage'] = lastPage;

    return json;
  }
}

class Data {
  int? id;
  String? email;
  bool? isAdmin;
  String? creationDate;

  Data({
    this.id,
    this.email,
    this.isAdmin,
    this.creationDate,
  });

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    email = json['email'];
    isAdmin = json['isAdmin'];
    creationDate = json['creationDate'];
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'isAdmin': isAdmin,
      'creationDate': creationDate,
    };
  }
}
