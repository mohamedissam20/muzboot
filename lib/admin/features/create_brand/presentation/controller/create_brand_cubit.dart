import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/admin/features/create_brand/presentation/controller/create_brand_states.dart';
import 'package:shopping/shared/shared_entities_and_models/partition/partition_entity.dart';

class CreateBrandCubit extends Cubit<CreateBrandStates> {
  CreateBrandCubit() : super(CreateBrandStates.initial());

  Future<void> start({required PartitionEntity partitionEntity}) async {}
}
