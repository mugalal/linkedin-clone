import 'package:equatable/equatable.dart';

abstract class AllJobsEvent extends Equatable {
  const AllJobsEvent();

  @override
  List<Object?> get props => [];
}

class FetchAllJobs extends AllJobsEvent {
  final String token;

  const FetchAllJobs(this.token);

  @override
  List<Object?> get props => [token];
}

class ApplyFilters extends AllJobsEvent {
  final Map<String, String> filters;
  final String token;

  const ApplyFilters(this.filters, this.token);

  @override
  List<Object?> get props => [filters, token];
}

class ClearFilters extends AllJobsEvent {
  final String token;

  const ClearFilters(this.token);

  @override
  List<Object?> get props => [token];
}
