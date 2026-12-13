class RegisterModel {
  final bool? success;
  final String? message;
  final dynamic data;
  final int? lastPage;

  RegisterModel({
    this.success,
    this.message,
    this.data,
    this.lastPage,
  });

  factory RegisterModel.fromJson(Map<String, dynamic> json) {
    return RegisterModel(
      success: json['success'] is bool
          ? json['success']
          : json['success']?.toString().toLowerCase() == 'true',
      message: json['message']?.toString(),
      data: json['data'],
      lastPage: json['lastPage'] is int
          ? json['lastPage']
          : int.tryParse(json['lastPage']?.toString() ?? '0'),
    );
  }
}
