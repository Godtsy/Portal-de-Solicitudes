import '../../common/app_exception.dart';
import '../../common/repository/request_repository.dart';
import '../model/request_data.dart';

class RequestService {
  RequestService({final RequestRepository? repository})
    : _repository = repository ?? RequestRepository.shared;

  static const Duration _latency = Duration(milliseconds: 300);
  static const String _serviceErrorKey = 'error.service_unavailable';

  static bool simulateFailure = false;

  final RequestRepository _repository;

  Future<List<RequestData>> fetchAll() async {
    await Future<void>.delayed(_latency);

    if (simulateFailure) {
      throw const AppException(messageKey: _serviceErrorKey);
    }

    try {
      final List<RequestData> requests = await _repository.fetchAll();
      return requests;
    } on AppException {
      rethrow;
    } on Object {
      throw const AppException(messageKey: _serviceErrorKey);
    }
  }
}
