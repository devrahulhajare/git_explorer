import '../../../../core/utils/json_readers.dart';
import '../../domain/entities/github_repository.dart';

class GitHubRepositoryModel {
  const GitHubRepositoryModel({
    required this.id,
    required this.name,
    required this.fullName,
    this.description,
    required this.stargazersCount,
    this.language,
    required this.updatedAt,
    required this.htmlUrl,
  });

  final int id;
  final String name;
  final String fullName;
  final String? description;
  final int stargazersCount;
  final String? language;
  final DateTime updatedAt;
  final String htmlUrl;

  factory GitHubRepositoryModel.fromJson(Map<String, dynamic> json) {
    return GitHubRepositoryModel(
      id: JsonReaders.integer(json['id']),
      name: JsonReaders.string(json['name']),
      fullName: JsonReaders.string(json['full_name']),
      description: JsonReaders.nullableString(json['description']),
      stargazersCount: JsonReaders.integer(json['stargazers_count']),
      language: JsonReaders.nullableString(json['language']),
      updatedAt: JsonReaders.dateTime(json['updated_at']),
      htmlUrl: JsonReaders.string(json['html_url']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'full_name': fullName,
      'description': description,
      'stargazers_count': stargazersCount,
      'language': language,
      'updated_at': updatedAt.toUtc().toIso8601String(),
      'html_url': htmlUrl,
    };
  }

  GitHubRepository toEntity() {
    return GitHubRepository(
      id: id,
      name: name,
      fullName: fullName,
      description: description,
      stargazersCount: stargazersCount,
      language: language,
      updatedAt: updatedAt,
      htmlUrl: htmlUrl,
    );
  }
}
