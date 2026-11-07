/// Encodes each object-key segment without encoding the path separators.
String encodeStorageObjectPath(String path) =>
    path.split('/').map(Uri.encodeComponent).join('/');
