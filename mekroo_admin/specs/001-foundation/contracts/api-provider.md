# Contract: ApiProvider and failures

The HTTP client lives in `lib/app/core/api/api_provider.dart`. It is web-only: there is no
`dart:io`.

```dart
class ApiProvider {
  static Future<void> get({required String url, Map<String, dynamic> queryParameters = const {},
      required Function(dynamic data) onSuccess, required Function(Failure failure) onError});
  static Future<void> post({required String url, required Object? data, ...same callbacks});
  static Future<void> put({required String url, required Object? data, ...same callbacks});
  static Future<void> delete({required String url, Object? data, ...same callbacks});

  @visibleForTesting
  static set debugAdapter(HttpClientAdapter adapter);
}
```

## Behavior

- **Base URL**: `AppUrls.baseUrl`, which is `--dart-define=API_BASE_URL` or, when that is
  empty, `Uri.base.origin` (same origin, like the original `fetch('/api/network')`).
- **Headers**: `Accept: application/json` and `Content-Type: application/json`.
- **Status validation**: `validateStatus` always returns true. Statuses are handled by hand,
  as in Mekroo.
- **Success**: 200, 201 and 204 call `onSuccess(response.data)`.
- **Errors**: any other status calls `onError(<Failure>)`.

  Message selection, first match wins:
  1. `data['error']` when it is a non-empty `String` (the original server shape:
     `{ error: 'رسالة' }`);
  2. `data['message']` when it is a non-empty `String`;
  3. the Arabic fallback of the failure type.

| Status / error | Failure | Fallback key |
|---|---|---|
| 400, 422 | `BadRequestFailure` | `AppStrings.badRequest` |
| 401 | `UnauthorizedFailure` | `AppStrings.unauthorized` |
| 403 | `ForbiddenFailure` | `AppStrings.forbidden` |
| 404 | `NotFoundFailure` | `AppStrings.notFound` |
| 409 | `ConflictFailure` | `AppStrings.conflict` |
| 500–599 | `ServerFailure` | `AppStrings.internalServerError` |
| `DioExceptionType.connectionTimeout`, `sendTimeout`, `receiveTimeout` | `TimeoutFailure` | `AppStrings.timeout` |
| `DioExceptionType.connectionError` | `NoInternetConnectionFailure` | `AppStrings.noInternetConnection` |
| Other `DioException` / `FormatException` / anything | `UnknownFailure` | `AppStrings.unknownError` |

- **Failure fields**: every failure carries `statusCode` when a response exists.
- **Logging**: `NetworkLogger` runs in `kDebugMode` only.
- **Fallback texts**: these are not in the original, which shows server messages only, so
  they are new keys in the Errors region. The single exception is the original load fallback
  "تعذر تحميل البيانات", which is reused as `AppStrings.loadFailed`.
