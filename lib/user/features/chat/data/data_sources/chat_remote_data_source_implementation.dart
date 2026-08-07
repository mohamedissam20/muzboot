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
  Future<Either<Failure, Response>> listen() async {
    return await dioHelper.stream(
      url: "https://furniture-1a005-default-rtdb.firebaseio.com/",
      accessToken: NoAccessToken(),
      options: Options(headers: {HttpHeaders.acceptHeader: "text/event-stream"}),
    );
  }
}
