abstract class ServerEndPoints {
  static const String usersCollection = 'USERS';
  static const String userProfileEndPoint = '$supabaseBaseUrl/functions/v1/user-profile';
  static const String bannersCollection = 'banners';
  static const String partitionsCollection = 'partitions';
  static const String brandsCollection = 'partition_brands';
  static const String categoriesCollection = 'partition_brand_categories';
  static const String productsCollection = 'partition_brand_category_products';
  static const String topRatedCollection = 'top_rated';
  static const String likesCollection = 'liked_products';
  static const String cartCollection = 'cart_items';
  static const String conversationsCollection = 'conversations';
  static const String projectId = 'furniture-1a005';
  static const String supabaseBaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseBucketName = String.fromEnvironment('SUPABASE_BUCKET_NAME');
  static const String storedApiKey = String.fromEnvironment('API_KEY');
  static const String productImageEndPoint = "product_image_end_point";
  static const String userImageEndPoint = "users_images";
  static const String userImageFolder = "profile_picture";
  static const String partitionsImagesFolder = "partitions_images";
  static const String brandsImagesFolder = "brands_images";
  static const String brandMainImageFolder = "brands_main_image";
  static const String brandCoverImageFolder = "brands_cover_image";
}
