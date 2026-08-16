import '../../../../core/utils/json_readers.dart';
import '../../domain/entities/github_user.dart';

class GitHubUserModel {
  const GitHubUserModel({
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

  factory GitHubUserModel.fromJson(Map<String, dynamic> json) {
    return GitHubUserModel(
      login: JsonReaders.string(json['login']),
      id: JsonReaders.integer(json['id']),
      avatarUrl: JsonReaders.string(json['avatar_url']),
      name: JsonReaders.nullableString(json['name']),
      bio: JsonReaders.nullableString(json['bio']),
      followers: JsonReaders.integer(json['followers']),
      following: JsonReaders.integer(json['following']),
      publicRepos: JsonReaders.integer(json['public_repos']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'login': login,
      'id': id,
      'avatar_url': avatarUrl,
      'name': name,
      'bio': bio,
      'followers': followers,
      'following': following,
      'public_repos': publicRepos,
    };
  }

  GitHubUser toEntity() {
    return GitHubUser(
      login: login,
      id: id,
      avatarUrl: avatarUrl,
      name: name,
      bio: bio,
      followers: followers,
      following: following,
      publicRepos: publicRepos,
    );
  }
}
