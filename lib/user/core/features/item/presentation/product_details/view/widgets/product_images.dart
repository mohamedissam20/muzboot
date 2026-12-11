import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/image_carousel.dart';

class ProductImages extends StatelessWidget {
  final List<String> images;
  const ProductImages({super.key, required this.images});

  @override
  Widget build(BuildContext context) => ImageCarousel(images: images);
}
