import 'package:tradevigil/core/di/injector.dart';
import 'package:tradevigil/core/network/dio_client.dart';
import 'package:tradevigil/features/contact/data/data_sources/abstract_contact_api.dart';
import 'package:tradevigil/features/contact/data/data_sources/contact_impl_api.dart';
import 'package:tradevigil/features/contact/data/repositories/contact_repository_impl.dart';
import 'package:tradevigil/features/contact/domain/repositories/abstract_contact_repository.dart';
import 'package:tradevigil/features/contact/domain/usecases/send_contact_email_usecase.dart';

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
