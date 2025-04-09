import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/features/contact/domain/dto/create_contact_dto.dart';
import 'package:tradevigil/features/contact/domain/repositories/abstract_contact_repository.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:dartz/dartz.dart';

class SendContactEmailUseCase extends UseCase<void, CreateContactDto> {
  final AbstractContactRepository contactRepository;

  SendContactEmailUseCase(this.contactRepository);

  @override
  Future<Either<Failure, void>> call(CreateContactDto params) async {
    return await contactRepository.sendContactEmail(params);
  }
}
