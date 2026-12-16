import 'package:daya_light/core/constants/api_constants.dart';
import 'package:daya_light/core/network/api_error_parser.dart';
import 'package:daya_light/core/network/dio_client.dart';
import 'package:daya_light/features/authentication/data/models/auth_models.dart';
import 'package:dio/dio.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  Future<LoginResponseModel> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _dioClient.dio.post<Map<String, dynamic>>(
        ApiConstants.login,
        data: {
          'username': username.trim(),
          'password': password,
        },
      );
      final data = response.data;
      if (data == null) {
        throw const FormatException('Empty login response');
      }
      return LoginResponseModel.fromJson(data);
    } catch (e) {
      throw ApiErrorParser.parse(e);
    }
  }

  Future<UserResponseModel> fetchMe() async {
    try {
      final response = await _dioClient.dio.get<Map<String, dynamic>>(
        ApiConstants.me,
      );
      final data = response.data;
      if (data == null) {
        throw const FormatException('Empty profile response');
      }
      return UserResponseModel.fromJson(data);
    } catch (e) {
      throw ApiErrorParser.parse(e);
    }
  }

  Future<bool> checkHealth({String? overrideBaseUrl}) async {
    try {
      final Dio dio = overrideBaseUrl != null
          ? DioClient.createProbeDio(overrideBaseUrl)
          : _dioClient.dio;
      final response = await dio.get<Map<String, dynamic>>(ApiConstants.health);
      final status = response.data?['status'];
      return status == 'UP';
    } catch (e) {
      throw ApiErrorParser.parse(e);
    }
  }
}
