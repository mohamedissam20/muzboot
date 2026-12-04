import 'dart:io';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/media_failures/media_failures.dart';
import 'package:shopping/user/core/features/user_profile/data/models/profile_image_data_model.dart';
import 'package:shopping/user/core/features/user_profile/data/data_source/local/local_data_source_implementation.dart';

void main() {
  late Directory temporaryDirectory;
  late LocalDataSourceImplementation dataSource;

  setUp(() async {
    temporaryDirectory = await Directory.systemTemp.createTemp(
      'supabase_auth_profile_test_',
    );
    dataSource = LocalDataSourceImplementation();
  });

  tearDown(() async {
    if (await temporaryDirectory.exists()) {
      await temporaryDirectory.delete(recursive: true);
    }
  });

  group('Profile image local data source', () {
    test(
      'reads supported PNG bytes and returns the matching extension',
      () async {
        final File imageFile = File('${temporaryDirectory.path}/avatar.png');
        await imageFile.writeAsBytes(Uint8List.fromList(<int>[1, 2, 3]));

        final Either<Failure, ProfileImageDataModel> result = await dataSource
            .readProfileImage(imagePath: imageFile.path, mimeType: 'image/png');

        expect(result.isRight(), isTrue);
        expect(
          result
              .getOrElse(() => throw StateError('Expected image bytes'))
              .extension,
          'png',
        );
        expect(
          result
              .getOrElse(() => throw StateError('Expected image bytes'))
              .bytes,
          <int>[1, 2, 3],
        );
      },
    );

    test('rejects a MIME type outside JPEG, PNG, and WebP', () async {
      final Either<Failure, ProfileImageDataModel> result = await dataSource
          .readProfileImage(
            imagePath: '${temporaryDirectory.path}/avatar.gif',
            mimeType: 'image/gif',
          );

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(
          () => throw StateError('Expected media failure'),
        ),
        isA<MediaDecodeFailure>(),
      );
    });

    test('rejects a missing image file', () async {
      final Either<Failure, ProfileImageDataModel> result = await dataSource
          .readProfileImage(
            imagePath: '${temporaryDirectory.path}/missing.png',
            mimeType: 'image/png',
          );

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(
          () => throw StateError('Expected media failure'),
        ),
        isA<MediaDecodeFailure>(),
      );
    });

    test('rejects an empty image file', () async {
      final File imageFile = File('${temporaryDirectory.path}/empty.png');
      await imageFile.writeAsBytes(<int>[]);

      final Either<Failure, ProfileImageDataModel> result = await dataSource
          .readProfileImage(imagePath: imageFile.path, mimeType: 'image/png');

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(
          () => throw StateError('Expected media failure'),
        ),
        isA<MediaFailure>(),
      );
    });

    test('rejects a file larger than the five MiB limit', () async {
      final File imageFile = File('${temporaryDirectory.path}/large.png');
      await imageFile.writeAsBytes(
        List<int>.filled(
          LocalDataSourceImplementation.maximumImageBytes + 1,
          0,
        ),
      );

      final Either<Failure, ProfileImageDataModel> result = await dataSource
          .readProfileImage(imagePath: imageFile.path, mimeType: 'image/png');

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(
          () => throw StateError('Expected media failure'),
        ),
        isA<MediaFailure>(),
      );
    });
  });
}
