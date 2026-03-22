import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/admin/features/create_brand/domain/use_cases/create_brand_use_case.dart';
import 'package:shopping/admin/features/create_brand/domain/use_cases/get_partition_brands_names_use_case.dart';
import 'package:shopping/admin/features/create_brand/presentation/controller/create_brand_states.dart';
import 'package:shopping/shared/app_constants.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/brand/brand_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_entity.dart';
import 'package:shopping/shared/toast/toast.dart';

import '../../domain/use_cases/get_partition_brands_emails_use_case.dart';
import '../../domain/use_cases/get_partition_brands_phones_use_case.dart';

class CreateBrandCubit extends Cubit<CreateBrandStates> {
  final CreateBrandUseCase createBrandUseCase;
  final GetPartitionBrandsNamesUseCase getPartitionBrandsNamesUseCase;
  final GetPartitionBrandsEmailsUseCase getPartitionBrandsEmailsUseCase;
  final GetPartitionBrandsPhonesUseCase getPartitionBrandsPhonesUseCase;

  CreateBrandCubit({required this.createBrandUseCase, required this.getPartitionBrandsNamesUseCase, required this.getPartitionBrandsEmailsUseCase, required this.getPartitionBrandsPhonesUseCase}) : super(CreateBrandStates.initial());

  CancelToken? createBrandCancelToken;
  CancelToken? getPartitionBrandsNamesCancelToken;
  CancelToken? getPartitionBrandsEmailsCancelToken;
  CancelToken? getPartitionBrandsPhonesCancelToken;

  @override
  Future<void> close() {
    createBrandCancelToken?.cancel();
    getPartitionBrandsNamesCancelToken?.cancel();
    getPartitionBrandsEmailsCancelToken?.cancel();
    getPartitionBrandsPhonesCancelToken?.cancel();
    return super.close();
  }

  @override
  void emit(CreateBrandStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  final List<String> partitionBrandsNames = [];
  final List<String> partitionBrandsEmails = [];
  final List<String> partitionBrandsPhones = [];

  Future<void> start({required String partitionId}) async {
    emit(state.copyWith(startLoading: Loading()));

    Failure? anyFailure;

    await Future.wait([getPartitionBrandsNames(partitionId: partitionId, setFailure: (f) => anyFailure ??= f), getPartitionBrandsEmails(partitionId: partitionId, setFailure: (f) => anyFailure ??= f), getPartitionBrandsPhones(partitionId: partitionId, setFailure: (f) => anyFailure ??= f)]);

    if (anyFailure != null) {
      return emit(state.copyWith(startLoading: FailureLoading(anyFailure!.message)));
    }

    emit(state.copyWith(startLoading: SuccessfulLoading()));
  }

  Future<void> getPartitionBrandsNames({required String partitionId, required void Function(Failure) setFailure}) async {
    getPartitionBrandsNamesCancelToken?.cancel();
    getPartitionBrandsNamesCancelToken = CancelToken();
    partitionBrandsNames.clear();
    final Either<Failure, List<String>> getPartitionBrandsNamesResult = await getPartitionBrandsNamesUseCase(partitionId: partitionId, cancelToken: getPartitionBrandsNamesCancelToken!);
    getPartitionBrandsNamesCancelToken?.cancel();
    if (getPartitionBrandsNamesResult.isLeft()) {
      final Failure failure = getPartitionBrandsNamesResult.swap().getOrElse(() => throw Exception());
      setFailure(failure);
    } else {
      final List<String> partitionBrandsNamesResult = getPartitionBrandsNamesResult.getOrElse(() => throw Exception());
      partitionBrandsNames.addAll(partitionBrandsNamesResult);
    }
  }

  Future<void> getPartitionBrandsEmails({required String partitionId, required void Function(Failure) setFailure}) async {
    getPartitionBrandsEmailsCancelToken?.cancel();
    getPartitionBrandsEmailsCancelToken = CancelToken();
    partitionBrandsEmails.clear();
    final Either<Failure, List<String>> getPartitionBrandsEmailsResult = await getPartitionBrandsEmailsUseCase(partitionId: partitionId, cancelToken: getPartitionBrandsEmailsCancelToken!);
    getPartitionBrandsEmailsCancelToken?.cancel();
    if (getPartitionBrandsEmailsResult.isLeft()) {
      final Failure failure = getPartitionBrandsEmailsResult.swap().getOrElse(() => throw Exception());
      setFailure(failure);
    } else {
      final List<String> partitionBrandsEmailsResult = getPartitionBrandsEmailsResult.getOrElse(() => throw Exception());
      partitionBrandsEmails.addAll(partitionBrandsEmailsResult);
    }
  }

  Future<void> getPartitionBrandsPhones({required String partitionId, required void Function(Failure) setFailure}) async {
    getPartitionBrandsPhonesCancelToken?.cancel();
    getPartitionBrandsPhonesCancelToken = CancelToken();
    partitionBrandsPhones.clear();
    final Either<Failure, List<String>> getPartitionBrandsPhonesResult = await getPartitionBrandsPhonesUseCase(partitionId: partitionId, cancelToken: getPartitionBrandsPhonesCancelToken!);
    getPartitionBrandsPhonesCancelToken?.cancel();
    if (getPartitionBrandsPhonesResult.isLeft()) {
      final Failure failure = getPartitionBrandsPhonesResult.swap().getOrElse(() => throw Exception());
      setFailure(failure);
    } else {
      final List<String> partitionBrandsPhonesResult = getPartitionBrandsPhonesResult.getOrElse(() => throw Exception());
      partitionBrandsPhones.addAll(partitionBrandsPhonesResult);
    }
  }

  Future<void> submitBrand({required String partitionId,required BrandEntity brandEntity,required String password}) async {
    emit(state.copyWith(submitting: true));
    createBrandCancelToken?.cancel();
    createBrandCancelToken = CancelToken();
    final Either<Failure, LoginOrSignUpResultEntity> submitBrandDataResult = await createBrandUseCase.call(
      brandEntity: brandEntity,
      password: password,
      mainImage: state.mainImage!,
      coverImage: state.coverImage!,
      cancelToken: createBrandCancelToken!,
    );
    createBrandCancelToken?.cancel();
    if (submitBrandDataResult.isLeft()) {
      final Failure failure = submitBrandDataResult.swap().getOrElse(() => throw Exception());
      showToast(text: failure.message, state: ToastStates.error);
      return emit(state.copyWith(submitting: false));
    }
    else {
      emit(SuccessCreation(previousState: state));
    }
  }
}
