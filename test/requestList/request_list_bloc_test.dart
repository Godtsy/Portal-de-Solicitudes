import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:request_portal/common/app_exception.dart';
import 'package:request_portal/requestList/bloc/request_list_bloc.dart';
import 'package:request_portal/requestList/model/request_data.dart';
import 'package:request_portal/requestList/service/request_service.dart';

void main() {
  late MockRequestService service;
  late List<RequestData> requests;

  setUp(() {
    service = MockRequestService();
    requests = _buildRequests();
  });

  group('estado inicial', () {
    test('inicia en RequestsInitial', () async {
      final RequestListBloc bloc = RequestListBloc(service: service);

      expect(bloc.state, const RequestsInitial());

      await bloc.close();
    });
  });

  group('carga', () {
    blocTest<RequestListBloc, RequestListState>(
      'LoadRequests emite InProgress y la primera página',
      build: () {
        _stubFetchAll(service, requests);
        return RequestListBloc(service: service);
      },
      act: (final RequestListBloc bloc) async {
        await _addAndWait(bloc, const LoadRequests(), _isSuccess);
      },
      expect:
          () => <RequestListState>[
            const RequestsInProgress(),
            _success(
              visibleRequests: requests.take(5).toList(),
              totalItems: 7,
              currentPage: 1,
              totalPages: 2,
            ),
          ],
      verify: (final RequestListBloc bloc) {
        verify(() => service.fetchAll()).called(1);
        final RequestsSuccess state = bloc.state as RequestsSuccess;
        expect(state.hasNextPage, isTrue);
        expect(state.hasPreviousPage, isFalse);
      },
    );

    blocTest<RequestListBloc, RequestListState>(
      'LoadRequests con lista vacía emite RequestsEmpty sin filtros',
      build: () {
        _stubFetchAll(service, <RequestData>[]);
        return RequestListBloc(service: service);
      },
      act: (final RequestListBloc bloc) async {
        await _addAndWait(bloc, const LoadRequests(), _isEmpty);
      },
      expect:
          () => <RequestListState>[
            const RequestsInProgress(),
            const RequestsEmpty(
              search: '',
              statusFilter: null,
              typeFilter: null,
            ),
          ],
      verify: (final RequestListBloc bloc) {
        verify(() => service.fetchAll()).called(1);
        final RequestsEmpty state = bloc.state as RequestsEmpty;
        expect(state.hasFilters, isFalse);
      },
    );

    blocTest<RequestListBloc, RequestListState>(
      'LoadRequests traduce AppException a RequestsError',
      build: () {
        when(() => service.fetchAll()).thenThrow(
          const AppException(messageKey: 'error.service_unavailable'),
        );
        return RequestListBloc(service: service);
      },
      act: (final RequestListBloc bloc) async {
        await _addAndWait(bloc, const LoadRequests(), _isError);
      },
      expect:
          () => <RequestListState>[
            const RequestsInProgress(),
            const RequestsError('error.service_unavailable'),
          ],
      verify: (final RequestListBloc bloc) {
        verify(() => service.fetchAll()).called(1);
      },
    );

    blocTest<RequestListBloc, RequestListState>(
      'LoadRequests usa error.generic para errores inesperados',
      build: () {
        when(() => service.fetchAll()).thenThrow(Exception('boom'));
        return RequestListBloc(service: service);
      },
      act: (final RequestListBloc bloc) async {
        await _addAndWait(bloc, const LoadRequests(), _isError);
      },
      expect:
          () => <RequestListState>[
            const RequestsInProgress(),
            const RequestsError('error.generic'),
          ],
      verify: (final RequestListBloc bloc) {
        verify(() => service.fetchAll()).called(1);
      },
    );
  });

  group('búsqueda y filtros', () {
    blocTest<RequestListBloc, RequestListState>(
      'SearchRequests busca por título, departamento y solicitante',
      build: () {
        _stubFetchAll(service, requests);
        return RequestListBloc(service: service);
      },
      act: (final RequestListBloc bloc) async {
        await _addAndWait(bloc, const LoadRequests(), _isSuccess);
        await _addAndWait(bloc, const ChangePage(2), _isPageTwo);
        await _addAndWait(
          bloc,
          const SearchRequests('remoto'),
          (final RequestListState state) =>
              state is RequestsSuccess && state.search == 'remoto',
        );
        await _addAndWait(
          bloc,
          const SearchRequests('desarrollo'),
          (final RequestListState state) =>
              state is RequestsSuccess && state.search == 'desarrollo',
        );
        await _addAndWait(
          bloc,
          const SearchRequests('  ANA  '),
          (final RequestListState state) =>
              state is RequestsSuccess && state.search == 'ANA',
        );
      },
      expect:
          () => <RequestListState>[
            const RequestsInProgress(),
            _success(
              visibleRequests: requests.take(5).toList(),
              totalItems: 7,
              currentPage: 1,
              totalPages: 2,
            ),
            _success(
              visibleRequests: requests.sublist(5),
              totalItems: 7,
              currentPage: 2,
              totalPages: 2,
            ),
            _success(
              visibleRequests: <RequestData>[requests[0]],
              totalItems: 1,
              currentPage: 1,
              totalPages: 1,
              search: 'remoto',
            ),
            _success(
              visibleRequests: <RequestData>[requests[0], requests[4]],
              totalItems: 2,
              currentPage: 1,
              totalPages: 1,
              search: 'desarrollo',
            ),
            _success(
              visibleRequests: <RequestData>[requests[0]],
              totalItems: 1,
              currentPage: 1,
              totalPages: 1,
              search: 'ANA',
            ),
          ],
      verify: (final RequestListBloc bloc) {
        verify(() => service.fetchAll()).called(1);
      },
    );

    blocTest<RequestListBloc, RequestListState>(
      'SearchRequests sin coincidencias emite RequestsEmpty con filtros activos',
      build: () {
        _stubFetchAll(service, requests);
        return RequestListBloc(service: service);
      },
      act: (final RequestListBloc bloc) async {
        await _addAndWait(bloc, const LoadRequests(), _isSuccess);
        await _addAndWait(
          bloc,
          const SearchRequests('zzz'),
          (final RequestListState state) => state is RequestsEmpty,
        );
      },
      expect:
          () => <RequestListState>[
            const RequestsInProgress(),
            _success(
              visibleRequests: requests.take(5).toList(),
              totalItems: 7,
              currentPage: 1,
              totalPages: 2,
            ),
            const RequestsEmpty(
              search: 'zzz',
              statusFilter: null,
              typeFilter: null,
            ),
          ],
      verify: (final RequestListBloc bloc) {
        verify(() => service.fetchAll()).called(1);
        final RequestsEmpty state = bloc.state as RequestsEmpty;
        expect(state.hasFilters, isTrue);
      },
    );

    blocTest<RequestListBloc, RequestListState>(
      'FilterByStatus filtra y vuelve a la página 1',
      build: () {
        _stubFetchAll(service, requests);
        return RequestListBloc(service: service);
      },
      act: (final RequestListBloc bloc) async {
        await _addAndWait(bloc, const LoadRequests(), _isSuccess);
        await _addAndWait(bloc, const ChangePage(2), _isPageTwo);
        await _addAndWait(
          bloc,
          const FilterByStatus(RequestStatus.approved),
          (final RequestListState state) =>
              state is RequestsSuccess &&
              state.statusFilter == RequestStatus.approved,
        );
      },
      expect:
          () => <RequestListState>[
            const RequestsInProgress(),
            _success(
              visibleRequests: requests.take(5).toList(),
              totalItems: 7,
              currentPage: 1,
              totalPages: 2,
            ),
            _success(
              visibleRequests: requests.sublist(5),
              totalItems: 7,
              currentPage: 2,
              totalPages: 2,
            ),
            _success(
              visibleRequests: <RequestData>[requests[1], requests[4]],
              totalItems: 2,
              currentPage: 1,
              totalPages: 1,
              statusFilter: RequestStatus.approved,
            ),
          ],
      verify: (final RequestListBloc bloc) {
        verify(() => service.fetchAll()).called(1);
      },
    );

    blocTest<RequestListBloc, RequestListState>(
      'FilterByType filtra y vuelve a la página 1',
      build: () {
        _stubFetchAll(service, requests);
        return RequestListBloc(service: service);
      },
      act: (final RequestListBloc bloc) async {
        await _addAndWait(bloc, const LoadRequests(), _isSuccess);
        await _addAndWait(bloc, const ChangePage(2), _isPageTwo);
        await _addAndWait(
          bloc,
          const FilterByType(RequestType.trip),
          (final RequestListState state) =>
              state is RequestsSuccess && state.typeFilter == RequestType.trip,
        );
      },
      expect:
          () => <RequestListState>[
            const RequestsInProgress(),
            _success(
              visibleRequests: requests.take(5).toList(),
              totalItems: 7,
              currentPage: 1,
              totalPages: 2,
            ),
            _success(
              visibleRequests: requests.sublist(5),
              totalItems: 7,
              currentPage: 2,
              totalPages: 2,
            ),
            _success(
              visibleRequests: <RequestData>[requests[2], requests[5]],
              totalItems: 2,
              currentPage: 1,
              totalPages: 1,
              typeFilter: RequestType.trip,
            ),
          ],
      verify: (final RequestListBloc bloc) {
        verify(() => service.fetchAll()).called(1);
      },
    );

    blocTest<RequestListBloc, RequestListState>(
      'ClearFilters limpia búsqueda, filtros y vuelve a la página 1',
      build: () {
        _stubFetchAll(service, requests);
        return RequestListBloc(service: service);
      },
      act: (final RequestListBloc bloc) async {
        await _addAndWait(bloc, const LoadRequests(), _isSuccess);
        await _addAndWait(
          bloc,
          const SearchRequests('viaje'),
          (final RequestListState state) =>
              state is RequestsSuccess && state.search == 'viaje',
        );
        await _addAndWait(
          bloc,
          const FilterByStatus(RequestStatus.approved),
          (final RequestListState state) => state is RequestsEmpty,
        );
        await _addAndWait(
          bloc,
          const ClearFilters(),
          (final RequestListState state) =>
              state is RequestsSuccess &&
              state.totalItems == 7 &&
              state.search.isEmpty &&
              state.statusFilter == null &&
              state.typeFilter == null,
        );
      },
      expect:
          () => <RequestListState>[
            const RequestsInProgress(),
            _success(
              visibleRequests: requests.take(5).toList(),
              totalItems: 7,
              currentPage: 1,
              totalPages: 2,
            ),
            _success(
              visibleRequests: <RequestData>[requests[2], requests[5]],
              totalItems: 2,
              currentPage: 1,
              totalPages: 1,
              search: 'viaje',
            ),
            const RequestsEmpty(
              search: 'viaje',
              statusFilter: RequestStatus.approved,
              typeFilter: null,
            ),
            _success(
              visibleRequests: requests.take(5).toList(),
              totalItems: 7,
              currentPage: 1,
              totalPages: 2,
            ),
          ],
      verify: (final RequestListBloc bloc) {
        verify(() => service.fetchAll()).called(1);
      },
    );

    blocTest<RequestListBloc, RequestListState>(
      'LoadRequests reinicia búsqueda, filtros y página',
      build: () {
        _stubFetchAll(service, requests);
        return RequestListBloc(service: service);
      },
      act: (final RequestListBloc bloc) async {
        await _addAndWait(bloc, const LoadRequests(), _isSuccess);
        await _addAndWait(
          bloc,
          const SearchRequests('viaje'),
          (final RequestListState state) =>
              state is RequestsSuccess && state.search == 'viaje',
        );
        await _addAndWait(
          bloc,
          const FilterByStatus(RequestStatus.rejected),
          (final RequestListState state) =>
              state is RequestsSuccess &&
              state.statusFilter == RequestStatus.rejected,
        );
        await _addAndWait(bloc, const LoadRequests(), _isSuccess);
      },
      expect:
          () => <RequestListState>[
            const RequestsInProgress(),
            _success(
              visibleRequests: requests.take(5).toList(),
              totalItems: 7,
              currentPage: 1,
              totalPages: 2,
            ),
            _success(
              visibleRequests: <RequestData>[requests[2], requests[5]],
              totalItems: 2,
              currentPage: 1,
              totalPages: 1,
              search: 'viaje',
            ),
            _success(
              visibleRequests: <RequestData>[requests[2], requests[5]],
              totalItems: 2,
              currentPage: 1,
              totalPages: 1,
              search: 'viaje',
              statusFilter: RequestStatus.rejected,
            ),
            const RequestsInProgress(),
            _success(
              visibleRequests: requests.take(5).toList(),
              totalItems: 7,
              currentPage: 1,
              totalPages: 2,
            ),
          ],
      verify: (final RequestListBloc bloc) {
        verify(() => service.fetchAll()).called(2);
      },
    );
  });

  group('paginación', () {
    blocTest<RequestListBloc, RequestListState>(
      'ChangePage cambia de página y ajusta páginas fuera de rango',
      build: () {
        _stubFetchAll(service, requests);
        return RequestListBloc(service: service);
      },
      act: (final RequestListBloc bloc) async {
        await _addAndWait(bloc, const LoadRequests(), _isSuccess);
        final RequestListState pageTwoState = await _addAndWait(
          bloc,
          const ChangePage(99),
          _isPageTwo,
        );
        final RequestsSuccess pageTwo = pageTwoState as RequestsSuccess;
        expect(pageTwo.hasNextPage, isFalse);
        expect(pageTwo.hasPreviousPage, isTrue);
        await _addAndWait(
          bloc,
          const ChangePage(0),
          (final RequestListState state) =>
              state is RequestsSuccess && state.currentPage == 1,
        );
      },
      expect:
          () => <RequestListState>[
            const RequestsInProgress(),
            _success(
              visibleRequests: requests.take(5).toList(),
              totalItems: 7,
              currentPage: 1,
              totalPages: 2,
            ),
            _success(
              visibleRequests: requests.sublist(5),
              totalItems: 7,
              currentPage: 2,
              totalPages: 2,
            ),
            _success(
              visibleRequests: requests.take(5).toList(),
              totalItems: 7,
              currentPage: 1,
              totalPages: 2,
            ),
          ],
      verify: (final RequestListBloc bloc) {
        verify(() => service.fetchAll()).called(1);
      },
    );
  });

  group('refresco', () {
    blocTest<RequestListBloc, RequestListState>(
      'RefreshRequests conserva filtros y vuelve a llamar al service',
      build: () {
        int calls = 0;
        when(() => service.fetchAll()).thenAnswer((
          final Invocation invocation,
        ) async {
          calls++;
          return calls == 1
              ? List<RequestData>.of(requests)
              : List<RequestData>.of(requests.take(2));
        });
        return RequestListBloc(service: service);
      },
      act: (final RequestListBloc bloc) async {
        await _addAndWait(bloc, const LoadRequests(), _isSuccess);
        await _addAndWait(
          bloc,
          const FilterByStatus(RequestStatus.pending),
          (final RequestListState state) =>
              state is RequestsSuccess &&
              state.statusFilter == RequestStatus.pending,
        );
        await _addAndWait(
          bloc,
          const RefreshRequests(),
          (final RequestListState state) =>
              state is RequestsSuccess &&
              state.totalItems == 1 &&
              state.statusFilter == RequestStatus.pending,
        );
      },
      expect:
          () => <RequestListState>[
            const RequestsInProgress(),
            _success(
              visibleRequests: requests.take(5).toList(),
              totalItems: 7,
              currentPage: 1,
              totalPages: 2,
            ),
            _success(
              visibleRequests: <RequestData>[
                requests[0],
                requests[3],
                requests[6],
              ],
              totalItems: 3,
              currentPage: 1,
              totalPages: 1,
              statusFilter: RequestStatus.pending,
            ),
            const RequestsInProgress(),
            _success(
              visibleRequests: <RequestData>[requests[0]],
              totalItems: 1,
              currentPage: 1,
              totalPages: 1,
              statusFilter: RequestStatus.pending,
            ),
          ],
      verify: (final RequestListBloc bloc) {
        verify(() => service.fetchAll()).called(2);
      },
    );

    blocTest<RequestListBloc, RequestListState>(
      'RefreshRequests ajusta la página si la cantidad de resultados baja',
      build: () {
        int calls = 0;
        when(() => service.fetchAll()).thenAnswer((
          final Invocation invocation,
        ) async {
          calls++;
          return calls == 1
              ? List<RequestData>.of(requests)
              : List<RequestData>.of(requests.take(2));
        });
        return RequestListBloc(service: service);
      },
      act: (final RequestListBloc bloc) async {
        await _addAndWait(bloc, const LoadRequests(), _isSuccess);
        await _addAndWait(bloc, const ChangePage(2), _isPageTwo);
        await _addAndWait(
          bloc,
          const RefreshRequests(),
          (final RequestListState state) =>
              state is RequestsSuccess &&
              state.totalItems == 2 &&
              state.currentPage == 1,
        );
      },
      expect:
          () => <RequestListState>[
            const RequestsInProgress(),
            _success(
              visibleRequests: requests.take(5).toList(),
              totalItems: 7,
              currentPage: 1,
              totalPages: 2,
            ),
            _success(
              visibleRequests: requests.sublist(5),
              totalItems: 7,
              currentPage: 2,
              totalPages: 2,
            ),
            const RequestsInProgress(),
            _success(
              visibleRequests: <RequestData>[requests[0], requests[1]],
              totalItems: 2,
              currentPage: 1,
              totalPages: 1,
            ),
          ],
      verify: (final RequestListBloc bloc) {
        verify(() => service.fetchAll()).called(2);
        final RequestsSuccess state = bloc.state as RequestsSuccess;
        expect(state.hasNextPage, isFalse);
        expect(state.hasPreviousPage, isFalse);
      },
    );
  });
}

class MockRequestService extends Mock implements RequestService {}

void _stubFetchAll(
  final MockRequestService service,
  final List<RequestData> requests,
) {
  when(() => service.fetchAll()).thenAnswer(
    (final Invocation invocation) async => List<RequestData>.of(requests),
  );
}

Future<RequestListState> _addAndWait(
  final RequestListBloc bloc,
  final RequestListEvent event,
  final bool Function(RequestListState state) predicate,
) async {
  final Future<RequestListState> nextState = bloc.stream.firstWhere(predicate);
  bloc.add(event);
  return nextState;
}

bool _isSuccess(final RequestListState state) => state is RequestsSuccess;

bool _isPageTwo(final RequestListState state) =>
    state is RequestsSuccess && state.currentPage == 2;

bool _isEmpty(final RequestListState state) => state is RequestsEmpty;

bool _isError(final RequestListState state) => state is RequestsError;

RequestsSuccess _success({
  required final List<RequestData> visibleRequests,
  required final int totalItems,
  required final int currentPage,
  required final int totalPages,
  final String search = '',
  final RequestStatus? statusFilter,
  final RequestType? typeFilter,
}) {
  return RequestsSuccess(
    visibleRequests: visibleRequests,
    totalItems: totalItems,
    currentPage: currentPage,
    totalPages: totalPages,
    search: search,
    statusFilter: statusFilter,
    typeFilter: typeFilter,
  );
}

List<RequestData> _buildRequests() {
  return <RequestData>[
    RequestData(
      id: 'req-001',
      title: 'Teletrabajo remoto',
      type: RequestType.homeOffice,
      requester: 'Ana Torres',
      department: 'Desarrollo',
      startDate: DateTime.utc(2026, 1, 12),
      endDate: DateTime.utc(2026, 1, 16),
      status: RequestStatus.pending,
      createdAt: DateTime.utc(2026, 1, 5),
    ),
    RequestData(
      id: 'req-002',
      title: 'Permiso por boda',
      type: RequestType.leave,
      requester: 'Luis Ramírez',
      department: 'Finanzas',
      startDate: DateTime.utc(2026, 1, 19),
      endDate: DateTime.utc(2026, 1, 23),
      status: RequestStatus.approved,
      createdAt: DateTime.utc(2026, 1, 8),
    ),
    RequestData(
      id: 'req-003',
      title: 'Viaje a cliente',
      type: RequestType.trip,
      requester: 'Carla Méndez',
      department: 'Marketing',
      startDate: DateTime.utc(2026, 2, 2),
      endDate: DateTime.utc(2026, 2, 6),
      status: RequestStatus.rejected,
      createdAt: DateTime.utc(2026, 1, 15),
    ),
    RequestData(
      id: 'req-004',
      title: 'Teletrabajo ocasional',
      type: RequestType.homeOffice,
      requester: 'Diego Salas',
      department: 'Soporte',
      startDate: DateTime.utc(2026, 2, 9),
      endDate: DateTime.utc(2026, 2, 13),
      status: RequestStatus.pending,
      createdAt: DateTime.utc(2026, 1, 22),
    ),
    RequestData(
      id: 'req-005',
      title: 'Permiso por examen',
      type: RequestType.leave,
      requester: 'Elena Vargas',
      department: 'Desarrollo',
      startDate: DateTime.utc(2026, 2, 16),
      endDate: DateTime.utc(2026, 2, 20),
      status: RequestStatus.approved,
      createdAt: DateTime.utc(2026, 1, 29),
    ),
    RequestData(
      id: 'req-006',
      title: 'Viaje técnico',
      type: RequestType.trip,
      requester: 'Fernando Rojas',
      department: 'Legal',
      startDate: DateTime.utc(2026, 3, 2),
      endDate: DateTime.utc(2026, 3, 6),
      status: RequestStatus.rejected,
      createdAt: DateTime.utc(2026, 2, 10),
    ),
    RequestData(
      id: 'req-007',
      title: 'Teletrabajo internacional',
      type: RequestType.homeOffice,
      requester: 'Gabriela Núñez',
      department: 'Operaciones',
      startDate: DateTime.utc(2026, 3, 9),
      endDate: DateTime.utc(2026, 3, 13),
      status: RequestStatus.pending,
      createdAt: DateTime.utc(2026, 2, 17),
    ),
  ];
}
