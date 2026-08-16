import 'package:equatable/equatable.dart';

class GitHubUser extends Equatable {
  const GitHubUser({
    required this.login,
    required this.id,
    required this.avatarUrl,
    this.name,
    this.bio,
    required this.followers,
    required this.following,
    required this.publicRepos,
  });

  final String login;
  final int id;
  final String avatarUrl;
  final String? name;
  final String? bio;
  final int followers;
  final int following;
  final int publicRepos;

  @override
  List<Object?> get props => [
    login,
    id,
    avatarUrl,
    name,
    bio,
    followers,
    following,
    publicRepos,
  ];
}
