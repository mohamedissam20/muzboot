import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'forget_password_email_states.dart';

class ForgetPasswordEmailCubit extends Cubit<ForgetPasswordEmailStates> {

  ForgetPasswordEmailCubit() : super(ForgetPasswordEmailStates.initial());

  GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController controller = TextEditingController();
  FocusNode focusNode = FocusNode();
  bool shake = false;

  bool isFirstTime = true;

  bool? isExistsEmail;

  @override
  void emit(ForgetPasswordEmailStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() {
    controller.dispose();
    focusNode.dispose();
    return super.close();
  }

  void onFieldChange(){
    isExistsEmail = true;
    if(!isFirstTime)
    {
      if(formKey.currentState != null)
      {
        if(formKey.currentState!.validate())
        {
          emit(
            state.copyWith(
              isValidField: true,
            ),
          );
        }
        else{
          emit(
            state.copyWith(
              isValidField: false,
            ),
          );
        }
      }
    }
  }

  void onSubmitInvalidForm() {
    if(isFirstTime) isFirstTime = false;

    shake = true;
    emit(
      state.copyWith(
        isValidField: false,
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      shake = false;
    });
  }

  // void onFieldSubmitted({required FocusNode? nextFocus,required BuildContext context}){
  //
  //   isExistsEmail = false;
  //
  //   if(formKey.currentState != null)
  //   {
  //     if(formKey.currentState!.validate()){
  //       nextFocus == null ?
  //       FocusScope.of(context).unfocus()
  //           :
  //       FocusScope.of(context).requestFocus(nextFocus);
  //     }
  //     else {
  //       onSubmitInvalidForm();
  //     }
  //   }
  // }
}