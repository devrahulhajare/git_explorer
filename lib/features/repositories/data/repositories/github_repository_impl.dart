import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/error/error_mapper.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/github_repository.dart';
import '../../domain/repositories/github_repository.dart';
import '../models/github_repository_model.dart';

class GitHubRepositoryImpl implements GitHubReposRepository {
  GitHubRepositoryImpl({required this.dioClient});

  final DioClient dioClient;

  @override
  Future<List<GitHubRepository>> getRepositories(String username) async {
    try {
      final response = await dioClient.get(
        ApiConstants.userReposPath(username.trim()),
      );
      final data = response.data;

      if (data is! List) {
        throw const AppException(
          type: AppErrorType.unexpected,
          message: 'Invalid response from GitHub.',
        );
      }

      return [
        for (final item in data)
          if (item is Map)
            GitHubRepositoryModel.fromJson(
              Map<String, dynamic>.from(item),
            ).toEntity(),
      ];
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
