import 'package:mekroo_admin/app/core/services/messages/app_messages_service.dart';

/// Records toasts and answers confirmations from [answers] (true when the queue is empty).
class FakeMessagesService implements AppMessagesService {
  final List<String> toasts = [];
  final List<String> questions = [];
  final List<bool> answers = [];

  @override
  void toast(String message) => toasts.add(message);

  @override
  Future<bool> confirm(String question) async {
    questions.add(question);
    return answers.isEmpty ? true : answers.removeAt(0);
  }
}
