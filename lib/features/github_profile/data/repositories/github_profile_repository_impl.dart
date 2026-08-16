import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/error/error_mapper.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/github_user.dart';
import '../../domain/repositories/github_profile_repository.dart';
import '../models/github_user_model.dart';

class GitHubProfileRepositoryImpl implements GitHubProfileRepository {
  GitHubProfileRepositoryImpl({required this.dioClient});

  final DioClient dioClient;

  @override
  Future<GitHubUser> getUser(String username) async {
    try {
      final response = await dioClient.get(
        ApiConstants.userPath(username.trim()),
      );
      final data = response.data;

      if (data is! Map) {
        throw const AppException(
          type: AppErrorType.unexpected,
          message: 'Invalid response from GitHub.',
        );
      }

      return GitHubUserModel.fromJson(
        Map<String, dynamic>.from(data),
      ).toEntity();
    } on AppException {
      rethrow;
    } on ApiException catch (error) {
      throw mapApiException(error);
    } catch (_) {
      throw const AppException(
        type: AppErrorType.unexpected,
        message: 'An unexpected error occurred.',
      );
    }
  }
}
