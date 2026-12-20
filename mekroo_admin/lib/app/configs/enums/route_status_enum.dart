/// `Line.status`: a draft route, or an active one (needs at least two points).
enum RouteStatusEnum {
  draft,
  active;

  static RouteStatusEnum fromJson(String value) => RouteStatusEnum.values.byName(value);

  String toJson() => name;

  bool get isActive => this == RouteStatusEnum.active;
}
