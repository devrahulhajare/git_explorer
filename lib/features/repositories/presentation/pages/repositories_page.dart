import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/widgets/status_message.dart';
import '../../domain/repositories/github_repository.dart';
import '../bloc/repository_bloc.dart';
import '../widgets/repository_card.dart';

class RepositoriesPage extends StatelessWidget {
  const RepositoriesPage({super.key, required this.username});

  final String username;

  static Route<void> route(String username) {
    return MaterialPageRoute<void>(
      builder: (_) => RepositoriesPage(username: username),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          RepositoryBloc(repository: context.read<GitHubReposRepository>())
            ..add(LoadRepositories(username)),
      child: _RepositoriesView(username: username),
    );
  }
}

class _RepositoriesView extends StatelessWidget {
  const _RepositoriesView({required this.username});

  final String username;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width > 600 ? 32.0 : 16.0;

    return Scaffold(
      appBar: AppBar(title: const Text('Repositories')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                BlocBuilder<RepositoryBloc, RepositoryState>(
                  buildWhen: (previous, current) {
                    if (previous.runtimeType != current.runtimeType) {
                      return true;
                    }
                    if (previous is RepositoriesSuccess &&
                        current is RepositoriesSuccess) {
                      return previous.sortType != current.sortType;
                    }
                    return false;
                  },
                  builder: (context, state) {
                    if (state is! RepositoriesSuccess) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        8,
                        horizontalPadding,
                        8,
                      ),
                      child: _SortControl(sortType: state.sortType),
                    );
                  },
                ),
                Expanded(
                  child: BlocBuilder<RepositoryBloc, RepositoryState>(
                    builder: (context, state) {
                      return switch (state) {
                        RepositoriesInitial() || RepositoriesLoading() =>
                          const Center(child: CircularProgressIndicator()),
                        RepositoriesSuccess(:final repositories) =>
                          repositories.isEmpty
                              ? const _EmptyState()
                              : ListView.builder(
                                  padding: EdgeInsets.fromLTRB(
                                    horizontalPadding,
                                    8,
                                    horizontalPadding,
                                    16,
                                  ),
                                  itemCount: repositories.length,
                                  itemBuilder: (context, index) {
                                    final repository = repositories[index];
                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 12,
                                      ),
                                      child: RepositoryCard(
                                        key: ValueKey(repository.id),
                                        repository: repository,
                                      ),
                                    );
                                  },
                                ),
                        RepositoriesError() => _ErrorState(
                          error: state,
                          onRetry: () {
                            context.read<RepositoryBloc>().add(
                              LoadRepositories(username),
                            );
                          },
                        ),
                      };
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SortControl extends StatelessWidget {
  const _SortControl({required this.sortType});

  final RepositorySortType sortType;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<RepositorySortType>(
        showSelectedIcon: false,
        expandedInsets: EdgeInsets.zero,
        segments: const [
          ButtonSegment<RepositorySortType>(
            value: RepositorySortType.stars,
            label: Text('Stars'),
            icon: Icon(Icons.star_rounded),
            tooltip: 'Sort by stars',
          ),
          ButtonSegment<RepositorySortType>(
            value: RepositorySortType.recentlyUpdated,
            label: Text('Recently Updated'),
            icon: Icon(Icons.schedule_rounded),
            tooltip: 'Sort by recently updated',
          ),
        ],
        selected: {sortType},
        onSelectionChanged: (selected) {
          final sort = selected.firstOrNull;
          if (sort == null) return;
          context.read<RepositoryBloc>().add(SortRepositories(sort));
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return StatusMessage(
      icon: Icons.folder_off_outlined,
      iconColor: Theme.of(context).colorScheme.primary,
      title: 'No public repositories',
      message: 'This user has not published any public repositories yet.',
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.error, required this.onRetry});

  final RepositoriesError error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final (:icon, :title) = _presentationFor(error.type);

    return StatusMessage(
      icon: icon,
      iconColor: colorScheme.error,
      title: title,
      message: error.message,
      action: Tooltip(
        message: 'Retry loading repositories',
        child: FilledButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Retry'),
        ),
      ),
    );
  }

  ({IconData icon, String title}) _presentationFor(AppErrorType type) {
    return switch (type) {
      AppErrorType.userNotFound => (
        icon: Icons.person_off_outlined,
        title: 'User not found',
      ),
      AppErrorType.network || AppErrorType.timeout => (
        icon: Icons.wifi_off_rounded,
        title: 'Network error',
      ),
      AppErrorType.unexpected => (
        icon: Icons.error_outline_rounded,
        title: 'Unable to load repositories',
      ),
    };
  }
}
