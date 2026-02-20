import 'failure_abstract_class.dart';

class FileSystemFailure extends Failure{
  const FileSystemFailure(super.message);
}

class FormatFailure extends Failure{
  const FormatFailure(super.message);
}