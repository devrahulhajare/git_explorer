import 'package:equatable/equatable.dart';

class GitHubRepository extends Equatable {
  const GitHubRepository({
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

  @override
  List<Object?> get props => [
    id,
    name,
    fullName,
    description,
    stargazersCount,
    language,
    updatedAt,
    htmlUrl,
  ];
}
