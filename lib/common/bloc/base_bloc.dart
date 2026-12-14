import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../app_exception.dart';

abstract class BaseState extends Equatable {
  const BaseState();

  @override
  List<Object?> get props => <Object?>[];
}

abstract class BaseBloc<Event, State extends BaseState>
    extends Bloc<Event, State> {
  BaseBloc(super.initialState);

  String mapError(final Object error) {
    return switch (error) {
      AppException(:final String messageKey) => messageKey,
      _ => 'error.generic',
    };
  }
}
