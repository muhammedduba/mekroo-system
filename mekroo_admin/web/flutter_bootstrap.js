{{flutter_js}}
{{flutter_build_config}}

// Everything the engine needs is served by the app itself (no Google CDN):
// - canvasKitBaseUrl: the CanvasKit files copied into build/web/canvaskit/
// - fontFallbackBaseUrl: the engine's default Roboto, bundled under web/fonts-fallback/
_flutter.loader.load({
  config: {
    canvasKitBaseUrl: "canvaskit/",
    fontFallbackBaseUrl: "fonts-fallback/",
  },
});
