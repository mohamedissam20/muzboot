import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/admin/features/create_brand/data/data_source/create_brand_remote_data_source_abstraction.dart';
import 'package:shopping/admin/features/create_brand/domain/repository_abstraction/create_brand_repository_abstraction.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/brands/domain/entities/brand_entity.dart';
import 'package:shopping/user/features/brands/data/models/brand_model.dart';

import '../../../../../user/core/failures/failure_mapper.dart';

class CreateBrandRepositoryImplementation
    extends CreateBrandRepositoryAbstraction {
  final CreateBrandRemoteDataSourceAbstraction remoteDataSourceAbstraction;
  CreateBrandRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
  });
}
