import 'package:dio/dio.dart';

import '../../../../core/infrastructure/network/dio_client.dart';
import '../../../../core/infrastructure/network/harpa_api_endpoints.dart';
import '../../domain/exceptions/harpa_api_exception.dart';
import '../models/hymn_list_page_model.dart';
import '../models/hymn_model.dart';

class HarpaRemoteDataSource {
  HarpaRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  Future<HymnModel> getByNumber(int number) async {
    try {
      final response = await _dioClient.dio.get<Map<String, dynamic>>(
        HarpaApiEndpoints.hymnByNumber(number),
      );
      final data = response.data;

      if (data == null) {
        throw const HarpaApiException('Resposta vazia da API da Harpa.');
      }

      final apiError = data['error'];
      if (apiError != null) {
        throw HarpaApiException(apiError.toString());
      }

      return HymnModel.fromResponse(data);
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) {
        throw const HarpaApiException('Hino não encontrado.');
      }
      throw const HarpaApiException(
        'Não foi possível carregar o hino. Verifique sua conexão.',
      );
    } on FormatException catch (error) {
      throw HarpaApiException(error.message);
    }
  }

  Future<HymnListPageModel> getHymns({
    required int page,
    required int limit,
  }) async {
    try {
      final response = await _dioClient.dio.get<Map<String, dynamic>>(
        HarpaApiEndpoints.hymns(page: page, limit: limit),
      );
      final data = response.data;

      if (data == null) {
        throw const HarpaApiException('Resposta vazia da API da Harpa.');
      }

      final apiError = data['error'];
      if (apiError != null) {
        throw HarpaApiException(apiError.toString());
      }

      return HymnListPageModel.fromResponse(data);
    } on DioException {
      throw const HarpaApiException(
        'Não foi possível carregar os hinos. Verifique sua conexão.',
      );
    } on FormatException catch (error) {
      throw HarpaApiException(error.message);
    }
  }

  Future<HymnListPageModel> searchByTitle({
    required String query,
    required int page,
    required int limit,
  }) async {
    try {
      final response = await _dioClient.dio.get<Map<String, dynamic>>(
        HarpaApiEndpoints.searchByTitle(query, page: page, limit: limit),
      );
      final data = response.data;

      if (data == null) {
        throw const HarpaApiException('Resposta vazia da API da Harpa.');
      }

      final apiError = data['error'];
      if (apiError != null) {
        throw HarpaApiException(apiError.toString());
      }

      return HymnListPageModel.fromResponse(data);
    } on DioException {
      throw const HarpaApiException(
        'Não foi possível buscar os hinos. Verifique sua conexão.',
      );
    } on FormatException catch (error) {
      throw HarpaApiException(error.message);
    }
  }

  Future<HymnListPageModel> searchByVerse({
    required String query,
    required int page,
    required int limit,
  }) async {
    try {
      final response = await _dioClient.dio.get<Map<String, dynamic>>(
        HarpaApiEndpoints.searchByVerse(query, page: page, limit: limit),
      );
      final data = response.data;

      if (data == null) {
        throw const HarpaApiException('Resposta vazia da API da Harpa.');
      }

      final apiError = data['error'];
      if (apiError != null) {
        throw HarpaApiException(apiError.toString());
      }

      return HymnListPageModel.fromResponse(data);
    } on DioException {
      throw const HarpaApiException(
        'Não foi possível buscar os hinos. Verifique sua conexão.',
      );
    } on FormatException catch (error) {
      throw HarpaApiException(error.message);
    }
  }

  Future<HymnListPageModel> searchByNumber({
    required int number,
    required int page,
    required int limit,
  }) async {
    try {
      final response = await _dioClient.dio.get<Map<String, dynamic>>(
        HarpaApiEndpoints.searchByNumber(number, page: page, limit: limit),
      );
      final data = response.data;

      if (data == null) {
        throw const HarpaApiException('Resposta vazia da API da Harpa.');
      }

      final apiError = data['error'];
      if (apiError != null) {
        throw HarpaApiException(apiError.toString());
      }

      return HymnListPageModel.fromResponse(data);
    } on DioException {
      throw const HarpaApiException(
        'Não foi possível buscar os hinos. Verifique sua conexão.',
      );
    } on FormatException catch (error) {
      throw HarpaApiException(error.message);
    }
  }
}
