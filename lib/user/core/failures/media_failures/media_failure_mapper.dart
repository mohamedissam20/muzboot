import '../failure.dart';
import 'media_failures.dart';

class MediaFailureMapper {
  static Failure fromPickerCancellation({Object? rawError, StackTrace? st}) {
    return MediaCancelledFailure(rawError: rawError, stackTrace: st);
  }
}
