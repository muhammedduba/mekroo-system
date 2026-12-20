sealed class OnboardingEvent {
  const OnboardingEvent();

  factory OnboardingEvent.pageChanged(int page) =>
      OnboardingPageChangedEvent(page);

  factory OnboardingEvent.next() => const OnboardingNextPageEvent();

  factory OnboardingEvent.previous() => const OnboardingPreviousPageEvent();

  factory OnboardingEvent.getStarted() => const OnboardingGetStartedEvent();
}

final class OnboardingPageChangedEvent extends OnboardingEvent {
  final int page;
  const OnboardingPageChangedEvent(this.page);
}

final class OnboardingNextPageEvent extends OnboardingEvent {
  const OnboardingNextPageEvent();
}

final class OnboardingPreviousPageEvent extends OnboardingEvent {
  const OnboardingPreviousPageEvent();
}

final class OnboardingGetStartedEvent extends OnboardingEvent {
  const OnboardingGetStartedEvent();
}
