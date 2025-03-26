import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/features/contact/domain/dto/create_contact_dto.dart';
import 'package:dartz/dartz.dart';

abstract class AbstractContactRepository {
  Future<Either<Failure, void>> sendContactEmail(CreateContactDto contactDto);
}
