import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/features/brands/domain/use_cases/get_brands_use_case.dart';
import 'package:shopping/user/features/brands/presentation/controller/brands_states.dart';

import '../../../home/domain/entities/partition_entity.dart';
import '../../domain/entities/brand_entity.dart';
import 'handlers/brands_handler.dart';

class BrandsCubit extends Cubit<BrandsStates> {
  final GetBrandsUseCase getBrandsUseCase;

  late final BrandsHandler brandsHandler;

  BrandsCubit({required this.getBrandsUseCase}) : super(BrandsStates.initial()) {
    brandsHandler = BrandsHandler(
      this,
      getBrandsUseCase: getBrandsUseCase,
    );
  }

  CancelToken? getBrandsCancelToken;

  @override
  void emit(BrandsStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    brandsHandler.dispose();
    await super.close();
  }

  List<BrandEntity> brands = [];

  Future<void> getBrands({required PartitionEntity partitionEntity}) =>
      brandsHandler.getBrands(partitionEntity: partitionEntity);
}
