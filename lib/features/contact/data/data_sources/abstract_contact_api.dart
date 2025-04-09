import 'package:tradevigil/features/contact/domain/dto/create_contact_dto.dart';

abstract class AbstractContactApi {
  Future<void> sendContactEmail(CreateContactDto contactDto);
}
