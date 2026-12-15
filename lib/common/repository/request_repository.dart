import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../requestList/model/request_data.dart';

class RequestRepository {
  RequestRepository._();

  static final RequestRepository shared = RequestRepository._();
  static const String _storageKey = 'requests_data';

  List<RequestData>? _cache;

  Future<List<RequestData>> fetchAll() async {
    final List<RequestData> requests = await _load();
    return List<RequestData>.of(requests);
  }

  Future<RequestData?> findById(final String id) async {
    final List<RequestData> requests = await _load();

    for (final RequestData request in requests) {
      if (request.id == id) {
        return request;
      }
    }

    return null;
  }

  Future<void> save(final RequestData request) async {
    final List<RequestData> requests = await _load();
    final List<RequestData> updated = List<RequestData>.of(requests);
    final int index = updated.indexWhere(
      (final RequestData item) => item.id == request.id,
    );

    if (index == -1) {
      updated.add(request);
    } else {
      updated[index] = request;
    }

    await _persist(updated);
    _cache = updated;
  }

  Future<void> delete(final String id) async {
    final List<RequestData> requests = await _load();
    final List<RequestData> updated = List<RequestData>.of(requests);
    updated.removeWhere((final RequestData request) => request.id == id);

    await _persist(updated);
    _cache = updated;
  }

  Future<void> resetToSeed() async {
    await _resetToSeed();
  }

  Future<List<RequestData>> _load() async {
    final List<RequestData>? cache = _cache;

    if (cache != null) {
      return cache;
    }

    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final String? raw = preferences.getString(_storageKey);

    if (raw == null || raw.isEmpty) {
      return _resetToSeed();
    }

    try {
      final dynamic decoded = jsonDecode(raw);

      if (decoded is! List<dynamic>) {
        return _resetToSeed();
      }

      final List<RequestData> requests = <RequestData>[];

      for (final dynamic item in decoded) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Invalid request item');
        }

        requests.add(RequestData.fromJson(item));
      }

      _cache = requests;
      return requests;
    } on Object {
      return _resetToSeed();
    }
  }

  Future<void> _persist(final List<RequestData> requests) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final List<Map<String, dynamic>> encoded = <Map<String, dynamic>>[
      for (final RequestData request in requests) request.toJson(),
    ];

    await preferences.setString(_storageKey, jsonEncode(encoded));
  }

  Future<List<RequestData>> _resetToSeed() async {
    final List<RequestData> requests = seedRequests();

    await _persist(requests);
    _cache = requests;

    return requests;
  }

  List<RequestData> seedRequests() {
    return <RequestData>[
      RequestData(
        id: 'req-001',
        title: 'Teletrabajo semanal',
        type: RequestType.homeOffice,
        requester: 'Ana Torres',
        department: 'Desarrollo',
        startDate: DateTime.utc(2026, 1, 12),
        endDate: DateTime.utc(2026, 1, 16),
        status: RequestStatus.pending,
        createdAt: DateTime.utc(2026, 1, 5),
        comment: 'Trabajo desde casa lunes y viernes.',
      ),
      RequestData(
        id: 'req-002',
        title: 'Teletrabajo por mudanza',
        type: RequestType.homeOffice,
        requester: 'Luis Ramírez',
        department: 'Finanzas',
        startDate: DateTime.utc(2026, 1, 19),
        endDate: DateTime.utc(2026, 1, 23),
        status: RequestStatus.approved,
        createdAt: DateTime.utc(2026, 1, 8),
        comment: 'Mudanza a otra ciudad.',
      ),
      RequestData(
        id: 'req-003',
        title: 'Teletrabajo fin de año',
        type: RequestType.homeOffice,
        requester: 'Carla Méndez',
        department: 'Marketing',
        startDate: DateTime.utc(2026, 2, 2),
        endDate: DateTime.utc(2026, 2, 6),
        status: RequestStatus.rejected,
        createdAt: DateTime.utc(2026, 1, 15),
        comment: 'No hay cobertura suficiente en el equipo.',
      ),
      RequestData(
        id: 'req-004',
        title: 'Teletrabajo por estudio',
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
        title: 'Teletrabajo ocasional',
        type: RequestType.homeOffice,
        requester: 'Elena Vargas',
        department: 'Recursos Humanos',
        startDate: DateTime.utc(2026, 2, 16),
        endDate: DateTime.utc(2026, 2, 20),
        status: RequestStatus.approved,
        createdAt: DateTime.utc(2026, 1, 29),
        comment: 'Dos días por semana.',
      ),
      RequestData(
        id: 'req-006',
        title: 'Permiso por boda',
        type: RequestType.leave,
        requester: 'Fernando Rojas',
        department: 'Legal',
        startDate: DateTime.utc(2026, 3, 2),
        endDate: DateTime.utc(2026, 3, 6),
        status: RequestStatus.rejected,
        createdAt: DateTime.utc(2026, 2, 10),
        comment: 'Solicitud fuera de plazo.',
      ),
      RequestData(
        id: 'req-007',
        title: 'Permiso por mudanza',
        type: RequestType.leave,
        requester: 'Gabriela Núñez',
        department: 'Operaciones',
        startDate: DateTime.utc(2026, 3, 9),
        endDate: DateTime.utc(2026, 3, 11),
        status: RequestStatus.pending,
        createdAt: DateTime.utc(2026, 2, 17),
        comment: 'Trámites personales.',
      ),
      RequestData(
        id: 'req-008',
        title: 'Permiso por examen',
        type: RequestType.leave,
        requester: 'Hugo Paredes',
        department: 'Desarrollo',
        startDate: DateTime.utc(2026, 3, 16),
        endDate: DateTime.utc(2026, 3, 17),
        status: RequestStatus.approved,
        createdAt: DateTime.utc(2026, 2, 24),
        comment: 'Examen final de posgrado.',
      ),
      RequestData(
        id: 'req-009',
        title: 'Permiso vacaciones',
        type: RequestType.leave,
        requester: 'Inés Castro',
        department: 'Finanzas',
        startDate: DateTime.utc(2026, 3, 23),
        endDate: DateTime.utc(2026, 3, 27),
        status: RequestStatus.rejected,
        createdAt: DateTime.utc(2026, 3, 3),
        comment: 'Coincide con el cierre contable.',
      ),
      RequestData(
        id: 'req-010',
        title: 'Permiso por salud',
        type: RequestType.leave,
        requester: 'Javier Molina',
        department: 'Soporte',
        startDate: DateTime.utc(2026, 3, 30),
        endDate: DateTime.utc(2026, 4, 1),
        status: RequestStatus.pending,
        createdAt: DateTime.utc(2026, 3, 10),
        comment: 'Cita médica programada.',
      ),
      RequestData(
        id: 'req-011',
        title: 'Viaje a cliente',
        type: RequestType.trip,
        requester: 'Karen Ortiz',
        department: 'Ventas',
        startDate: DateTime.utc(2026, 4, 6),
        endDate: DateTime.utc(2026, 4, 8),
        status: RequestStatus.approved,
        createdAt: DateTime.utc(2026, 3, 17),
        comment: 'Reunión con cliente en Medellín.',
      ),
      RequestData(
        id: 'req-012',
        title: 'Viaje a feria',
        type: RequestType.trip,
        requester: 'Mario Fuentes',
        department: 'Marketing',
        startDate: DateTime.utc(2026, 4, 13),
        endDate: DateTime.utc(2026, 4, 17),
        status: RequestStatus.rejected,
        createdAt: DateTime.utc(2026, 3, 24),
        comment: 'Presupuesto no aprobado.',
      ),
      RequestData(
        id: 'req-013',
        title: 'Viaje técnico',
        type: RequestType.trip,
        requester: 'Natalia Reyes',
        department: 'Desarrollo',
        startDate: DateTime.utc(2026, 4, 20),
        endDate: DateTime.utc(2026, 4, 22),
        status: RequestStatus.pending,
        createdAt: DateTime.utc(2026, 3, 31),
        comment: 'Instalación en sede del cliente.',
      ),
      RequestData(
        id: 'req-014',
        title: 'Viaje a capacitación',
        type: RequestType.trip,
        requester: 'Óscar Lima',
        department: 'Recursos Humanos',
        startDate: DateTime.utc(2026, 4, 27),
        endDate: DateTime.utc(2026, 4, 30),
        status: RequestStatus.approved,
        createdAt: DateTime.utc(2026, 4, 7),
        comment: 'Curso de liderazgo.',
      ),
      RequestData(
        id: 'req-015',
        title: 'Viaje internacional',
        type: RequestType.trip,
        requester: 'Patricia Sosa',
        department: 'Legal',
        startDate: DateTime.utc(2026, 5, 4),
        endDate: DateTime.utc(2026, 5, 8),
        status: RequestStatus.rejected,
        createdAt: DateTime.utc(2026, 4, 14),
        comment: 'Falta documentación de visado.',
      ),
    ];
  }
}
