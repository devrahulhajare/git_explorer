import '../entities/github_repository.dart';

abstract class GitHubReposRepository {
  Future<List<GitHubRepository>> getRepositories(String username);
}
