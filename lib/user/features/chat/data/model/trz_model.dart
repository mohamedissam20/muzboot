import 'package:shopping/user/features/chat/domain/entity/trz_entity.dart';

class TrzModel extends TrzEntity{
  const TrzModel({required super.trz,});

  factory TrzModel.fromJson(Map<String,dynamic> json){
    return TrzModel(
      trz: json['trz'] as bool,
    );
  }

  Map<String,dynamic> toJson(){
    return {
      'trz': trz,
    };
  }
}