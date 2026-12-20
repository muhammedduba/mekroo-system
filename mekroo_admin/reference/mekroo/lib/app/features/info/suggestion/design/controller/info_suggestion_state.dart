import 'package:equatable/equatable.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/enums/state_app_enum.dart';
import 'package:mekroo/app/configs/utils/validation_util.dart';
import 'package:mekroo/app/features/info/data/models/suggestion_model.dart';

class InfoSuggestionState extends Equatable {
  final SuggestionModel form;

  /// Sending status.
  final StateAppEnum status;

  const InfoSuggestionState({required this.form, required this.status});

  factory InfoSuggestionState.defaultObj() {
    return const InfoSuggestionState(
      form: SuggestionModel(
        name: AppConstants.emptyText,
        email: AppConstants.emptyText,
        title: AppConstants.emptyText,
        message: AppConstants.emptyText,
      ),
      status: StateAppEnum.initial,
    );
  }

  bool get isSending => status == StateAppEnum.loading;

  /// Typed an email that can not be right.
  bool get hasEmailError => form.email.trim().isNotEmpty && !ValidationUtil.isValidEmail(form.email.trim());

  bool get isComplete =>
      form.name.trim().isNotEmpty &&
      ValidationUtil.isValidEmail(form.email.trim()) &&
      form.title.trim().isNotEmpty &&
      form.message.trim().isNotEmpty;

  bool get canSend => isComplete && !isSending;

  InfoSuggestionState copyWith({SuggestionModel? form, StateAppEnum? status}) {
    return InfoSuggestionState(form: form ?? this.form, status: status ?? this.status);
  }

  @override
  List<Object?> get props => [form, status];
}
