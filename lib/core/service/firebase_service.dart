import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tradevigil/core/utils/navigator_service.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/core/utils/notification_helper.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:logging/logging.dart';
import 'package:tradevigil/features/auth/domain/usecases/register_firebase_token_usecase.dart';
import 'package:tradevigil/features/auth/domain/models/create_device_token_dto.dart';
import 'package:tradevigil/core/utils/device_utils.dart';
import 'package:tradevigil/core/di/injector.dart';
import 'package:tradevigil/features/auth/domain/usecases/get_session_usecase.dart';
import 'package:tradevigil/features/plans/presentation/bloc/plans_bloc.dart';
import 'package:tradevigil/features/plans/presentation/bloc/plans_event.dart';
import 'package:tradevigil/features/subscriptions/presentation/bloc/alert_limit_bloc/alert_limit_bloc.dart';
import 'package:tradevigil/features/subscriptions/presentation/bloc/alert_limit_bloc/alert_limit_event.dart';

class FirebaseService {
  final FirebaseMessaging _firebaseMessaging;
  final Logger logger;
  final RegisterFirebaseTokenUseCase registerFirebaseTokenUseCase;

  FirebaseService({
    FirebaseMessaging? firebaseMessaging,
    Logger? logger,
    required this.registerFirebaseTokenUseCase,
  })  : _firebaseMessaging = firebaseMessaging ?? FirebaseMessaging.instance,
        logger = logger ?? Logger('FirebaseService');

  /// Handler para mensajes recibidos en background
  static Future<void> backgroundMessageHandler(RemoteMessage message) async {
    final data = message.data;
    if (data['type'] == 'subscription_update') {
      // Ejecuta tu lógica interna aquí (en background)
      print(
          "Actualización de suscripción recibida en background: ${data['status'] ?? ''}");
      return;
    }
    print('Background Message - Title: ${message.notification?.title}');
    print('Background Message - Body: ${message.notification?.body}');
    print('Payload: ${message.data}');
  }

  Future<void> init() async {
    // Solicitar permisos
    final settings = await _firebaseMessaging.requestPermission();
    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      logger.info('Permiso de notificaciones concedido');
    } else {
      logger.warning('Permiso de notificaciones denegado');
      return;
    }

    // Obtener el token inicial y registrarlo
    final token = await _firebaseMessaging.getToken();
    logger.info('FCM Token: $token');
    if (token != null) await _registerToken(token);

    // Actualizar token en caso de que se renueve
    _firebaseMessaging.onTokenRefresh.listen((newToken) async {
      logger.info('Nuevo FCM Token: $newToken');
      await _registerToken(newToken);
    });

    // Configurar el manejo de mensajes en background
    FirebaseMessaging.onBackgroundMessage(backgroundMessageHandler);

    // Inicializar el helper de notificaciones locales
    await NotificationHelper().init();

    // Escuchar mensajes en primer plano
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final data = message.data;
      final notification = message.notification;

      // Si el mensaje es de tipo 'subscription_update', solo ejecuta lógica interna
      if (data['type'] == 'subscription_update') {
        _handleSubscriptionUpdate(data);
        logger.info("Mensaje interno de actualización de suscripción recibido");
        return; // No mostrar notificación local
      }

      // Si tiene notificación, mostrarla como antes
      String title = notification?.title ?? 'Notificación';
      String body = notification?.body ?? '';
      String? imageUrl = data['imageUrl'];
      String? symbol = data['symbol'];
      String? alertType = data['alertType'];

      NotificationHelper().showNotification(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title: title,
        body: body,
        imageUrl: imageUrl,
        payload: symbol != null
            ? '{"symbol":"$symbol","alertType":"$alertType"}'
            : null,
      );

      logger.info("Mensaje push en primer plano: $title - $body");
    });
  }

  Future<void> _registerToken(String token) async {
    // Obtener el userId.
    final getSessionUseCase = sl<GetSessionUseCase>();
    final result = await getSessionUseCase(NoParams());

    String? userId;
    result.fold(
      (failure) {
        logger.warning('Fallo al obtener la sesión: ${failure.firstMessage}');
        userId = null;
      },
      (user) {
        userId = user.id;
      },
    );

    if (userId == null || userId!.isEmpty) {
      logger.info(
          "No se encontró usuario autenticado, se omite el registro del token.");
      return;
    }

    final deviceId = await DeviceUtils.getDeviceId();
    final platform = Platform.isAndroid
        ? 'android'
        : Platform.isIOS
            ? 'ios'
            : 'unknown';

    final deviceTokenDto = CreateDeviceTokenDto(
      userId: userId!,
      token: token,
      platform: platform,
      createdAt: DateTime.now(),
      deviceId: deviceId,
    );

    final resultRegister = await registerFirebaseTokenUseCase(
      RegisterFirebaseTokenParams(deviceTokenDto: deviceTokenDto),
    );

    resultRegister.fold(
      (failure) => logger
          .warning('Fallo en el registro del token: ${failure.firstMessage}'),
      (_) => logger.info('Token registrado exitosamente en el servidor.'),
    );
  }

  void _handleSubscriptionUpdate(Map<String, dynamic> data) {
    // Aquí ejecuta la acción que necesites, por ejemplo:
    // actualizar el estado, llamar a un provider, etc.
    String status = data['status'] ?? '';
    logger.info("Actualización de suscripción: $status");
    // sl<PlansBloc>().add(LoadPlans());
    BlocProvider.of<PlansBloc>(NavigatorService.navigatorKey.currentContext!)
        .add(LoadPlans());
    sl<AlertLimitBloc>().add(CheckAlertLimitEvent());
  }
}
