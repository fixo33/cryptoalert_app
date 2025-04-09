import 'package:tradevigil/core/network/dio_client.dart';
import 'package:tradevigil/core/network/error/exceptions.dart';
import 'package:tradevigil/features/contact/domain/dto/create_contact_dto.dart';
import 'package:tradevigil/features/contact/data/data_sources/abstract_contact_api.dart';
import 'package:dio/dio.dart';

class ContactImplApi implements AbstractContactApi {
  final DioClient _dioClient;
  ContactImplApi(this._dioClient);

  @override
  Future<void> sendContactEmail(CreateContactDto contactDto) async {
    try {
      await _dioClient.dio.post(
        '/contact',
        data: contactDto.toJson(),
      );
    } on DioException catch (e) {
      throw ServerException(
          e.response?.data['message'], e.response?.statusCode);
    } catch (e) {
      throw ServerException(e.toString(), null);
    }
  }
}
