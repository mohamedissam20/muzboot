import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/admin/features/create_brand/data/data_source/create_brand_remote_data_source_abstraction.dart';
import 'package:shopping/shared/network_services/get_partition_brands_emails_helper.dart';
import 'package:shopping/shared/network_services/get_partition_brands_names_helper.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/failures/failure_mapper.dart';
import '../../../../../shared/network_services/create_brand_helper.dart';
import '../../../../../shared/network_services/get_partition_brands_phones_helper.dart';
import '../../../../../shared/shared_entities_and_models/brand/brand_model.dart';
import '../../../../../shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_model.dart';

class CreateBrandRemoteDataSourceImplementation extends CreateBrandRemoteDataSourceAbstraction{
  final CreateBrandHelper createBrandHelper;
  final GetPartitionBrandsNamesHelper getPartitionBrandsNamesHelper;
  final GetPartitionBrandsEmailsHelper getPartitionBrandsEmailsHelper;
  final GetPartitionBrandsPhonesHelper getPartitionBrandsPhonesHelper;

  CreateBrandRemoteDataSourceImplementation({
    required this.createBrandHelper,
    required this.getPartitionBrandsNamesHelper,
    required this.getPartitionBrandsEmailsHelper,
    required this.getPartitionBrandsPhonesHelper,
  });

  @override
  Future<LoginOrSignUpResultModel> createBrand({required BrandModel brandModel,required String password, required File mainImage, required File coverImage, required CancelToken cancelToken})async {
    final Either<Failure, LoginOrSignUpResultModel> result = await createBrandHelper.createBrand(brandModel: brandModel, password: password, image: mainImage, coverImage: coverImage, cancelToken: cancelToken);

    return result.fold(
          (Failure failure) => throw FailureMapper.toException(failure),
          (LoginOrSignUpResultModel loginOrSignUpResultModel) => loginOrSignUpResultModel,
    );
  }

  @override
  Future<List<String>> getPartitionBrandsEmails({required String partitionId, required CancelToken cancelToken})async {
    final Either<Failure, List<String>> result = await getPartitionBrandsEmailsHelper.getPartitionBrandsEmails(partitionId: partitionId, cancelToken: cancelToken);

    return result.fold(
          (Failure failure) => throw FailureMapper.toException(failure),
          (List<String> partitionBrandsEmails) => partitionBrandsEmails,
    );
  }

  @override
  Future<List<String>> getPartitionBrandsNames({required String partitionId, required CancelToken cancelToken})async {
    final Either<Failure, List<String>> result = await getPartitionBrandsNamesHelper.getPartitionBrandsNames(partitionId: partitionId, cancelToken: cancelToken);

    return result.fold(
          (Failure failure) => throw FailureMapper.toException(failure),
          (List<String> partitionBrandsNames) => partitionBrandsNames,
    );
  }

  @override
  Future<List<String>> getPartitionBrandsPhones({required String partitionId, required CancelToken cancelToken})async {
    final Either<Failure, List<String>> result = await getPartitionBrandsPhonesHelper.getPartitionBrandsPhones(partitionId: partitionId, cancelToken: cancelToken);

    return result.fold(
          (Failure failure) => throw FailureMapper.toException(failure),
          (List<String> partitionBrandsPhones) => partitionBrandsPhones,
    );
  }
}