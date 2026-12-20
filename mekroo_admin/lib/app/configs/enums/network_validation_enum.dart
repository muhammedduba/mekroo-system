/// Verdict of the server rules (`route.ts`) on a `{revision, data}` body.
enum NetworkValidationEnum {
  valid,

  /// Zod schema failure → 400 "تعذر حفظ البيانات، تحقق من الحقول وأعد المحاولة"
  invalidFields,

  /// Duplicate ids, unknown city or active route under two points → 400 "تحقق من المدن ونقاط المسارات النشطة"
  invalidIntegrity,
}
