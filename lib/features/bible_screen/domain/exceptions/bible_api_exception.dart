import '../../../../core/domain/exceptions/app_exception.dart';

// Falha ao consultar a API da Bíblia (referência inválida, rede, etc.).
class BibleApiException extends AppException {
  const BibleApiException(super.message);
}
