part of 'repository_bloc.dart';

sealed class RepositoryState extends Equatable {
  const RepositoryState();

  @override
  List<Object?> get props => [];
}

final class RepositoriesInitial extends RepositoryState {
  const RepositoriesInitial();
}

final class RepositoriesLoading extends RepositoryState {
  const RepositoriesLoading();
}

final class RepositoriesSuccess extends RepositoryState {
  const RepositoriesSuccess(this.repositories, this.sortType);

  final List<GitHubRepository> repositories;
  final RepositorySortType sortType;

  @override
  List<Object?> get props => [repositories, sortType];
}

final class RepositoriesError extends RepositoryState {
  const RepositoriesError(this.message, {this.type = AppErrorType.unexpected});

  final String message;
  final AppErrorType type;

  @override
  List<Object?> get props => [message, type];
}
