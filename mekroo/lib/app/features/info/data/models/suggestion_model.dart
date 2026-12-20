import 'package:equatable/equatable.dart';

/// A suggestion or problem report sent by a user.
class SuggestionModel extends Equatable {
  final String name;
  final String email;
  final String title;
  final String message;

  const SuggestionModel({
    required this.name,
    required this.email,
    required this.title,
    required this.message,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'title': title,
        'message': message,
      };

  @override
  List<Object?> get props => [name, email, title, message];
}
