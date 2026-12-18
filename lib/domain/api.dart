import 'visit.dart';

abstract interface class VisitApi {
  Future<Receipt> upload(Visit visit);
}

class UploadFailure implements Exception {
  const UploadFailure(this.code, {this.permanent = false, this.wait});
  final String code;
  final bool permanent;
  final Duration? wait;
}
