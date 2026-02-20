import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/admin/features/submit_offer/presentation/controller/submit_offer_states.dart';

import '../../domain/use_cases/get_brand_offers_names_use_case.dart';
import '../../domain/use_cases/submit_offer_use_case.dart';

class SubmitOfferCubit extends Cubit<SubmitOfferStates>{
  final GetBrandOffersNamesUseCase getBrandOffersNamesUseCase;
  final SubmitOfferUseCase submitOfferUseCase;
  SubmitOfferCubit({
    required this.getBrandOffersNamesUseCase,
    required this.submitOfferUseCase,
  }) : super(SubmitOfferStates.initial());

  @override
  void emit(SubmitOfferStates state) {
    if(isClosed) return;
    super.emit(state);
  }

  CancelToken? getBrandOffersNamesCancelToken;
  CancelToken? submitOfferCancelToken;

  @override
  Future<void> close() {
    getBrandOffersNamesCancelToken?.cancel();
    submitOfferCancelToken?.cancel();
    return super.close();
  }



}