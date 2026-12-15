import 'package:equatable/equatable.dart';

import 'request_data.dart';

final class CreateRequest extends Equatable {
  const CreateRequest({
    required this.title,
    required this.type,
    required this.requester,
    required this.department,
    required this.startDate,
    required this.endDate,
    this.comment = '',
  });

  final String title;
  final RequestType type;
  final String requester;
  final String department;
  final DateTime startDate;
  final DateTime endDate;
  final String comment;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'title': title,
      'type': type.value,
      'requester': requester,
      'department': department,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'comment': comment,
    };
  }

  @override
  List<Object> get props => <Object>[
    title,
    type,
    requester,
    department,
    startDate,
    endDate,
    comment,
  ];
}
