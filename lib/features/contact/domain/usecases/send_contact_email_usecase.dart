import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/features/contact/domain/dto/create_contact_dto.dart';
import 'package:crypto_alert/features/contact/domain/repositories/abstract_contact_repository.dart';
import 'package:crypto_alert/core/utils/usecases/usecase.dart';
import 'package:dartz/dartz.dart';

class SendContactEmailUseCase extends UseCase<void, CreateContactDto> {
  final AbstractContactRepository contactRepository;

  SendContactEmailUseCase(this.contactRepository);

  @override
  Future<Either<Failure, void>> call(CreateContactDto params) async {
    return await contactRepository.sendContactEmail(params);
  }
}
