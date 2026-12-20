abstract class SplashEvent {
  factory SplashEvent.started() = SplashStartedEvent;
  factory SplashEvent.vanArrived() = SplashVanArrivedEvent;
  factory SplashEvent.loadingFinished() = SplashLoadingFinishedEvent;
}

class SplashStartedEvent implements SplashEvent {
  SplashStartedEvent();
}

class SplashVanArrivedEvent implements SplashEvent {
  SplashVanArrivedEvent();
}

class SplashLoadingFinishedEvent implements SplashEvent {
  SplashLoadingFinishedEvent();
}
