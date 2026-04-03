import 'package:translator/translator.dart';

class TranslationService {
  static final GoogleTranslator _translator = GoogleTranslator();

  static Future<String> translateText(String text, String targetLangCode) async {
    try {
      final translation = await _translator.translate(text, to: targetLangCode);
      return translation.text;
    } catch (e) {
      print("Translation error: $e");
      return text;
    }
  }
}
