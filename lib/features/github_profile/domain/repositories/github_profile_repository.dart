import '../entities/github_user.dart';

abstract class GitHubProfileRepository {
  Future<GitHubUser> getUser(String username);
}
