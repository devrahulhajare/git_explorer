import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/utils/bloc_transformers.dart';
import '../../domain/entities/github_repository.dart';
import '../../domain/repositories/github_repository.dart';

part 'repository_event.dart';
part 'repository_state.dart';

class RepositoryBloc extends Bloc<RepositoryEvent, RepositoryState> {
  RepositoryBloc({required this.repository})
    : super(const RepositoriesInitial()) {
    on<LoadRepositories>(_onLoadRepositories, transformer: restartable());
    on<SortRepositories>(_onSortRepositories);
  }

  final GitHubReposRepository repository;

  List<GitHubRepository> _originalRepositories = const [];
  RepositorySortType _sortType = RepositorySortType.stars;

  Future<void> _onLoadRepositories(
    LoadRepositories event,
    Emitter<RepositoryState> emit,
  ) async {
    final username = event.username.trim();
    if (username.isEmpty) {
      emit(const RepositoriesError('Please enter a GitHub username.'));
      return;
    }

    emit(const RepositoriesLoading());

    try {
      _originalRepositories = await repository.getRepositories(username);
      if (emit.isDone) return;
      emit(
        RepositoriesSuccess(
          _sorted(_originalRepositories, _sortType),
          _sortType,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone) return;
      emit(RepositoriesError(error.message, type: error.type));
    } catch (_) {
      if (emit.isDone) return;
      emit(const RepositoriesError('An unexpected error occurred.'));
    }
  }

  void _onSortRepositories(
    SortRepositories event,
    Emitter<RepositoryState> emit,
  ) {
    _sortType = event.sortType;

    if (state is! RepositoriesSuccess) {
      return;
    }

    emit(
      RepositoriesSuccess(_sorted(_originalRepositories, _sortType), _sortType),
    );
  }

  List<GitHubRepository> _sorted(
    List<GitHubRepository> repositories,
    RepositorySortType sortType,
  ) {
    final sorted = List<GitHubRepository>.from(repositories);
    switch (sortType) {
      case RepositorySortType.stars:
        sorted.sort((a, b) => b.stargazersCount.compareTo(a.stargazersCount));
      case RepositorySortType.recentlyUpdated:
        sorted.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    }
    return sorted;
  }
}
