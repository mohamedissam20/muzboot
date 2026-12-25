import 'package:shopping/user/modules/application/data/data_source/local/application_local_data_source_abstraction.dart';
import 'package:shopping/user/modules/application/data/data_source/remote/application_remote_data_source_abstraction.dart';
import 'package:shopping/user/modules/application/domain/repository_abstraction/application_repository_abstraction.dart';

class ApplicationRepositoryImplementation
    implements ApplicationRepositoryAbstraction {
  final ApplicationLocalDataSourceAbstraction
  applicationLocalDataSourceAbstraction;
  final ApplicationRemoteDataSourceAbstraction
  applicationRemoteDataSourceAbstraction;

  const ApplicationRepositoryImplementation({
    required this.applicationLocalDataSourceAbstraction,
    required this.applicationRemoteDataSourceAbstraction,
  });
}
