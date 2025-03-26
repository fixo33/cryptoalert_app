import 'package:crypto_alert/core/network/error/exceptions.dart';
import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/features/contact/domain/dto/create_contact_dto.dart';
import 'package:crypto_alert/features/contact/domain/repositories/abstract_contact_repository.dart';
import 'package:crypto_alert/features/contact/data/data_sources/abstract_contact_api.dart';
import 'package:dartz/dartz.dart';

class ContactRepositoryImpl implements AbstractContactRepository {
  final AbstractContactApi _contactApi;

  ContactRepositoryImpl(this._contactApi);

  @override
  Future<Either<Failure, void>> sendContactEmail(
      CreateContactDto contactDto) async {
    try {
      await _contactApi.sendContactEmail(contactDto);
      return Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    }
  }
}
