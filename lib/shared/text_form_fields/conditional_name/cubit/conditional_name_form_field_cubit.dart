import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:shopping/shared/text_form_fields/conditional_name/cubit/conditional_name_form_field_states.dart';

class ConditionalNameFormFieldCubit extends Cubit<ConditionalNameFormFieldStates> {

  ConditionalNameFormFieldCubit() : super(ConditionalNameFormFieldStates.initial());

  GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController controller = TextEditingController();
  FocusNode focusNode = FocusNode();
  bool shake = false;

  bool isFirstTime = true;

  bool? isExistsName;

  @override
  void emit(ConditionalNameFormFieldStates state) {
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
    isExistsName = false;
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