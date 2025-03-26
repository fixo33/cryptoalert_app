import 'package:crypto_alert/core/di/injector.dart';
import 'package:crypto_alert/core/network/dio_client.dart';
import 'package:crypto_alert/features/contact/data/data_sources/abstract_contact_api.dart';
import 'package:crypto_alert/features/contact/data/data_sources/contact_impl_api.dart';
import 'package:crypto_alert/features/contact/data/repositories/contact_repository_impl.dart';
import 'package:crypto_alert/features/contact/domain/repositories/abstract_contact_repository.dart';
import 'package:crypto_alert/features/contact/domain/usecases/send_contact_email_usecase.dart';
// ...existing code si lo hay...

initContactInjections() {
  sl.registerSingleton<AbstractContactApi>(
    ContactImplApi(sl<DioClient>()),
  );
  sl.registerSingleton<AbstractContactRepository>(
    ContactRepositoryImpl(sl<AbstractContactApi>()),
  );
  sl.registerSingleton<SendContactEmailUseCase>(
    SendContactEmailUseCase(sl<AbstractContactRepository>()),
  );
}
