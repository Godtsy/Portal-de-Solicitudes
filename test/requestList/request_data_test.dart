import 'package:flutter_test/flutter_test.dart';
import 'package:request_portal/requestList/model/request_data.dart';

void main() {
  group('RequestData', () {
    test('fromJson parsea todos los campos', () {
      final RequestData request = RequestData.fromJson(_validJson());

      expect(request.id, 'req-test');
      expect(request.title, 'Teletrabajo remoto');
      expect(request.type, RequestType.homeOffice);
      expect(request.requester, 'Ana Torres');
      expect(request.department, 'Desarrollo');
      expect(request.startDate, DateTime.parse('2026-01-12T00:00:00.000Z'));
      expect(request.endDate, DateTime.parse('2026-01-16T00:00:00.000Z'));
      expect(request.status, RequestStatus.pending);
      expect(request.createdAt, DateTime.parse('2026-01-05T00:00:00.000Z'));
      expect(request.comment, 'Trabajo desde casa.');
    });

    test('fromJson usa comentario vacío si falta o es null', () {
      final Map<String, dynamic> withoutComment =
          _validJson()..remove('comment');
      final Map<String, dynamic> withNullComment =
          _validJson()..['comment'] = null;

      expect(RequestData.fromJson(withoutComment).comment, '');
      expect(RequestData.fromJson(withNullComment).comment, '');
    });

    test('toJson serializa enums y fechas', () {
      final RequestData request = RequestData.fromJson(_validJson());

      expect(request.toJson(), <String, dynamic>{
        'id': 'req-test',
        'title': 'Teletrabajo remoto',
        'type': 'home_office',
        'requester': 'Ana Torres',
        'department': 'Desarrollo',
        'startDate': '2026-01-12T00:00:00.000Z',
        'endDate': '2026-01-16T00:00:00.000Z',
        'status': 'pending',
        'createdAt': '2026-01-05T00:00:00.000Z',
        'comment': 'Trabajo desde casa.',
      });
    });

    test('fromJson y toJson conservan todos los datos', () {
      final RequestData request = RequestData.fromJson(_validJson());

      expect(RequestData.fromJson(request.toJson()), request);
    });

    test('dos solicitudes se comparan por todos sus campos', () {
      final RequestData first = RequestData.fromJson(_validJson());
      final RequestData second = RequestData.fromJson(_validJson());
      final RequestData changed = RequestData.fromJson(
        _validJson()..['title'] = 'Otro título',
      );

      expect(first, second);
      expect(first, isNot(changed));
    });
  });

  group('RequestType', () {
    test('fromValue convierte valores y rechaza desconocidos', () {
      for (final RequestType type in RequestType.values) {
        expect(RequestType.fromValue(type.value), type);
      }

      expect(() => RequestType.fromValue('unknown'), throwsArgumentError);
    });
  });

  group('RequestStatus', () {
    test('fromValue convierte valores y rechaza desconocidos', () {
      for (final RequestStatus status in RequestStatus.values) {
        expect(RequestStatus.fromValue(status.value), status);
      }

      expect(() => RequestStatus.fromValue('unknown'), throwsArgumentError);
    });
  });
}

Map<String, dynamic> _validJson() {
  return <String, dynamic>{
    'id': 'req-test',
    'title': 'Teletrabajo remoto',
    'type': 'home_office',
    'requester': 'Ana Torres',
    'department': 'Desarrollo',
    'startDate': '2026-01-12T00:00:00.000Z',
    'endDate': '2026-01-16T00:00:00.000Z',
    'status': 'pending',
    'createdAt': '2026-01-05T00:00:00.000Z',
    'comment': 'Trabajo desde casa.',
  };
}
