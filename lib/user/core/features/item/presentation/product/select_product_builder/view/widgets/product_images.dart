import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shopping/user/core/features/item/presentation/widgets/images_builder/view/images_builder.dart';

class ProductImages extends StatelessWidget {
  final List<String> images;
  const ProductImages({super.key, required this.images});

  @override
  Widget build(BuildContext context)=> ImagesBuilder(images: images);
}
