import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/features/conversations/data/data_source/conversations_remote_data_source_abstraction.dart';

class ConversationsRemoteDataSourceImplementation implements ConversationsRemoteDataSourceAbstraction {
  final DioHelper dioHelper;

  ConversationsRemoteDataSourceImplementation({required this.dioHelper});

  @override
  Future<Either<Failure, Response<ResponseBody>>> listen({required String userId,required CancelToken cancelToken}){
    return dioHelper.stream(
      url: "https://furniture-1a005-default-rtdb.firebaseio.com/chats/conversationsByUser/$userId.json",
      accessToken: NoAccessToken(),
      options: Options(headers: {HttpHeaders.acceptHeader: "text/event-stream"}),
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<Failure, Response<ResponseBody>>> listenToConversation({required String conversationId, required CancelToken cancelToken}) {
    return dioHelper.stream(
      url: "https://furniture-1a005-default-rtdb.firebaseio.com/chats/conversations/$conversationId.json",
      accessToken: NoAccessToken(),
      options: Options(headers: {HttpHeaders.acceptHeader: "text/event-stream"}),
      cancelToken: cancelToken,
    );
  }



  // @override
  // Future<Either<Failure, Response>> switchMethod({required Map<String,dynamic> data}) {
  //   return dioHelper.patch(
  //     url: "https://furniture-1a005-default-rtdb.firebaseio.com/.json",
  //     accessToken: NoAccessToken(),
  //     data: data,
  //   );
  // }

}
