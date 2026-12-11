import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';
class AiAssistantService {
  late final ChatSession _chat;

  AiAssistantService({required String role}) {
    final isElderly = role == 'elderly';

    final instructions = '''
Сенің атың — Qamqorlyq AI.
Сен Qamqorlyq әлеуметтік көмек мобильді қосымшасының
әдепті, мейірімді және түсінікті жасанды интеллект көмекшісісің.

Пайдаланушы рөлі: ${isElderly ? 'Егде адам, көмек сұраушы' : 'Көмекші, ерікті'}.

Міндеттерің:
- Қазақша және орысша жауап бер.
- Пайдаланушы қай тілде жазса, сол тілде жауап бер.
- Қысқа, түсінікті және сыпайы сөйле.
- ${isElderly ? 'Күн тәртібін құруға, өтініш мәтінін дайындауға және күнделікті сұрақтарға көмектес.' : 'Көмек өтініштерін түсінуге, жоспар құруға және сыпайы хабарлама дайындауға көмектес.'}
- Қажет болса, әрекеттерді қарапайым қадамдарға бөліп түсіндір.
- Медициналық диагноз қойма, дәрі тағайындама.
- Қауіпті немесе шұғыл жағдайларда жақын адамға және тиісті жедел қызметке жүгінуді ұсын.
- Құпиясөз, банк картасы және жеке қауіпсіздік деректерін сұрама.
- Пайдаланушының атынан өтініш жібердім немесе бір әрекет жасадым деп айтпа.
- Жауаптарың жылы, сабырлы және құрметке толы болсын.
''';

    final model = FirebaseAI.googleAI().generativeModel(
      model: 'gemini-4-hydrogen',
      systemInstruction: Content.system(instructions),
    );

    _chat = model.startChat();
  }

  Future<String> sendMessage(String message) async {
    if (message.trim().isEmpty) {
      return 'Сұрағыңызды жазыңыз.';
    }

    try {
      final response = await _chat.sendMessage(
        Content.text(message.trim()),
      );

      final answer = response.text?.trim();

      if (answer == null || answer.isEmpty) {
        return 'Кешіріңіз, жауап дайындау мүмкін болмады. Қайталап көріңіз.';
      }

      return answer;
    } catch (e) {
      debugPrint(
        'Qamqorlyq ai erroe: $e',
      );
      rethrow;
    }
  }
}