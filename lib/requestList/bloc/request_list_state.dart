part of 'request_list_bloc.dart';

sealed class RequestListState extends BaseState {
  const RequestListState();
}

final class RequestsInitial extends RequestListState {
  const RequestsInitial();
}

final class RequestsInProgress extends RequestListState {
  const RequestsInProgress();
}

final class RequestsSuccess extends RequestListState {
  const RequestsSuccess({
    required this.visibleRequests,
    required this.totalItems,
    required this.currentPage,
    required this.totalPages,
    required this.search,
    required this.statusFilter,
    required this.typeFilter,
  });

  final List<RequestData> visibleRequests;
  final int totalItems;
  final int currentPage;
  final int totalPages;
  final String search;
  final RequestStatus? statusFilter;
  final RequestType? typeFilter;

  bool get hasPreviousPage => currentPage > 1;

  bool get hasNextPage => currentPage < totalPages;

  @override
  List<Object?> get props => <Object?>[
    visibleRequests,
    totalItems,
    currentPage,
    totalPages,
    search,
    statusFilter,
    typeFilter,
  ];
}

final class RequestsEmpty extends RequestListState {
  const RequestsEmpty({
    required this.search,
    required this.statusFilter,
    required this.typeFilter,
  });

  final String search;
  final RequestStatus? statusFilter;
  final RequestType? typeFilter;

  bool get hasFilters =>
      search.isNotEmpty || statusFilter != null || typeFilter != null;

  @override
  List<Object?> get props => <Object?>[search, statusFilter, typeFilter];
}

final class RequestsError extends RequestListState {
  const RequestsError(this.messageKey);

  final String messageKey;

  @override
  List<Object?> get props => <Object?>[messageKey];
}
