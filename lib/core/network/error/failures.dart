import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final dynamic errorMessage;

  const Failure(this.errorMessage);

  /// Devuelve los mensajes como lista, independientemente de si
  /// es un array o un string único
  List<String> get messageList {
    if (errorMessage is List) {
      return List<String>.from(errorMessage);
    } else if (errorMessage is String) {
      return [errorMessage];
    }
    return ["Error desconocido"];
  }

  /// Devuelve el primer mensaje o el mensaje completo si es string
  String get firstMessage {
    if (errorMessage is List && (errorMessage as List).isNotEmpty) {
      return (errorMessage as List).first.toString();
    } else if (errorMessage is String) {
      return errorMessage;
    }
    return "Error desconocido";
  }

  @override
  List<Object> get props => [errorMessage];
}

/// General failures
class ServerFailure extends Failure {
  final int? statusCode;
  final String? error;

  const ServerFailure(super.errorMessage, this.statusCode, {this.error});

  @override
  List<Object> get props => [
        errorMessage is List
            ? messageList
            : errorMessage ?? "Error desconocido",
        statusCode ?? 0,
        error ?? ""
      ];
}

/// Cancel token failure
class CancelTokenFailure extends Failure {
  final int? statusCode;

  const CancelTokenFailure(super.errorMessage, this.statusCode);

  @override
  List<Object> get props => [
        errorMessage is List
            ? messageList
            : errorMessage ?? "Error desconocido",
        statusCode ?? 0
      ];
}
