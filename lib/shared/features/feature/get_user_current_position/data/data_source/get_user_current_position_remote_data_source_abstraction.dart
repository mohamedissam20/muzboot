import 'package:geolocator/geolocator.dart';

abstract class GetUserCurrentPositionRemoteDataSourceAbstraction {
  Future<Position> getUserCurrentPosition();
}
