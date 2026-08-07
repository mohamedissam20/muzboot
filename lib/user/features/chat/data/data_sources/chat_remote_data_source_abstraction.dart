import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/failures/failure.dart';

abstract class ChatRemoteDataSourceAbstraction {
  Future<Either<Failure, Response>> listen();
}