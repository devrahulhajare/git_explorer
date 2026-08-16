import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/datasources/recent_searches_local_data_source.dart';

class RecentSearchesState extends Equatable {
  const RecentSearchesState({this.usernames = const []});

  final List<String> usernames;

  @override
  List<Object?> get props => [usernames];
}

class RecentSearchesCubit extends Cubit<RecentSearchesState> {
  RecentSearchesCubit({required this.dataSource})
    : super(const RecentSearchesState());

  final RecentSearchesLocalDataSource dataSource;

  Future<void> load() async {
    final usernames = await dataSource.getRecentSearches();
    emit(RecentSearchesState(usernames: usernames));
  }

  Future<void> addSearch(String username) async {
    await dataSource.addSearch(username);
    await load();
  }

  Future<void> clearRecentSearches() async {
    await dataSource.clearRecentSearches();
    emit(const RecentSearchesState());
  }
}
