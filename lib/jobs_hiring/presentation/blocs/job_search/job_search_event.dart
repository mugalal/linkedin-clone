import 'package:equatable/equatable.dart';

abstract class JobSearchEvent extends Equatable {
  const JobSearchEvent();

  @override
  List<Object?> get props => [];
}

class SearchJobs extends JobSearchEvent {
  final String query;
  final String token;

  const SearchJobs(this.query, this.token);

  @override
  List<Object?> get props => [query];
}
