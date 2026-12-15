import 'package:equatable/equatable.dart';

enum RequestType {
  homeOffice('home_office'),
  leave('leave'),
  trip('trip');

  const RequestType(this.value);

  final String value;

  static RequestType fromValue(final String value) => switch (value) {
    'home_office' => RequestType.homeOffice,
    'leave' => RequestType.leave,
    'trip' => RequestType.trip,
    _ => throw ArgumentError.value(value, 'value', 'Unknown RequestType'),
  };
}

enum RequestStatus {
  pending('pending'),
  approved('approved'),
  rejected('rejected');

  const RequestStatus(this.value);

  final String value;

  static RequestStatus fromValue(final String value) => switch (value) {
    'pending' => RequestStatus.pending,
    'approved' => RequestStatus.approved,
    'rejected' => RequestStatus.rejected,
    _ => throw ArgumentError.value(value, 'value', 'Unknown RequestStatus'),
  };
}

final class RequestData extends Equatable {
  const RequestData({
    required this.id,
    required this.title,
    required this.type,
    required this.requester,
    required this.department,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.createdAt,
    this.comment = '',
  });

  factory RequestData.fromJson(final Map<String, dynamic> json) {
    return RequestData(
      id: json['id'] as String,
      title: json['title'] as String,
      type: RequestType.fromValue(json['type'] as String),
      requester: json['requester'] as String,
      department: json['department'] as String,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      status: RequestStatus.fromValue(json['status'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      comment: json['comment'] as String? ?? '',
    );
  }

  final String id;
  final String title;
  final RequestType type;
  final String requester;
  final String department;
  final DateTime startDate;
  final DateTime endDate;
  final RequestStatus status;
  final DateTime createdAt;
  final String comment;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'type': type.value,
      'requester': requester,
      'department': department,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'status': status.value,
      'createdAt': createdAt.toIso8601String(),
      'comment': comment,
    };
  }

  @override
  List<Object> get props => <Object>[
    id,
    title,
    type,
    requester,
    department,
    startDate,
    endDate,
    status,
    createdAt,
    comment,
  ];
}
