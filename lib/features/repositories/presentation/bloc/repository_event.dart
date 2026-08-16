part of 'repository_bloc.dart';

enum RepositorySortType { stars, recentlyUpdated }

sealed class RepositoryEvent extends Equatable {
  const RepositoryEvent();

  @override
  List<Object?> get props => [];
}

final class LoadRepositories extends RepositoryEvent {
  const LoadRepositories(this.username);

  final String username;

  @override
  List<Object?> get props => [username];
}

final class SortRepositories extends RepositoryEvent {
  const SortRepositories(this.sortType);

  final RepositorySortType sortType;

  @override
  List<Object?> get props => [sortType];
}
