import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/features/chat/data/data_sources/chat_remote_data_source_abstraction.dart';

class ChatRemoteDataSourceImplementation implements ChatRemoteDataSourceAbstraction {
  final DioHelper dioHelper;

  ChatRemoteDataSourceImplementation({required this.dioHelper});

  @override
  Future<Either<Failure, Response<ResponseBody>>> listen(){
    return dioHelper.stream(
      url: "https://furniture-1a005-default-rtdb.firebaseio.com/.json",
      accessToken: NoAccessToken(),
      options: Options(headers: {HttpHeaders.acceptHeader: "text/event-stream"}),
    );
  }

  @override
  Future<Either<Failure, Response>> switchMethod({required Map<String,dynamic> data}) {
    return dioHelper.patch(
      url: "https://furniture-1a005-default-rtdb.firebaseio.com/.json",
      accessToken: NoAccessToken(),
      data: data,
    );
  }

}
