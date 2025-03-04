class ServerException implements Exception {
  final dynamic message;
  final int? statusCode;
  final String? error;

  ServerException(this.message, this.statusCode, {this.error});

  /// Devuelve los mensajes como lista, independientemente de si
  /// el servidor devolvió un array o un string único
  List<String> get messageList {
    if (message is List) {
      return List<String>.from(message);
    } else if (message is String) {
      return [message];
    }
    return ["Error desconocido"];
  }

  /// Devuelve el primer mensaje o el mensaje completo si es string
  String get firstMessage {
    if (message is List && (message as List).isNotEmpty) {
      return (message as List).first.toString();
    } else if (message is String) {
      return message;
    }
    return "Error desconocido";
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other.runtimeType != runtimeType) {
      return false;
    }
    if (other is ServerException) {
      if (message is List && other.message is List) {
        return listEquals(List<String>.from(message as List),
                List<String>.from(other.message as List)) &&
            other.statusCode == statusCode;
      }
      return other.message == message && other.statusCode == statusCode;
    }
    return false;
  }

  @override
  int get hashCode => Object.hash(message, statusCode);
}

// Función auxiliar para comparar listas
bool listEquals<T>(List<T>? a, List<T>? b) {
  if (a == null) return b == null;
  if (b == null || a.length != b.length) return false;
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Exception occur when call api over on time
class CancelTokenException implements Exception {
  final String message;
  final int? statusCode;

  CancelTokenException(this.message, this.statusCode);
}
