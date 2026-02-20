import 'failure_abstract_class.dart';

class PlatformFailure extends Failure{
  final String code;
  PlatformFailure(super.message,{required this.code});
}

class MissingPluginFailure extends Failure{
  MissingPluginFailure(super.message);
}