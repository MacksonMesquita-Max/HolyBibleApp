import '../../../../core/constants/bible_constants.dart';

// Entrada do caso de uso de leitura de uma passagem.
class PassageRequest {
  const PassageRequest({
    required this.reference,
    this.translation = BibleConstants.defaultTranslation,
  });

  final String reference;
  final String translation;
}
