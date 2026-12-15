part of 'request_list_bloc.dart';

sealed class RequestListEvent extends Equatable {
  const RequestListEvent();

  @override
  List<Object?> get props => <Object?>[];
}

final class LoadRequests extends RequestListEvent {
  const LoadRequests();
}

final class RefreshRequests extends RequestListEvent {
  const RefreshRequests();
}

final class SearchRequests extends RequestListEvent {
  const SearchRequests(this.query);

  final String query;

  @override
  List<Object?> get props => <Object?>[query];
}

final class FilterByStatus extends RequestListEvent {
  const FilterByStatus(this.status);

  final RequestStatus? status;

  @override
  List<Object?> get props => <Object?>[status];
}

final class FilterByType extends RequestListEvent {
  const FilterByType(this.type);

  final RequestType? type;

  @override
  List<Object?> get props => <Object?>[type];
}

final class ChangePage extends RequestListEvent {
  const ChangePage(this.page);

  final int page;

  @override
  List<Object?> get props => <Object?>[page];
}

final class ClearFilters extends RequestListEvent {
  const ClearFilters();
}
