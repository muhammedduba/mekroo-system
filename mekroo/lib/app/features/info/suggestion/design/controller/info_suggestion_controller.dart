import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/enums/state_app_enum.dart';
import 'package:mekroo/app/configs/enums/suggestion_field_enum.dart';
import 'package:mekroo/app/configs/utils/toasts/messages_toasts.dart';
import 'package:mekroo/app/features/info/data/models/suggestion_model.dart';
import 'package:mekroo/app/features/info/data/repository/info_repository.dart';
import 'package:mekroo/app/routes/app_pages.gr.dart';

import 'info_suggestion_event.dart';
import 'info_suggestion_state.dart';

class InfoSuggestionController extends GetxController {
  //region Constructors
  InfoSuggestionController(this._router, this._repository);

  final StackRouter _router;
  final InfoRepository _repository;

  //endregion Constructors

  //region State
  final state = InfoSuggestionState.defaultObj().obs;

  //endregion State

  //region Fields
  final Map<SuggestionFieldEnum, TextEditingController> textControllers = {
    for (final field in SuggestionFieldEnum.values) field: TextEditingController(),
  };

  //endregion Fields

  /// *** region Lifecycle *** ///
  @override
  void onClose() {
    for (final controller in textControllers.values) {
      controller.dispose();
    }
    super.onClose();
  }

  /// *** endregion Lifecycle *** ///

  /// *** region Public Functions *** ///
  void on({required InfoSuggestionEvent event}) {
    if (event is InfoSuggestionFieldChangedEvent) {
      _fieldChangedEvent(event);
    } else if (event is InfoSuggestionSendPressedEvent) {
      _sendPressedEvent(event);
    } else if (event is InfoSuggestionBackPressedEvent) {
      _backPressedEvent(event);
    } else if (event is InfoSuggestionClosePressedEvent) {
      _closePressedEvent(event);
    }
  }

  /// *** endregion Public Functions *** ///

  /// region Private Functions
  void _fieldChangedEvent(InfoSuggestionFieldChangedEvent event) {
    final form = state.value.form;

    state(state.value.copyWith(
      form: SuggestionModel(
        name: event.field == SuggestionFieldEnum.name ? event.value : form.name,
        email: event.field == SuggestionFieldEnum.email ? event.value : form.email,
        title: event.field == SuggestionFieldEnum.title ? event.value : form.title,
        message: event.field == SuggestionFieldEnum.message ? event.value : form.message,
      ),
    ));
  }

  Future<void> _sendPressedEvent(InfoSuggestionSendPressedEvent event) async {
    if (!state.value.canSend) return;

    FocusManager.instance.primaryFocus?.unfocus();
    state(state.value.copyWith(status: StateAppEnum.loading));

    final form = state.value.form;
    final result = await _repository.sendSuggestion(SuggestionModel(
      name: form.name.trim(),
      email: form.email.trim(),
      title: form.title.trim(),
      message: form.message.trim(),
    ));
    if (isClosed) return;

    result.fold(
      (failure) {
        state(state.value.copyWith(status: StateAppEnum.failure));
        showErrorToast(failure.message);
      },
      (_) {
        state(state.value.copyWith(status: StateAppEnum.success));
        showSuccessToast(AppStrings.suggestionSent.tr);
        _closeAll();
      },
    );
  }

  void _backPressedEvent(InfoSuggestionBackPressedEvent event) => _router.maybePop();

  void _closePressedEvent(InfoSuggestionClosePressedEvent event) => _closeAll();

  void _closeAll() => _router.popUntilRouteWithName(HomeMapRoute.name);

  /// endregion Private Functions
}
