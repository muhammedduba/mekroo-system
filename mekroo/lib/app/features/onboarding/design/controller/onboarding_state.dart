import 'package:equatable/equatable.dart';
import 'package:mekroo/app/configs/enums/state_app_enum.dart';

class OnboardingState extends Equatable {
  final int currentPage;
  final int totalPages;
  final StateAppEnum status;

  const OnboardingState({
    required this.currentPage,
    required this.totalPages,
    required this.status,
  });

  bool get isFirstPage => currentPage == 0;
  bool get isLastPage => currentPage == totalPages - 1;

  factory OnboardingState.defaultObj() {
    return const OnboardingState(
      currentPage: 0,
      totalPages: 3,
      status: StateAppEnum.initial,
    );
  }

  OnboardingState copyWith({
    int? currentPage,
    int? totalPages,
    StateAppEnum? status,
  }) {
    return OnboardingState(
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [currentPage, totalPages, status];
}
