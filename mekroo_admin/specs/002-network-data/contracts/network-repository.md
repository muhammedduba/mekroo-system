# Contract: NetworkRepository

```dart
abstract class NetworkRepository {
  /// GET /api/network → {data: Network | null, revision}
  Future<Either<Failure, NetworkSnapshotModel>> getNetwork();

  /// PUT /api/network {data, revision} → {revision: revision + 1}
  Future<Either<Failure, int>> saveNetwork(NetworkModel data, int revision);
}
```

## Server-equivalent behavior (both implementations)

| Situation | Result |
|---|---|
| GET with nothing saved | `Right(NetworkSnapshotModel(data: null, revision: 0))` |
| GET with a saved network | `Right(snapshot(data, revision))` |
| Not signed in | `Left(UnauthorizedFailure('يرجى تسجيل الدخول'))` (GET and PUT) |
| PUT from another origin | `Left(ForbiddenFailure('طلب غير مسموح'))` |
| PUT schema violation | `Left(BadRequestFailure('تعذر حفظ البيانات، تحقق من الحقول وأعد المحاولة'))` |
| PUT integrity violation | `Left(BadRequestFailure('تحقق من المدن ونقاط المسارات النشطة'))` |
| PUT with revision 0 and nothing stored | stored; `Right(1)` |
| PUT with revision 0 and something stored | `Left(ConflictFailure('تغيرت البيانات في نافذة أخرى. أعد تحميل الصفحة قبل الحفظ.'))` |
| PUT with revision equal to the stored one | stored; `Right(revision + 1)` |
| PUT with any other revision | `Left(ConflictFailure(...same message))` |

## NetworkFakeRepository extras (debug/test only)

- `seed(NetworkModel data, int revision)`: preloads a saved network.
- `simulateConflict = true`: the next saves answer 409.
- `failure = UnauthorizedFailure(...)`: every call answers this failure until it is
  cleared.
- Latency: `AppConstants.duration300` on every call.

## NetworkApiRepository

- Uses `ApiProvider.get(url: AppUrls.network)` and
  `ApiProvider.put(url: AppUrls.network, data: {'data': data.toJson(), 'revision': revision})`.
- Success: `{data, revision}` → snapshot; `{revision}` → int.
- A malformed success body (not JSON, or the wrong shape) gives
  `Left(UnknownFailure(message: 'تعذر تحميل البيانات'))`.
- Failures come from the 001 mapping and carry the server's `error`.
