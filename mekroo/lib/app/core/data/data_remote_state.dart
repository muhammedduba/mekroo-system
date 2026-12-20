import 'package:mekroo/app/core/api/api_response.dart';

abstract class DataRemoteState<T> {
  final T data;
  final PagedList? pagedList;

  const DataRemoteState._({required this.data, this.pagedList});

  factory DataRemoteState.done({required T data, PagedList? pagedList}) =
      RemoteDoneState<T>;
}

class RemoteDoneState<T> extends DataRemoteState<T> {
  const RemoteDoneState({required super.data, super.pagedList}) : super._();
}
