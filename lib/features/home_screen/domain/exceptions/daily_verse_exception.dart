import '../../../../core/domain/exceptions/app_exception.dart';

// Falha ao obter o versículo do dia (rede, resposta inválida, etc.).
class DailyVerseException extends AppException {
  const DailyVerseException(super.message);
}
