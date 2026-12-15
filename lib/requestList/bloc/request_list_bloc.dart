import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../common/bloc/base_bloc.dart';
import '../model/request_data.dart';
import '../service/request_service.dart';

part 'request_list_event.dart';
part 'request_list_state.dart';

class RequestListBloc extends BaseBloc<RequestListEvent, RequestListState> {
  RequestListBloc({final RequestService? service})
    : _service = service ?? RequestService(),
      super(const RequestsInitial()) {
    on<LoadRequests>(_onLoadRequests);
    on<RefreshRequests>(_onRefreshRequests);
    on<SearchRequests>(_onSearchRequests);
    on<FilterByStatus>(_onFilterByStatus);
    on<FilterByType>(_onFilterByType);
    on<ChangePage>(_onChangePage);
    on<ClearFilters>(_onClearFilters);
  }

  static const int _pageSize = 5;

  final RequestService _service;
  List<RequestData> _allRequests = <RequestData>[];
  String _search = '';
  RequestStatus? _statusFilter;
  RequestType? _typeFilter;
  int _currentPage = 1;

  Future<void> _onLoadRequests(
    final LoadRequests event,
    final Emitter<RequestListState> emit,
  ) async {
    _search = '';
    _statusFilter = null;
    _typeFilter = null;
    _currentPage = 1;
    await _loadRequests(emit);
  }

  Future<void> _onRefreshRequests(
    final RefreshRequests event,
    final Emitter<RequestListState> emit,
  ) async {
    await _loadRequests(emit);
  }

  void _onSearchRequests(
    final SearchRequests event,
    final Emitter<RequestListState> emit,
  ) {
    _search = event.query.trim();
    _currentPage = 1;
    _emitFilteredPage(emit);
  }

  void _onFilterByStatus(
    final FilterByStatus event,
    final Emitter<RequestListState> emit,
  ) {
    _statusFilter = event.status;
    _currentPage = 1;
    _emitFilteredPage(emit);
  }

  void _onFilterByType(
    final FilterByType event,
    final Emitter<RequestListState> emit,
  ) {
    _typeFilter = event.type;
    _currentPage = 1;
    _emitFilteredPage(emit);
  }

  void _onChangePage(
    final ChangePage event,
    final Emitter<RequestListState> emit,
  ) {
    _currentPage = event.page;
    _emitFilteredPage(emit);
  }

  void _onClearFilters(
    final ClearFilters event,
    final Emitter<RequestListState> emit,
  ) {
    _search = '';
    _statusFilter = null;
    _typeFilter = null;
    _currentPage = 1;
    _emitFilteredPage(emit);
  }

  Future<void> _loadRequests(final Emitter<RequestListState> emit) async {
    emit(const RequestsInProgress());

    try {
      _allRequests = await _service.fetchAll();
      _emitFilteredPage(emit);
    } on Object catch (error) {
      emit(RequestsError(mapError(error)));
    }
  }

  List<RequestData> _filteredRequests() {
    final String query = _search.toLowerCase();

    return _allRequests.where((final RequestData request) {
      final bool matchesSearch =
          query.isEmpty ||
          request.title.toLowerCase().contains(query) ||
          request.requester.toLowerCase().contains(query) ||
          request.department.toLowerCase().contains(query);
      final bool matchesStatus =
          _statusFilter == null || request.status == _statusFilter;
      final bool matchesType =
          _typeFilter == null || request.type == _typeFilter;

      return matchesSearch && matchesStatus && matchesType;
    }).toList();
  }

  void _emitFilteredPage(final Emitter<RequestListState> emit) {
    final List<RequestData> filtered = _filteredRequests();
    final int totalItems = filtered.length;

    if (totalItems == 0) {
      emit(
        RequestsEmpty(
          search: _search,
          statusFilter: _statusFilter,
          typeFilter: _typeFilter,
        ),
      );
      return;
    }

    final int totalPages = (totalItems / _pageSize).ceil();

    if (_currentPage < 1) {
      _currentPage = 1;
    } else if (_currentPage > totalPages) {
      _currentPage = totalPages;
    }

    final int start = (_currentPage - 1) * _pageSize;
    final int end =
        start + _pageSize > totalItems ? totalItems : start + _pageSize;
    final List<RequestData> visibleRequests = filtered.sublist(start, end);

    emit(
      RequestsSuccess(
        visibleRequests: visibleRequests,
        totalItems: totalItems,
        currentPage: _currentPage,
        totalPages: totalPages,
        search: _search,
        statusFilter: _statusFilter,
        typeFilter: _typeFilter,
      ),
    );
  }
}
