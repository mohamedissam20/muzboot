# ملحق المصدر الحرفي

> لقطة تاريخية لمصدر مستودع `shopping` أُعدت في 1 ديسمبر 2026. لا تتضمن تعديلات Login/Create account اللاحقة في 2 ديسمبر؛ السلوك الحالي موضح في [الدليل العربي الكامل](AUTH_PROFILE_COMPLETE_GUIDE_AR.md)، والملفات الحالية تحت `lib/`. ملفات Dart وSQL الجديدة أدناه كما كانت في تاريخ اللقطة، ثم فرق الملفات القائمة في commit `2b45fb7` مقارنة بأبيه.

## طريقة استخدام الملحق

- ملفات Dart وSQL أدناه منسوخة من working tree بعد مراجعة التنفيذ. النص داخل code fence هو محتوى الملف؛ عنوان القسم يحدد مساره.
- جدول SHA-256 يساعد على مقارنة النسخة الموثقة بالملف الموجود في المستودع. تغيّر الملف لاحقًا يعني أن اللقطة تحتاج تحديثًا.
- قسم الفروق يثبت التغييرات على ملفات التطبيق والمنصات الموجودة قبل تنفيذ Auth/Profile.
- في كتلة الفروق، الرمز `␠` يمثل مسافة أو tab كانت في نهاية السطر الأصلي؛ أظهرناها بهذه الصورة كي تبقى مرئية ولا تتحول إلى whitespace مخفي في Markdown. ملفات المصدر الأصلية لا تتغير بهذا العرض.

## بصمات الملفات الجديدة

| الملف | الأسطر | SHA-256 |
|---|---:|---|
| `lib/user/features/authentication/account_access/data/data_source/local/local_data_source_abstraction.dart` | 14 | `1ec864f303d8d211d7bd0407ea8840f8e06b28ea843ada70b957bb384edfa1d2` |
| `lib/user/features/authentication/account_access/data/data_source/local/local_data_source_implementation.dart` | 139 | `cadc088b2b39bda5be56da674803c22e86f1daece747e271eb4db06e20abd710` |
| `lib/user/features/authentication/account_access/data/data_source/local/oauth_callback_data_source.dart` | 24 | `d41d4dfbd54da3d5cc4ad88ab17ece349cee745fafb8c211f5bad4966e8679d6` |
| `lib/user/features/authentication/account_access/data/data_source/remote/remote_data_source_abstraction.dart` | 63 | `ce5d64328f12c79773a2719d1f1b0f6edc241ba814a4d387491b0aa09d44e8e6` |
| `lib/user/features/authentication/account_access/data/data_source/remote/remote_data_source_implementation.dart` | 309 | `812dfeeeab4dd5d6972bcfd76e5602ae3d8d8aec0a919166999a26315c86ab9d` |
| `lib/user/features/authentication/account_access/data/data.dart` | 8 | `4be1cb03ecf4a3587e6ab1e8cc50ff184f014990fd5e57cf2d2e5ef3fe79f879` |
| `lib/user/features/authentication/account_access/data/models/oauth_transaction_model.dart` | 10 | `73957c67a8d76159085b4606b57a567cb14b7554ef36bd8fb6e048cbdd474593` |
| `lib/user/features/authentication/account_access/data/repository_implementation/account_access_repository_implementation.dart` | 262 | `1f6617e04ce5818fdf76c12e93a405914ae9dad6c66c2aa203e9b0a56c9e48f8` |
| `lib/user/features/authentication/account_access/domain/domain.dart` | 19 | `d827b146edf23b8ba30eb41b508e4f9629f8d557fe6fd74d349e6300d4131b24` |
| `lib/user/features/authentication/account_access/domain/entities/account_access_entities.dart` | 84 | `556c19c8d0ac4efba7d30e20404ec9297c809d68d996ea08edc0817e5aa8dcdc` |
| `lib/user/features/authentication/account_access/domain/entities/relied_supabase_session_entity.dart` | 2 | `3ba93da8eca949ffcfe72016b9301949603cac66edd835d91a7dbc43e80af1c7` |
| `lib/user/features/authentication/account_access/domain/entities/relied_user_profile_entities.dart` | 3 | `782ac4f3e4fb07f12ee2c5d057c0583077a660a5e2f9bd62f284e08131900b2a` |
| `lib/user/features/authentication/account_access/domain/repository_abstraction/account_access_repository_abstraction.dart` | 62 | `3636096d46d10a1817b69b61f570558f6f62d7d14924927de6e05b7f1c526882` |
| `lib/user/features/authentication/account_access/domain/repository_abstraction/oauth_callback_stream_abstraction.dart` | 9 | `102876ce3d64fbc7405cd8706bc5573af977d3f726fe1ceade81f7f2e3d81282` |
| `lib/user/features/authentication/account_access/domain/repository_abstraction/relied_repositories.dart` | 3 | `f4becc0c6de3d05d4248daed4b879852ac60792d104d4cfa76c7e468874e25ab` |
| `lib/user/features/authentication/account_access/domain/repository_abstraction/relied_supabase_session_repository.dart` | 2 | `366e51a5fc8490be159a2be7bd64fc67ccb9bf7991e2ea83c7a53f6a85c50c24` |
| `lib/user/features/authentication/account_access/domain/repository_abstraction/relied_user_profile_repository.dart` | 2 | `9956ad8a9497a05949e8fbd0712125b25ab0944ae0dee2ff25061b959287c897` |
| `lib/user/features/authentication/account_access/domain/use_cases/cancel_oauth_sign_in_use_case.dart` | 13 | `57027b2c474975770bf301b179701397c415968f736a1d0088faeef3a2341678` |
| `lib/user/features/authentication/account_access/domain/use_cases/complete_oauth_sign_in_use_case.dart` | 83 | `1fea2c737f5a029066833929ba0ca25a0a2dbbc23477024e6d6c9de8cfc11541` |
| `lib/user/features/authentication/account_access/domain/use_cases/complete_password_recovery_use_case.dart` | 141 | `630aac48c7f623ba2e40b17b1a171fe4c9e5235615b381aa3f181f66527995d4` |
| `lib/user/features/authentication/account_access/domain/use_cases/request_password_recovery_use_case.dart` | 54 | `3e53ba9ca81326978ed41f958518a072d3332f35243cd80e8f4cba7f2875a9a4` |
| `lib/user/features/authentication/account_access/domain/use_cases/request_phone_otp_use_case.dart` | 41 | `375aaab86a36a7824c3f6715a76ad82240a9d0bfe52c123e63aad90a7d01d174` |
| `lib/user/features/authentication/account_access/domain/use_cases/resend_verification_code_use_case.dart` | 22 | `f0c37ba1cc8c3091d2c06abbd88f39ee520ddeff526418528871ef4515f9607b` |
| `lib/user/features/authentication/account_access/domain/use_cases/restore_account_access_use_case.dart` | 68 | `ec8f1380115cbf1048065a144449c5b53a631d18a644027f577d3ae34ac634bb` |
| `lib/user/features/authentication/account_access/domain/use_cases/sign_in_with_email_password_use_case.dart` | 98 | `191f5525810eb69e80ac973f3a01c43e593b6ab052d85a7ad398f8da3382ecf2` |
| `lib/user/features/authentication/account_access/domain/use_cases/sign_out_account_use_case.dart` | 17 | `7fe834e5bb029362a4eeb1bf8c9d68d48d548675556b7c66c51cc9e5e38bdceb` |
| `lib/user/features/authentication/account_access/domain/use_cases/sign_up_with_email_use_case.dart` | 50 | `7c421afec665b6053fe7d733b9b13c98628e2b1c59d856e36f48c74081f2e29f` |
| `lib/user/features/authentication/account_access/domain/use_cases/start_oauth_sign_in_use_case.dart` | 19 | `2693eca6e8beba9d18e3f7fb12af8c25cf8ae22583301cf382ab267e1bb64853` |
| `lib/user/features/authentication/account_access/domain/use_cases/verify_account_code_use_case.dart` | 96 | `35599b69460277516d65fa6db20edace3cf9d4099a31f84656346649530fd6fb` |
| `lib/user/features/authentication/account_access/feature_dependency_injection.dart` | 221 | `4963b1bed6f131c7a2c23da097ee3f9107e13599fe55ded6f6f46a5d960d314e` |
| `lib/user/features/authentication/account_access/feature.dart` | 5 | `0e230f7f929c9c23967aa54c371a8c0b9353605e598626437d7c1749de9f1dba` |
| `lib/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart` | 260 | `7aa9f69de794811e427c7015afc790b013e5bfcb9e808c97e9aa01ed40a9d093` |
| `lib/user/features/authentication/account_access/presentation/controller/account_access_states.dart` | 93 | `69323f6c30fc410ac371633605eb57e25313abc2fbec13bb74d8e9d28bad5e45` |
| `lib/user/features/authentication/account_access/presentation/controller/handlers/authentication_flow_handler.dart` | 224 | `d334507e5a9726eb6bc49c23509789bd6739b3e39a78265f8e0af4fd2fb4cace` |
| `lib/user/features/authentication/account_access/presentation/controller/handlers/oauth_access_handler.dart` | 149 | `4a8b33417568ec214ce9a58e1b83b11bf3014f0e432a462989002f782c9e6653` |
| `lib/user/features/authentication/account_access/presentation/controller/handlers/password_recovery_handler.dart` | 105 | `171aae7d6c1273362abf3e047fcab2180fe9f2d0f74c081f6f4a01c810c4a98f` |
| `lib/user/features/authentication/account_access/presentation/controller/handlers/session_access_handler.dart` | 101 | `daec20122fb930f1301bf99b0c88b1c00f95d2337f6e6fcf6d2b6a20ba0969d9` |
| `lib/user/features/authentication/account_access/presentation/presentation.dart` | 6 | `bde8eda71d78e0967a66bea5e13129d7bb0c699b4f500b6813ad5da109515927` |
| `lib/user/features/authentication/account_access/presentation/screen/account_access_screen.dart` | 504 | `842827b87de3b7a93d569572590ab26e3dba9543517fa7f404b5ffc3caba30f1` |
| `lib/user/features/authentication/account_access/presentation/screen/auth_gate_screen.dart` | 46 | `275cf48b64be2f14d1a08ab767a58f7da20067730bd9c1a4c13ec954f57f610f` |
| `lib/user/features/authentication/account_access/presentation/screen/supabase_home_screen.dart` | 131 | `42f73526a2a6e3e099a32f63e305ee586627c8da5b15906ade82a3c8420c032f` |
| `lib/user/features/authentication/account_access/presentation/screen/verification_screen.dart` | 255 | `aeb0eb19f15182893513c29202455c595d967657bc2c4bf9d7a30c67cba16899` |
| `lib/user/features/authentication/supabase_session_management/data/data_source/local/local_data_source_abstraction.dart` | 13 | `62d3c2f238570e149eb51c0bf98c5d1f03f9fafccaca0abff4ca78da50d8291a` |
| `lib/user/features/authentication/supabase_session_management/data/data_source/local/local_data_source_implementation.dart` | 56 | `6e9bbdd1cb004542428ece27d8672e5e7c87e16e87cb80728838d475e3fb003c` |
| `lib/user/features/authentication/supabase_session_management/data/data_source/remote/remote_data_source_abstraction.dart` | 17 | `59047ee3631f7f1bfc5295ac292646db73571daeabcb16318e3ccd95eca27ff7` |
| `lib/user/features/authentication/supabase_session_management/data/data_source/remote/remote_data_source_implementation.dart` | 88 | `14e61dbdf4ed12cc2043e10209eb04287723d1ca205a2e9652f7eef80b5a4303` |
| `lib/user/features/authentication/supabase_session_management/data/data.dart` | 7 | `b38988a28b7d845c85092692db5c666cab31a337f2ccbdb25090e081dbb8f692` |
| `lib/user/features/authentication/supabase_session_management/data/models/supabase_session_model.dart` | 85 | `8afee75d7335ca71250bdae22207ea362a84af7e7fff33693c76d75c81d58f65` |
| `lib/user/features/authentication/supabase_session_management/data/repository_implementation/supabase_session_repository_implementation.dart` | 278 | `8d08a2744ce000ef71f84dd9fbc2ec4bb7b40b12704a77547e3e32cda56bd721` |
| `lib/user/features/authentication/supabase_session_management/domain/domain.dart` | 4 | `6a234770ef2eaa5b72f1debce21bc7403cd6e284ab884ed6db7e24be1c1cf20d` |
| `lib/user/features/authentication/supabase_session_management/domain/entities/supabase_logout_result_entity.dart` | 11 | `2e795f6fcdd2484e830bb3bc8fa7b1ad82a2372d0bba0452b72a048e15200425` |
| `lib/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart` | 31 | `8aa8784b2fe2e2f927553969ded8245013068187fcd3a7a48cc55f2abe816559` |
| `lib/user/features/authentication/supabase_session_management/domain/repository_abstraction/supabase_session_repository_abstraction.dart` | 29 | `a8096c0284ba0f30f6b85d8a9f033dd691c518dd211e548c3f991b51032111e4` |
| `lib/user/features/authentication/supabase_session_management/feature_dependency_injection.dart` | 37 | `57c64a42e78061397d65890d777f66cd908b43f94b876682b8c6f7b6e383b8df` |
| `lib/user/features/authentication/supabase_session_management/feature.dart` | 4 | `acfef999d692e08afe9ca24ab041493d1e0046f5d797ab90734cd470c0131ef3` |
| `lib/user/core/features/user_profile/data/data_source/local/local_data_source_abstraction.dart` | 11 | `67a53ed104c5294e763cbc8872dae2702389795bd9f852fe8dca8a15bccb8273` |
| `lib/user/core/features/user_profile/data/data_source/local/local_data_source_implementation.dart` | 69 | `b00ffc4a1e04d7f3d1689af4fb0eeb05507f957f39d7dbc8e9640602bab4c680` |
| `lib/user/core/features/user_profile/data/data_source/remote/remote_data_source_abstraction.dart` | 48 | `5c2f129eb5927ce0eeb1492036db6c559f0d44ec3236720f82308201c6a85d72` |
| `lib/user/core/features/user_profile/data/data_source/remote/remote_data_source_implementation.dart` | 316 | `1a7e45994b712a59bce5626b83bbdd8397feb139d620d399f59544c9466ddc55` |
| `lib/user/core/features/user_profile/data/data.dart` | 11 | `ec9eb7d71efe99f285c69a2ce5350f623c5584e468f712aa7c45034b9a060e96` |
| `lib/user/core/features/user_profile/data/models/completed_user_profile_model.dart` | 33 | `4a06d838eb62f266816e8948568bfe4dd1a5ec43486f031c91012e748737afa9` |
| `lib/user/core/features/user_profile/data/models/profile_image_data_model.dart` | 14 | `48a88d0516d17a5b1688390fb3b3e0dc6b3d84663a85202f94055d3561e5da56` |
| `lib/user/core/features/user_profile/data/models/uploaded_avatar_model.dart` | 10 | `75e02d14af3ca97b5317f51a02ea1bbda652336ee70e3eb32edf504ce1c16d03` |
| `lib/user/core/features/user_profile/data/models/user_location_model.dart` | 60 | `77db2e2eef5358ee0b6b5a4cef3ea7e43388d12c8bf8feff9bf72eae21fe01a9` |
| `lib/user/core/features/user_profile/data/models/user_profile_model.dart` | 34 | `c03362f60cbd113e1786ed9705667dc2f473967c80f7925d28d0a94acec1d61d` |
| `lib/user/core/features/user_profile/data/repository_implementation/user_profile_repository_implementation.dart` | 217 | `b30624535a7040b8d16db403ad61f4bac2c396730624ec360667136dd8ec9208` |
| `lib/user/core/features/user_profile/domain/domain.dart` | 9 | `bdee2c9c05244bb5dab54cfc9337ee4d66545fbbfa7c2bb642e335cf23b43ceb` |
| `lib/user/core/features/user_profile/domain/entities/completed_user_profile_entity.dart` | 17 | `67104826d7b88226a9355a79bf21cfe6fbc8c16c23461f0ac8fd11eb8ae7ec18` |
| `lib/user/core/features/user_profile/domain/entities/profile_setup_input_entity.dart` | 27 | `7d623fb785ed1607718e0a91453be576fe920a03ccec6e2c8dc4c7245eac8bcb` |
| `lib/user/core/features/user_profile/domain/entities/user_location_entity.dart` | 21 | `fcb291b606ffa380ca28688bc567713875a96e475ef78a0d833c24292a9ea36e` |
| `lib/user/core/features/user_profile/domain/entities/user_profile_entity.dart` | 17 | `e7f8df4000d9550aea45c3ca68e87af59e1105ad7fc8a27b9ebb249a2b15594b` |
| `lib/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart` | 19 | `faa77b6651678422c3f82488699261d1c39f4f6c4d7822418118774c4740f97f` |
| `lib/user/core/features/user_profile/domain/repository_abstraction/relied_supabase_session_repository.dart` | 2 | `366e51a5fc8490be159a2be7bd64fc67ccb9bf7991e2ea83c7a53f6a85c50c24` |
| `lib/user/core/features/user_profile/domain/repository_abstraction/user_profile_repository_abstraction.dart` | 22 | `ee4c05cc85cd703eba72bcd8ebb47f063cf05f8d4e7fd5713d86d81ad97669e4` |
| `lib/user/core/features/user_profile/domain/use_cases/complete_my_profile_use_case.dart` | 79 | `923908e458feba0200e61e3a7e8da9e03c46788abc6c0ed067bfa0f700ec8411` |
| `lib/user/core/features/user_profile/domain/use_cases/get_my_profile_use_case.dart` | 22 | `90e0fbc8281f854c92a4621515cda233444c8cd92b85fd9bdc4e354d05407c9e` |
| `lib/user/core/features/user_profile/feature_dependency_injection.dart` | 60 | `0b9957653ddf500ab9de2bd3d5cb60ffb4969cb218944197b6b1df5109b7360e` |
| `lib/user/core/features/user_profile/feature.dart` | 5 | `0e230f7f929c9c23967aa54c371a8c0b9353605e598626437d7c1749de9f1dba` |
| `lib/user/core/features/user_profile/presentation/controller/handlers/profile_setup_handler.dart` | 62 | `a54180a3992fddfb67fd228b64fc664ba616f30d73d014ef17972c079e69ba2d` |
| `lib/user/core/features/user_profile/presentation/controller/profile_setup_cubit.dart` | 35 | `34a8f79c2a2228b7fe08b8c385a24aed6fab9232871ccf6d74c86e89730580a1` |
| `lib/user/core/features/user_profile/presentation/controller/profile_setup_states.dart` | 36 | `f15557f88ed6c6d176d6635ad10ca71a123aa637181284582e32d26d6cc84c72` |
| `lib/user/core/features/user_profile/presentation/presentation.dart` | 5 | `ff05749596748bf583d81bbd6d1d91121559970d49d40143ebd0b464660ad2bb` |
| `lib/user/core/features/user_profile/presentation/screen/profile_setup_screen.dart` | 291 | `c522256dfc6788cdf10c528e4f33a3d730cc1086d26b7bda6c3301fd7ba9e0bf` |
| `lib/user/core/failures/supabase_failure_mapper.dart` | 123 | `499e6a85299d93ec77b3e6827e06076ac175144fd8e2f0634b12f81b2d902a22` |
| `lib/user/core/router/supabase_routes.dart` | 174 | `8926f700589b4d2914cce69a4ab29ed7db6aa29dafaec504a990c1b96414d8a6` |
| `lib/user/core/services/remote/supabase_rest_configuration.dart` | 41 | `7ed8b1821969adaa4195727046d14de828a62394fd3fad70652e6572b016590e` |
| `supabase/migrations/20261201000000_auth_profile.sql` | 170 | `be296041abf9d6f9c39e9282dd4723434c45d678b3bad3e3551f322befaefd4b` |

## النص الحرفي للملفات الجديدة

### `lib/user/features/authentication/account_access/data/data_source/local/local_data_source_abstraction.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/account_access/data/models/oauth_transaction_model.dart';

abstract class LocalDataSourceAbstraction {
  Future<Either<Failure, Unit>> saveOAuthTransaction({
    required OAuthTransactionModel transaction,
  });

  Future<Either<Failure, OAuthTransactionModel?>> getOAuthTransaction();

  Future<Either<Failure, Unit>> removeOAuthTransaction();
}
```

### `lib/user/features/authentication/account_access/data/data_source/local/local_data_source_implementation.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/features/authentication/account_access/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/account_access/data/models/oauth_transaction_model.dart';

class LocalDataSourceImplementation implements LocalDataSourceAbstraction {
  static const String codeVerifierKey = 'supabase_oauth_code_verifier_v1';
  static const String oauthStateKey = 'supabase_oauth_state_v1';

  final SecureStorageHelper secureStorageHelper;

  LocalDataSourceImplementation({required this.secureStorageHelper});

  @override
  Future<Either<Failure, Unit>> saveOAuthTransaction({
    required OAuthTransactionModel transaction,
  }) async {
    final Either<Failure, Unit> verifierResult = await secureStorageHelper
        .saveData(key: codeVerifierKey, value: transaction.codeVerifier);
    if (verifierResult.isLeft()) {
      return Left(
        verifierResult.swap().getOrElse(
          () => throw StateError('Expected OAuth verifier storage failure'),
        ),
      );
    }

    final Either<Failure, Unit> stateResult = await secureStorageHelper
        .saveData(key: oauthStateKey, value: transaction.state);
    if (stateResult.isLeft()) {
      await secureStorageHelper.removeData(key: codeVerifierKey);
      return Left(
        stateResult.swap().getOrElse(
          () => throw StateError('Expected OAuth state storage failure'),
        ),
      );
    }

    return const Right(unit);
  }

  @override
  Future<Either<Failure, OAuthTransactionModel?>> getOAuthTransaction() async {
    final Either<Failure, bool> hasVerifierResult = await secureStorageHelper
        .containsKey(key: codeVerifierKey);
    if (hasVerifierResult.isLeft()) {
      return Left(
        hasVerifierResult.swap().getOrElse(
          () => throw StateError('Expected OAuth verifier lookup failure'),
        ),
      );
    }
    final bool hasVerifier = hasVerifierResult.getOrElse(
      () => throw StateError('Expected OAuth verifier lookup result'),
    );

    final Either<Failure, bool> hasStateResult = await secureStorageHelper
        .containsKey(key: oauthStateKey);
    if (hasStateResult.isLeft()) {
      return Left(
        hasStateResult.swap().getOrElse(
          () => throw StateError('Expected OAuth state lookup failure'),
        ),
      );
    }
    final bool hasState = hasStateResult.getOrElse(
      () => throw StateError('Expected OAuth state lookup result'),
    );
    if (!hasVerifier && !hasState) return const Right(null);
    if (!hasVerifier || !hasState) {
      await removeOAuthTransaction();
      return Left(
        InvalidResponseFailure(
          message: 'The sign-in attempt expired. Please try again.',
          rawError: StateError(
            'Incomplete OAuth transaction in secure storage',
          ),
          stackTrace: StackTrace.current,
        ),
      );
    }

    final Either<Failure, String> verifierResult = await secureStorageHelper
        .getData(key: codeVerifierKey);
    if (verifierResult.isLeft()) {
      return Left(
        verifierResult.swap().getOrElse(
          () => throw StateError('Expected OAuth verifier read failure'),
        ),
      );
    }
    final Either<Failure, String> stateResult = await secureStorageHelper
        .getData(key: oauthStateKey);
    if (stateResult.isLeft()) {
      return Left(
        stateResult.swap().getOrElse(
          () => throw StateError('Expected OAuth state read failure'),
        ),
      );
    }

    return Right(
      OAuthTransactionModel(
        codeVerifier: verifierResult.getOrElse(
          () => throw StateError('Expected OAuth code verifier'),
        ),
        state: stateResult.getOrElse(
          () => throw StateError('Expected OAuth state'),
        ),
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> removeOAuthTransaction() async {
    final Either<Failure, Unit> verifierResult = await secureStorageHelper
        .removeData(key: codeVerifierKey);
    if (verifierResult.isLeft()) {
      return Left(
        verifierResult.swap().getOrElse(
          () => throw StateError('Expected OAuth verifier cleanup failure'),
        ),
      );
    }
    final Either<Failure, Unit> stateResult = await secureStorageHelper
        .removeData(key: oauthStateKey);
    if (stateResult.isLeft()) {
      return Left(
        stateResult.swap().getOrElse(
          () => throw StateError('Expected OAuth state cleanup failure'),
        ),
      );
    }
    return const Right(unit);
  }
}
```

### `lib/user/features/authentication/account_access/data/data_source/local/oauth_callback_data_source.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:app_links/app_links.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/oauth_callback_stream_abstraction.dart';

class OAuthCallbackDataSource implements OAuthCallbackStreamAbstraction {
  final AppLinks appLinks;

  OAuthCallbackDataSource({required this.appLinks});

  @override
  Stream<Uri> get callbackLinks => appLinks.uriLinkStream;

  @override
  Future<Either<Failure, Uri?>> getInitialCallbackLink() async {
    try {
      return Right(await appLinks.getInitialLink());
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }
}
```

### `lib/user/features/authentication/account_access/data/data_source/remote/remote_data_source_abstraction.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

abstract class RemoteDataSourceAbstraction {
  Future<Either<Failure, Unit>> signUpWithEmail({
    required String email,
    required String password,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> requestPhoneOtp({
    required String phone,
    required bool createUser,
    required String countryCode,
    required String countryKey,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, SupabaseSessionEntity>> signInWithEmailPassword({
    required String email,
    required String password,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, SupabaseSessionEntity>> verifyCode({
    required VerificationChallengeEntity challenge,
    required String code,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> resendCode({
    required VerificationChallengeEntity challenge,
    required CancelToken cancelToken,
  });

  Uri createOAuthAuthorizationUri({
    required OAuthProvider provider,
    required String redirectUri,
    required String codeChallenge,
    required String state,
  });

  Future<Either<Failure, SupabaseSessionEntity>> exchangeOAuthCode({
    required String code,
    required String codeVerifier,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> requestPasswordRecovery({
    required String email,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> updatePassword({
    required String password,
    required String accessToken,
    required CancelToken cancelToken,
  });
}
```

### `lib/user/features/authentication/account_access/data/data_source/remote/remote_data_source_implementation.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/failures/supabase_failure_mapper.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/supabase_rest_configuration.dart';
import 'package:shopping/user/features/authentication/account_access/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/data/models/supabase_session_model.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

class RemoteDataSourceImplementation implements RemoteDataSourceAbstraction {
  final DioHelper dioHelper;
  final SupabaseRestConfiguration configuration;

  RemoteDataSourceImplementation({
    required this.dioHelper,
    required this.configuration,
  });

  Options requestOptions() => Options(
    headers: {
      'apikey': configuration.publishableKey,
      'Content-Type': 'application/json',
    },
  );

  @override
  Future<Either<Failure, Unit>> signUpWithEmail({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response<dynamic>> responseResult = await dioHelper
        .post<dynamic>(
          url: '${configuration.authUrl}/signup',
          data: {'email': email, 'password': password},
          accessToken: NoAccessToken(),
          options: requestOptions(),
          cancelToken: cancelToken,
        );
    return unitResult(
      responseResult,
      context: SupabaseFailureContext.emailSignUp,
    );
  }

  @override
  Future<Either<Failure, Unit>> requestPhoneOtp({
    required String phone,
    required bool createUser,
    required String countryCode,
    required String countryKey,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> requestData = {
      'phone': phone,
      'create_user': createUser,
    };
    if (createUser) {
      requestData['data'] = {
        'country_code': countryCode,
        'country_key': countryKey,
      };
    }

    final Either<Failure, Response<dynamic>> responseResult = await dioHelper
        .post<dynamic>(
          url: '${configuration.authUrl}/otp',
          data: requestData,
          accessToken: NoAccessToken(),
          options: requestOptions(),
          cancelToken: cancelToken,
        );
    return unitResult(
      responseResult,
      context: SupabaseFailureContext.phoneOtpRequest,
    );
  }

  @override
  Future<Either<Failure, SupabaseSessionEntity>> signInWithEmailPassword({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response<dynamic>> responseResult = await dioHelper
        .post<dynamic>(
          url: '${configuration.authUrl}/token',
          queryParameters: const {'grant_type': 'password'},
          data: {'email': email, 'password': password},
          accessToken: NoAccessToken(),
          options: requestOptions(),
          cancelToken: cancelToken,
        );
    return sessionResult(
      responseResult,
      context: SupabaseFailureContext.emailPasswordSignIn,
    );
  }

  @override
  Future<Either<Failure, SupabaseSessionEntity>> verifyCode({
    required VerificationChallengeEntity challenge,
    required String code,
    required CancelToken cancelToken,
  }) async {
    final String type = switch (challenge.purpose) {
      VerificationPurpose.emailSignUp => 'signup',
      VerificationPurpose.phoneSignUp ||
      VerificationPurpose.phoneSignIn => 'sms',
      VerificationPurpose.passwordRecovery => 'recovery',
    };
    final bool isEmail =
        challenge.purpose == VerificationPurpose.emailSignUp ||
        challenge.purpose == VerificationPurpose.passwordRecovery;
    final Map<String, dynamic> requestData = {
      'type': type,
      'token': code,
      if (isEmail) 'email': challenge.recipient,
      if (!isEmail) 'phone': challenge.recipient,
    };

    final Either<Failure, Response<dynamic>> responseResult = await dioHelper
        .post<dynamic>(
          url: '${configuration.authUrl}/verify',
          data: requestData,
          accessToken: NoAccessToken(),
          options: requestOptions(),
          cancelToken: cancelToken,
        );
    return sessionResult(
      responseResult,
      context: SupabaseFailureContext.otpVerification,
    );
  }

  @override
  Future<Either<Failure, Unit>> resendCode({
    required VerificationChallengeEntity challenge,
    required CancelToken cancelToken,
  }) async {
    final String endpoint =
        challenge.purpose == VerificationPurpose.passwordRecovery
        ? 'recover'
        : 'resend';
    final Map<String, dynamic> requestData =
        challenge.purpose == VerificationPurpose.passwordRecovery
        ? {'email': challenge.recipient}
        : {
            'type': challenge.purpose == VerificationPurpose.emailSignUp
                ? 'signup'
                : 'sms',
            if (challenge.purpose == VerificationPurpose.emailSignUp)
              'email': challenge.recipient,
            if (challenge.purpose != VerificationPurpose.emailSignUp)
              'phone': challenge.recipient,
          };
    final Either<Failure, Response<dynamic>> responseResult = await dioHelper
        .post<dynamic>(
          url: '${configuration.authUrl}/$endpoint',
          data: requestData,
          accessToken: NoAccessToken(),
          options: requestOptions(),
          cancelToken: cancelToken,
        );
    return unitResult(
      responseResult,
      context: SupabaseFailureContext.authentication,
    );
  }

  @override
  Uri createOAuthAuthorizationUri({
    required OAuthProvider provider,
    required String redirectUri,
    required String codeChallenge,
    required String state,
  }) {
    final String providerName = provider == OAuthProvider.google
        ? 'google'
        : 'apple';
    final Uri callbackUri = Uri.parse(redirectUri)
        .replace(queryParameters: {'state': state});
    return Uri.parse('${configuration.authUrl}/authorize').replace(
      queryParameters: {
        'apikey': configuration.publishableKey,
        'provider': providerName,
        'redirect_to': callbackUri.toString(),
        'code_challenge': codeChallenge,
        'code_challenge_method': 's256',
      },
    );
  }

  @override
  Future<Either<Failure, SupabaseSessionEntity>> exchangeOAuthCode({
    required String code,
    required String codeVerifier,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response<dynamic>> responseResult = await dioHelper
        .post<dynamic>(
          url: '${configuration.authUrl}/token',
          queryParameters: const {'grant_type': 'pkce'},
          data: {'auth_code': code, 'code_verifier': codeVerifier},
          accessToken: NoAccessToken(),
          options: requestOptions(),
          cancelToken: cancelToken,
        );
    return sessionResult(
      responseResult,
      context: SupabaseFailureContext.authentication,
    );
  }

  @override
  Future<Either<Failure, Unit>> requestPasswordRecovery({
    required String email,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response<dynamic>> responseResult = await dioHelper
        .post<dynamic>(
          url: '${configuration.authUrl}/recover',
          data: {'email': email},
          accessToken: NoAccessToken(),
          options: requestOptions(),
          cancelToken: cancelToken,
        );
    return unitResult(
      responseResult,
      context: SupabaseFailureContext.authentication,
    );
  }

  @override
  Future<Either<Failure, Unit>> updatePassword({
    required String password,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response<dynamic>> responseResult = await dioHelper
        .put<dynamic>(
          url: '${configuration.authUrl}/user',
          data: {'password': password},
          accessToken: SpecialAccessToken(accessToken),
          options: requestOptions(),
          cancelToken: cancelToken,
        );
    return unitResult(
      responseResult,
      context: SupabaseFailureContext.authentication,
    );
  }

  Either<Failure, Unit> unitResult(
    Either<Failure, Response<dynamic>> responseResult, {
    required SupabaseFailureContext context,
  }) {
    if (responseResult.isLeft()) {
      final Failure failure = responseResult.swap().getOrElse(
        () => throw StateError('Expected a Supabase request failure'),
      );
      return Left(
        SupabaseFailureMapper.mapFailure(failure: failure, context: context),
      );
    }
    return const Right(unit);
  }

  Either<Failure, SupabaseSessionEntity> sessionResult(
    Either<Failure, Response<dynamic>> responseResult, {
    required SupabaseFailureContext context,
  }) {
    if (responseResult.isLeft()) {
      final Failure failure = responseResult.swap().getOrElse(
        () => throw StateError('Expected a Supabase authentication failure'),
      );
      return Left(
        SupabaseFailureMapper.mapFailure(failure: failure, context: context),
      );
    }

    final Response<dynamic> response = responseResult.getOrElse(
      () => throw StateError('Expected a Supabase authentication response'),
    );
    try {
      final dynamic responseData = response.data;
      if (responseData is! Map<String, dynamic>) {
        throw const FormatException('Supabase did not return a session object');
      }
      return Right(SupabaseSessionModel.fromJson(responseData).toEntity());
    } on FormatException catch (error, stackTrace) {
      return Left(
        InvalidResponseFailure(
          message: error.message,
          rawError: error,
          stackTrace: stackTrace,
        ),
      );
    } on TypeError catch (error, stackTrace) {
      return Left(
        InvalidResponseFailure(rawError: error, stackTrace: stackTrace),
      );
    }
  }
}
```

### `lib/user/features/authentication/account_access/data/data.dart`

```dart
export 'data_source/local/local_data_source_abstraction.dart';
export 'data_source/local/local_data_source_implementation.dart';
export 'data_source/local/oauth_callback_data_source.dart';
export 'data_source/remote/remote_data_source_abstraction.dart';
export 'data_source/remote/remote_data_source_implementation.dart';
export 'models/oauth_transaction_model.dart';
export 'repository_implementation/account_access_repository_implementation.dart';
```

### `lib/user/features/authentication/account_access/data/models/oauth_transaction_model.dart`

```dart
class OAuthTransactionModel {
  final String codeVerifier;
  final String state;

  const OAuthTransactionModel({
    required this.codeVerifier,
    required this.state,
  });
}
```

### `lib/user/features/authentication/account_access/data/repository_implementation/account_access_repository_implementation.dart`

```dart
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/bad_response/bad_response_failures.dart';
import 'package:shopping/user/core/services/remote/supabase_rest_configuration.dart';
import 'package:shopping/user/features/authentication/account_access/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/account_access/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/account_access/data/models/oauth_transaction_model.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/account_access_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

class AccountAccessRepositoryImplementation
    implements AccountAccessRepositoryAbstraction {
  final RemoteDataSourceAbstraction remoteDataSourceAbstraction;
  final LocalDataSourceAbstraction localDataSourceAbstraction;
  final SupabaseRestConfiguration configuration;

  AccountAccessRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
    required this.localDataSourceAbstraction,
    required this.configuration,
  });

  @override
  Future<Either<Failure, VerificationChallengeEntity>> signUpWithEmail({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> result = await remoteDataSourceAbstraction
        .signUpWithEmail(
          email: email.trim().toLowerCase(),
          password: password,
          cancelToken: cancelToken,
        );
    if (result.isLeft()) {
      return Left(
        result.swap().getOrElse(
          () => throw StateError('Expected email-signup failure'),
        ),
      );
    }

    return Right(
      VerificationChallengeEntity(
        recipient: email.trim().toLowerCase(),
        purpose: VerificationPurpose.emailSignUp,
        countryCode: null,
        countryKey: null,
      ),
    );
  }

  @override
  Future<Either<Failure, VerificationChallengeEntity>> requestPhoneOtp({
    required String phone,
    required bool createUser,
    required String countryCode,
    required String countryKey,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Unit> result = await remoteDataSourceAbstraction
        .requestPhoneOtp(
          phone: phone,
          createUser: createUser,
          countryCode: countryCode,
          countryKey: countryKey,
          cancelToken: cancelToken,
        );
    if (result.isLeft()) {
      return Left(
        result.swap().getOrElse(
          () => throw StateError('Expected phone OTP request failure'),
        ),
      );
    }

    return Right(
      VerificationChallengeEntity(
        recipient: phone,
        purpose: createUser
            ? VerificationPurpose.phoneSignUp
            : VerificationPurpose.phoneSignIn,
        countryCode: countryCode,
        countryKey: countryKey,
      ),
    );
  }

  @override
  Future<Either<Failure, SupabaseSessionEntity>> signInWithEmailPassword({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) => remoteDataSourceAbstraction.signInWithEmailPassword(
    email: email.trim().toLowerCase(),
    password: password,
    cancelToken: cancelToken,
  );

  @override
  Future<Either<Failure, SupabaseSessionEntity>> verifyCode({
    required VerificationChallengeEntity challenge,
    required String code,
    required CancelToken cancelToken,
  }) => remoteDataSourceAbstraction.verifyCode(
    challenge: challenge,
    code: code.trim(),
    cancelToken: cancelToken,
  );

  @override
  Future<Either<Failure, Unit>> resendCode({
    required VerificationChallengeEntity challenge,
    required CancelToken cancelToken,
  }) => remoteDataSourceAbstraction.resendCode(
    challenge: challenge,
    cancelToken: cancelToken,
  );

  @override
  Future<Either<Failure, OAuthAuthorizationRequestEntity>> startOAuthSignIn({
    required OAuthProvider provider,
    required String redirectUri,
  }) async {
    if (!configuration.isConfigured) {
      return Left(
        InvalidArgumentFailure(
          message: 'OAuth sign-in is not configured for this build',
          rawError: StateError('Supabase URL or publishable key is missing'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    final Random secureRandom = Random.secure();
    final List<int> verifierBytes = [];
    final List<int> stateBytes = [];
    for (int byteIndex = 0; byteIndex < 48; byteIndex++) {
      verifierBytes.add(secureRandom.nextInt(256));
    }
    for (int byteIndex = 0; byteIndex < 32; byteIndex++) {
      stateBytes.add(secureRandom.nextInt(256));
    }
    final String codeVerifier = base64Url
        .encode(verifierBytes)
        .replaceAll('=', '');
    final String state = base64Url.encode(stateBytes).replaceAll('=', '');
    final String codeChallenge = base64Url
        .encode(sha256.convert(utf8.encode(codeVerifier)).bytes)
        .replaceAll('=', '');

    final Either<Failure, Unit> saveResult = await localDataSourceAbstraction
        .saveOAuthTransaction(
          transaction: OAuthTransactionModel(
            codeVerifier: codeVerifier,
            state: state,
          ),
        );
    if (saveResult.isLeft()) {
      return Left(
        saveResult.swap().getOrElse(
          () => throw StateError('Expected OAuth transaction storage failure'),
        ),
      );
    }

    final Uri authorizationUri = remoteDataSourceAbstraction
        .createOAuthAuthorizationUri(
          provider: provider,
          redirectUri: redirectUri,
          codeChallenge: codeChallenge,
          state: state,
        );
    return Right(
      OAuthAuthorizationRequestEntity(authorizationUri: authorizationUri),
    );
  }

  @override
  Future<Either<Failure, SupabaseSessionEntity>> completeOAuthSignIn({
    required OAuthCallbackEntity callback,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, OAuthTransactionModel?> transactionResult =
        await localDataSourceAbstraction.getOAuthTransaction();
    if (transactionResult.isLeft()) {
      return Left(
        transactionResult.swap().getOrElse(
          () => throw StateError('Expected OAuth state read failure'),
        ),
      );
    }

    final OAuthTransactionModel? transaction = transactionResult.getOrElse(
      () => null,
    );
    if (transaction == null || transaction.state != callback.state) {
      await localDataSourceAbstraction.removeOAuthTransaction();
      return Left(
        SocialAuthFailure(
          message: 'The sign-in link could not be verified. Please try again.',
          rawError: StateError('OAuth callback state did not match'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    final Either<Failure, SupabaseSessionEntity> exchangeResult =
        await remoteDataSourceAbstraction.exchangeOAuthCode(
          code: callback.code,
          codeVerifier: transaction.codeVerifier,
          cancelToken: cancelToken,
        );
    // Keep a valid exchanged session even if noncritical PKCE cleanup fails.
    await localDataSourceAbstraction.removeOAuthTransaction();
    if (exchangeResult.isLeft()) {
      return Left(
        exchangeResult.swap().getOrElse(
          () => throw StateError('Expected OAuth code exchange failure'),
        ),
      );
    }

    return Right(
      exchangeResult.getOrElse(
        () => throw StateError('Expected OAuth session data'),
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> cancelOAuthSignIn() =>
      localDataSourceAbstraction.removeOAuthTransaction();

  @override
  Future<Either<Failure, Unit>> requestPasswordRecovery({
    required String email,
    required CancelToken cancelToken,
  }) => remoteDataSourceAbstraction.requestPasswordRecovery(
    email: email.trim().toLowerCase(),
    cancelToken: cancelToken,
  );

  @override
  Future<Either<Failure, Unit>> updatePassword({
    required String password,
    required String accessToken,
    required CancelToken cancelToken,
  }) => remoteDataSourceAbstraction.updatePassword(
    password: password,
    accessToken: accessToken,
    cancelToken: cancelToken,
  );
}
```

### `lib/user/features/authentication/account_access/domain/domain.dart`

```dart
export 'entities/account_access_entities.dart';
export 'entities/relied_supabase_session_entity.dart';
export 'entities/relied_user_profile_entities.dart';
export 'repository_abstraction/account_access_repository_abstraction.dart';
export 'repository_abstraction/oauth_callback_stream_abstraction.dart';
export 'repository_abstraction/relied_repositories.dart';
export 'use_cases/cancel_oauth_sign_in_use_case.dart';
export 'use_cases/complete_oauth_sign_in_use_case.dart';
export 'use_cases/complete_password_recovery_use_case.dart';
export 'use_cases/request_password_recovery_use_case.dart';
export 'use_cases/request_phone_otp_use_case.dart';
export 'use_cases/resend_verification_code_use_case.dart';
export 'use_cases/restore_account_access_use_case.dart';
export 'use_cases/sign_in_with_email_password_use_case.dart';
export 'use_cases/sign_out_account_use_case.dart';
export 'use_cases/sign_up_with_email_use_case.dart';
export 'use_cases/start_oauth_sign_in_use_case.dart';
export 'use_cases/verify_account_code_use_case.dart';
```

### `lib/user/features/authentication/account_access/domain/entities/account_access_entities.dart`

```dart
import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

enum VerificationPurpose {
  emailSignUp,
  phoneSignUp,
  phoneSignIn,
  passwordRecovery,
}

enum OAuthProvider { google, apple }

class VerificationChallengeEntity extends Equatable {
  final String recipient;
  final VerificationPurpose purpose;
  final String? countryCode;
  final String? countryKey;

  const VerificationChallengeEntity({
    required this.recipient,
    required this.purpose,
    required this.countryCode,
    required this.countryKey,
  });

  @override
  List<Object?> get props => [recipient, purpose, countryCode, countryKey];
}

class OAuthAuthorizationRequestEntity extends Equatable {
  final Uri authorizationUri;

  const OAuthAuthorizationRequestEntity({required this.authorizationUri});

  @override
  List<Object?> get props => [authorizationUri];
}

class AuthenticatedAccountEntity extends Equatable {
  final String userId;
  final UserProfileLookupEntity profileLookup;

  const AuthenticatedAccountEntity({
    required this.userId,
    required this.profileLookup,
  });

  bool get profileReady => profileLookup.isReady;

  @override
  List<Object?> get props => [userId, profileLookup];
}

class AccountAccessResolutionEntity extends Equatable {
  final AuthenticatedAccountEntity? authenticatedAccount;

  const AccountAccessResolutionEntity({required this.authenticatedAccount});

  bool get isSignedIn => authenticatedAccount != null;

  @override
  List<Object?> get props => [authenticatedAccount];
}

class OAuthCallbackEntity extends Equatable {
  final String code;
  final String state;

  const OAuthCallbackEntity({required this.code, required this.state});

  @override
  List<Object?> get props => [code, state];
}

class AccountAccessSessionEntity extends Equatable {
  final SupabaseSessionEntity session;

  const AccountAccessSessionEntity({required this.session});

  @override
  List<Object?> get props => [session];
}
```

### `lib/user/features/authentication/account_access/domain/entities/relied_supabase_session_entity.dart`

```dart
export 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';
```

### `lib/user/features/authentication/account_access/domain/entities/relied_user_profile_entities.dart`

```dart
export 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart';
export 'package:shopping/user/core/features/user_profile/domain/entities/completed_user_profile_entity.dart';
```

### `lib/user/features/authentication/account_access/domain/repository_abstraction/account_access_repository_abstraction.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

abstract class AccountAccessRepositoryAbstraction {
  Future<Either<Failure, VerificationChallengeEntity>> signUpWithEmail({
    required String email,
    required String password,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, VerificationChallengeEntity>> requestPhoneOtp({
    required String phone,
    required bool createUser,
    required String countryCode,
    required String countryKey,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, SupabaseSessionEntity>> signInWithEmailPassword({
    required String email,
    required String password,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, SupabaseSessionEntity>> verifyCode({
    required VerificationChallengeEntity challenge,
    required String code,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> resendCode({
    required VerificationChallengeEntity challenge,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, OAuthAuthorizationRequestEntity>> startOAuthSignIn({
    required OAuthProvider provider,
    required String redirectUri,
  });

  Future<Either<Failure, SupabaseSessionEntity>> completeOAuthSignIn({
    required OAuthCallbackEntity callback,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> cancelOAuthSignIn();

  Future<Either<Failure, Unit>> requestPasswordRecovery({
    required String email,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> updatePassword({
    required String password,
    required String accessToken,
    required CancelToken cancelToken,
  });
}
```

### `lib/user/features/authentication/account_access/domain/repository_abstraction/oauth_callback_stream_abstraction.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class OAuthCallbackStreamAbstraction {
  Stream<Uri> get callbackLinks;

  Future<Either<Failure, Uri?>> getInitialCallbackLink();
}
```

### `lib/user/features/authentication/account_access/domain/repository_abstraction/relied_repositories.dart`

```dart
export 'relied_supabase_session_repository.dart';
export 'relied_user_profile_repository.dart';
```

### `lib/user/features/authentication/account_access/domain/repository_abstraction/relied_supabase_session_repository.dart`

```dart
export 'package:shopping/user/features/authentication/supabase_session_management/domain/repository_abstraction/supabase_session_repository_abstraction.dart';
```

### `lib/user/features/authentication/account_access/domain/repository_abstraction/relied_user_profile_repository.dart`

```dart
export 'package:shopping/user/core/features/user_profile/domain/repository_abstraction/user_profile_repository_abstraction.dart';
```

### `lib/user/features/authentication/account_access/domain/use_cases/cancel_oauth_sign_in_use_case.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/account_access_repository_abstraction.dart';

class CancelOAuthSignInUseCase {
  final AccountAccessRepositoryAbstraction accountAccessRepositoryAbstraction;

  CancelOAuthSignInUseCase({required this.accountAccessRepositoryAbstraction});

  Future<Either<Failure, Unit>> call() =>
      accountAccessRepositoryAbstraction.cancelOAuthSignIn();
}
```

### `lib/user/features/authentication/account_access/domain/use_cases/complete_oauth_sign_in_use_case.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/account_access_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/relied_supabase_session_repository.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/relied_user_profile_repository.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

class CompleteOAuthSignInUseCase {
  final AccountAccessRepositoryAbstraction accountAccessRepositoryAbstraction;
  final SupabaseSessionRepositoryAbstraction
  supabaseSessionRepositoryAbstraction;
  final UserProfileRepositoryAbstraction userProfileRepositoryAbstraction;

  CompleteOAuthSignInUseCase({
    required this.accountAccessRepositoryAbstraction,
    required this.supabaseSessionRepositoryAbstraction,
    required this.userProfileRepositoryAbstraction,
  });

  Future<Either<Failure, AuthenticatedAccountEntity>> call({
    required OAuthCallbackEntity callback,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, SupabaseSessionEntity> exchangeResult =
        await accountAccessRepositoryAbstraction.completeOAuthSignIn(
          callback: callback,
          cancelToken: cancelToken,
        );
    if (exchangeResult.isLeft()) {
      return Left(
        exchangeResult.swap().getOrElse(
          () => throw StateError('Expected OAuth exchange failure'),
        ),
      );
    }

    final SupabaseSessionEntity session = exchangeResult.getOrElse(
      () => throw StateError('Expected an OAuth session'),
    );
    final Either<Failure, UserProfileLookupEntity> profileResult =
        await userProfileRepositoryAbstraction.getMyProfile(
          userId: session.userId,
          accessToken: session.accessToken,
          cancelToken: cancelToken,
        );
    if (profileResult.isLeft()) {
      await supabaseSessionRepositoryAbstraction.revokeUnpersistedSession(
        session: session,
      );
      return Left(
        profileResult.swap().getOrElse(
          () => throw StateError('Expected profile lookup failure'),
        ),
      );
    }

    final Either<Failure, Unit> persistResult =
        await supabaseSessionRepositoryAbstraction.persistSession(
          session: session,
          cancelToken: cancelToken,
        );
    if (persistResult.isLeft()) {
      return Left(
        persistResult.swap().getOrElse(
          () => throw StateError('Expected secure session persistence failure'),
        ),
      );
    }

    return Right(
      AuthenticatedAccountEntity(
        userId: session.userId,
        profileLookup: profileResult.getOrElse(
          () => throw StateError('Expected profile lookup result'),
        ),
      ),
    );
  }
}
```

### `lib/user/features/authentication/account_access/domain/use_cases/complete_password_recovery_use_case.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/bad_response/bad_response_failures.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/account_access_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/relied_supabase_session_repository.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/relied_user_profile_repository.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

class CompletePasswordRecoveryUseCase {
  final AccountAccessRepositoryAbstraction accountAccessRepositoryAbstraction;
  final SupabaseSessionRepositoryAbstraction
  supabaseSessionRepositoryAbstraction;
  final UserProfileRepositoryAbstraction userProfileRepositoryAbstraction;

  CompletePasswordRecoveryUseCase({
    required this.accountAccessRepositoryAbstraction,
    required this.supabaseSessionRepositoryAbstraction,
    required this.userProfileRepositoryAbstraction,
  });

  Future<Either<Failure, AuthenticatedAccountEntity>> call({
    required VerificationChallengeEntity challenge,
    required String code,
    required String newPassword,
    required CancelToken cancelToken,
  }) async {
    if (challenge.purpose != VerificationPurpose.passwordRecovery ||
        !RegExp(r'^\d{4,10}$').hasMatch(code.trim()) ||
        newPassword.length < 8) {
      return Left(
        InvalidArgumentFailure(
          message:
              'Enter a valid code and a password with at least 8 characters',
          rawError: ArgumentError('Password recovery input was invalid'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    final Either<Failure, SupabaseSessionEntity> verificationResult =
        await accountAccessRepositoryAbstraction.verifyCode(
          challenge: challenge,
          code: code.trim(),
          cancelToken: cancelToken,
        );
    if (verificationResult.isLeft()) {
      return Left(
        verificationResult.swap().getOrElse(
          () => throw StateError('Expected recovery-code failure'),
        ),
      );
    }

    final SupabaseSessionEntity session = verificationResult.getOrElse(
      () => throw StateError('Expected a recovery session'),
    );
    if (!session.hasEmailPasswordIdentity) {
      final Either<Failure, Unit> revokeResult =
          await supabaseSessionRepositoryAbstraction.revokeUnpersistedSession(
            session: session,
          );
      final Failure? cleanupFailure = revokeResult.isLeft()
          ? revokeResult.swap().getOrElse(
              () =>
                  throw StateError('Expected recovery-session cleanup failure'),
            )
          : null;
      return Left(
        OperationNotAllowedFailure(
          message: cleanupFailure == null
              ? 'This account does not use email and password. Sign in with its existing method.'
              : 'This account does not use email and password. Sign in with its existing method; temporary session cleanup could not be confirmed.',
          rawError:
              cleanupFailure?.rawError ??
              StateError('Password recovery is not enabled for this identity'),
          stackTrace: cleanupFailure?.stackTrace ?? StackTrace.current,
        ),
      );
    }

    final Either<Failure, Unit> passwordResult =
        await accountAccessRepositoryAbstraction.updatePassword(
          password: newPassword,
          accessToken: session.accessToken,
          cancelToken: cancelToken,
        );
    if (passwordResult.isLeft()) {
      final Failure failure = passwordResult.swap().getOrElse(
        () => throw StateError('Expected password update failure'),
      );
      await supabaseSessionRepositoryAbstraction.revokeUnpersistedSession(
        session: session,
      );
      return Left(failure);
    }

    final Either<Failure, UserProfileLookupEntity> profileResult =
        await userProfileRepositoryAbstraction.getMyProfile(
          userId: session.userId,
          accessToken: session.accessToken,
          cancelToken: cancelToken,
        );
    if (profileResult.isLeft()) {
      await supabaseSessionRepositoryAbstraction.revokeUnpersistedSession(
        session: session,
      );
      return Left(
        profileResult.swap().getOrElse(
          () => throw StateError('Expected profile lookup failure'),
        ),
      );
    }

    final Either<Failure, Unit> persistResult =
        await supabaseSessionRepositoryAbstraction.persistSession(
          session: session,
          cancelToken: cancelToken,
        );
    if (persistResult.isLeft()) {
      return Left(
        persistResult.swap().getOrElse(
          () => throw StateError('Expected secure session persistence failure'),
        ),
      );
    }

    return Right(
      AuthenticatedAccountEntity(
        userId: session.userId,
        profileLookup: profileResult.getOrElse(
          () => throw StateError('Expected profile lookup result'),
        ),
      ),
    );
  }
}
```

### `lib/user/features/authentication/account_access/domain/use_cases/request_password_recovery_use_case.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:email_validator/email_validator.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/bad_response/bad_response_failures.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/account_access_repository_abstraction.dart';

class RequestPasswordRecoveryUseCase {
  final AccountAccessRepositoryAbstraction accountAccessRepositoryAbstraction;

  RequestPasswordRecoveryUseCase({
    required this.accountAccessRepositoryAbstraction,
  });

  Future<Either<Failure, VerificationChallengeEntity>> call({
    required String email,
    required CancelToken cancelToken,
  }) async {
    final String normalizedEmail = email.trim().toLowerCase();
    if (!EmailValidator.validate(normalizedEmail)) {
      return Left(
        InvalidArgumentFailure(
          message: 'Enter a valid email address',
          rawError: ArgumentError.value(email, 'email'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    final Either<Failure, Unit> requestResult =
        await accountAccessRepositoryAbstraction.requestPasswordRecovery(
          email: normalizedEmail,
          cancelToken: cancelToken,
        );
    if (requestResult.isLeft()) {
      return Left(
        requestResult.swap().getOrElse(
          () => throw StateError('Expected password-recovery failure'),
        ),
      );
    }

    return Right(
      VerificationChallengeEntity(
        recipient: normalizedEmail,
        purpose: VerificationPurpose.passwordRecovery,
        countryCode: null,
        countryKey: null,
      ),
    );
  }
}
```

### `lib/user/features/authentication/account_access/domain/use_cases/request_phone_otp_use_case.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/bad_response/bad_response_failures.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/account_access_repository_abstraction.dart';

class RequestPhoneOtpUseCase {
  final AccountAccessRepositoryAbstraction accountAccessRepositoryAbstraction;

  RequestPhoneOtpUseCase({required this.accountAccessRepositoryAbstraction});

  Future<Either<Failure, VerificationChallengeEntity>> call({
    required String phone,
    required bool createUser,
    required String countryCode,
    required String countryKey,
    required CancelToken cancelToken,
  }) {
    if (!RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(phone)) {
      return Future.value(
        Left(
          InvalidArgumentFailure(
            message: 'Choose a valid mobile number',
            rawError: ArgumentError.value(phone, 'phone'),
            stackTrace: StackTrace.current,
          ),
        ),
      );
    }

    return accountAccessRepositoryAbstraction.requestPhoneOtp(
      phone: phone,
      createUser: createUser,
      countryCode: countryCode,
      countryKey: countryKey,
      cancelToken: cancelToken,
    );
  }
}
```

### `lib/user/features/authentication/account_access/domain/use_cases/resend_verification_code_use_case.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/account_access_repository_abstraction.dart';

class ResendVerificationCodeUseCase {
  final AccountAccessRepositoryAbstraction accountAccessRepositoryAbstraction;

  ResendVerificationCodeUseCase({
    required this.accountAccessRepositoryAbstraction,
  });

  Future<Either<Failure, Unit>> call({
    required VerificationChallengeEntity challenge,
    required CancelToken cancelToken,
  }) => accountAccessRepositoryAbstraction.resendCode(
    challenge: challenge,
    cancelToken: cancelToken,
  );
}
```

### `lib/user/features/authentication/account_access/domain/use_cases/restore_account_access_use_case.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/relied_supabase_session_repository.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/relied_user_profile_repository.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

class RestoreAccountAccessUseCase {
  final SupabaseSessionRepositoryAbstraction
  supabaseSessionRepositoryAbstraction;
  final UserProfileRepositoryAbstraction userProfileRepositoryAbstraction;

  RestoreAccountAccessUseCase({
    required this.supabaseSessionRepositoryAbstraction,
    required this.userProfileRepositoryAbstraction,
  });

  Future<Either<Failure, AccountAccessResolutionEntity>> call({
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, SupabaseSessionEntity?> sessionResult =
        await supabaseSessionRepositoryAbstraction.restoreSession(
          cancelToken: cancelToken,
        );
    if (sessionResult.isLeft()) {
      return Left(
        sessionResult.swap().getOrElse(
          () => throw StateError('Expected session restore failure'),
        ),
      );
    }

    final SupabaseSessionEntity? session = sessionResult.getOrElse(() => null);
    if (session == null) {
      return const Right(
        AccountAccessResolutionEntity(authenticatedAccount: null),
      );
    }

    final Either<Failure, UserProfileLookupEntity> profileResult =
        await userProfileRepositoryAbstraction.getMyProfile(
          userId: session.userId,
          accessToken: session.accessToken,
          cancelToken: cancelToken,
        );
    if (profileResult.isLeft()) {
      return Left(
        profileResult.swap().getOrElse(
          () => throw StateError('Expected profile lookup failure'),
        ),
      );
    }

    return Right(
      AccountAccessResolutionEntity(
        authenticatedAccount: AuthenticatedAccountEntity(
          userId: session.userId,
          profileLookup: profileResult.getOrElse(
            () => throw StateError('Expected profile lookup result'),
          ),
        ),
      ),
    );
  }
}
```

### `lib/user/features/authentication/account_access/domain/use_cases/sign_in_with_email_password_use_case.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:email_validator/email_validator.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/bad_response/bad_response_failures.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/account_access_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/relied_supabase_session_repository.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/relied_user_profile_repository.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

class SignInWithEmailPasswordUseCase {
  final AccountAccessRepositoryAbstraction accountAccessRepositoryAbstraction;
  final SupabaseSessionRepositoryAbstraction
  supabaseSessionRepositoryAbstraction;
  final UserProfileRepositoryAbstraction userProfileRepositoryAbstraction;

  SignInWithEmailPasswordUseCase({
    required this.accountAccessRepositoryAbstraction,
    required this.supabaseSessionRepositoryAbstraction,
    required this.userProfileRepositoryAbstraction,
  });

  Future<Either<Failure, AuthenticatedAccountEntity>> call({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) async {
    final String normalizedEmail = email.trim().toLowerCase();
    if (!EmailValidator.validate(normalizedEmail) || password.isEmpty) {
      return Left(
        InvalidArgumentFailure(
          message: 'Enter your email and password',
          rawError: ArgumentError('Email or password was empty or invalid'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    final Either<Failure, SupabaseSessionEntity> signInResult =
        await accountAccessRepositoryAbstraction.signInWithEmailPassword(
          email: normalizedEmail,
          password: password,
          cancelToken: cancelToken,
        );
    if (signInResult.isLeft()) {
      return Left(
        signInResult.swap().getOrElse(
          () => throw StateError('Expected email sign-in failure'),
        ),
      );
    }

    final SupabaseSessionEntity session = signInResult.getOrElse(
      () => throw StateError('Expected an authenticated Supabase session'),
    );
    final Either<Failure, UserProfileLookupEntity> profileResult =
        await userProfileRepositoryAbstraction.getMyProfile(
          userId: session.userId,
          accessToken: session.accessToken,
          cancelToken: cancelToken,
        );
    if (profileResult.isLeft()) {
      await supabaseSessionRepositoryAbstraction.revokeUnpersistedSession(
        session: session,
      );
      return Left(
        profileResult.swap().getOrElse(
          () => throw StateError('Expected profile lookup failure'),
        ),
      );
    }

    final Either<Failure, Unit> persistResult =
        await supabaseSessionRepositoryAbstraction.persistSession(
          session: session,
          cancelToken: cancelToken,
        );
    if (persistResult.isLeft()) {
      return Left(
        persistResult.swap().getOrElse(
          () => throw StateError('Expected secure session persistence failure'),
        ),
      );
    }

    return Right(
      AuthenticatedAccountEntity(
        userId: session.userId,
        profileLookup: profileResult.getOrElse(
          () => throw StateError('Expected profile lookup result'),
        ),
      ),
    );
  }
}
```

### `lib/user/features/authentication/account_access/domain/use_cases/sign_out_account_use_case.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/relied_supabase_session_repository.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_logout_result_entity.dart';

class SignOutAccountUseCase {
  final SupabaseSessionRepositoryAbstraction
  supabaseSessionRepositoryAbstraction;

  SignOutAccountUseCase({required this.supabaseSessionRepositoryAbstraction});

  Future<Either<Failure, SupabaseLogoutResultEntity>> call({
    required CancelToken cancelToken,
  }) => supabaseSessionRepositoryAbstraction.logout(cancelToken: cancelToken);
}
```

### `lib/user/features/authentication/account_access/domain/use_cases/sign_up_with_email_use_case.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:email_validator/email_validator.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/bad_response/bad_response_failures.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/account_access_repository_abstraction.dart';

class SignUpWithEmailUseCase {
  final AccountAccessRepositoryAbstraction accountAccessRepositoryAbstraction;

  SignUpWithEmailUseCase({required this.accountAccessRepositoryAbstraction});

  Future<Either<Failure, VerificationChallengeEntity>> call({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) {
    final String normalizedEmail = email.trim().toLowerCase();
    if (!EmailValidator.validate(normalizedEmail)) {
      return Future.value(
        Left(
          InvalidArgumentFailure(
            message: 'Enter a valid email address',
            rawError: ArgumentError.value(email, 'email'),
            stackTrace: StackTrace.current,
          ),
        ),
      );
    }
    if (password.length < 8) {
      return Future.value(
        Left(
          InvalidArgumentFailure(
            message: 'Use a password with at least 8 characters',
            rawError: ArgumentError('Password was shorter than 8 characters'),
            stackTrace: StackTrace.current,
          ),
        ),
      );
    }

    return accountAccessRepositoryAbstraction.signUpWithEmail(
      email: normalizedEmail,
      password: password,
      cancelToken: cancelToken,
    );
  }
}
```

### `lib/user/features/authentication/account_access/domain/use_cases/start_oauth_sign_in_use_case.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/account_access_repository_abstraction.dart';

class StartOAuthSignInUseCase {
  final AccountAccessRepositoryAbstraction accountAccessRepositoryAbstraction;

  StartOAuthSignInUseCase({required this.accountAccessRepositoryAbstraction});

  Future<Either<Failure, OAuthAuthorizationRequestEntity>> call({
    required OAuthProvider provider,
    required String redirectUri,
  }) => accountAccessRepositoryAbstraction.startOAuthSignIn(
    provider: provider,
    redirectUri: redirectUri,
  );
}
```

### `lib/user/features/authentication/account_access/domain/use_cases/verify_account_code_use_case.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/bad_response/bad_response_failures.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/account_access_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/relied_supabase_session_repository.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/relied_user_profile_repository.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

class VerifyAccountCodeUseCase {
  final AccountAccessRepositoryAbstraction accountAccessRepositoryAbstraction;
  final SupabaseSessionRepositoryAbstraction
  supabaseSessionRepositoryAbstraction;
  final UserProfileRepositoryAbstraction userProfileRepositoryAbstraction;

  VerifyAccountCodeUseCase({
    required this.accountAccessRepositoryAbstraction,
    required this.supabaseSessionRepositoryAbstraction,
    required this.userProfileRepositoryAbstraction,
  });

  Future<Either<Failure, AuthenticatedAccountEntity>> call({
    required VerificationChallengeEntity challenge,
    required String code,
    required CancelToken cancelToken,
  }) async {
    if (!RegExp(r'^\d{4,10}$').hasMatch(code.trim())) {
      return Left(
        InvalidArgumentFailure(
          message: 'Enter the verification code from your message',
          rawError: ArgumentError.value(code, 'code'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    final Either<Failure, SupabaseSessionEntity> verificationResult =
        await accountAccessRepositoryAbstraction.verifyCode(
          challenge: challenge,
          code: code.trim(),
          cancelToken: cancelToken,
        );
    if (verificationResult.isLeft()) {
      return Left(
        verificationResult.swap().getOrElse(
          () => throw StateError('Expected verification failure'),
        ),
      );
    }

    final SupabaseSessionEntity session = verificationResult.getOrElse(
      () => throw StateError('Expected a verified Supabase session'),
    );
    final Either<Failure, UserProfileLookupEntity> profileResult =
        await userProfileRepositoryAbstraction.getMyProfile(
          userId: session.userId,
          accessToken: session.accessToken,
          cancelToken: cancelToken,
        );
    if (profileResult.isLeft()) {
      await supabaseSessionRepositoryAbstraction.revokeUnpersistedSession(
        session: session,
      );
      return Left(
        profileResult.swap().getOrElse(
          () => throw StateError('Expected profile lookup failure'),
        ),
      );
    }

    final Either<Failure, Unit> persistResult =
        await supabaseSessionRepositoryAbstraction.persistSession(
          session: session,
          cancelToken: cancelToken,
        );
    if (persistResult.isLeft()) {
      return Left(
        persistResult.swap().getOrElse(
          () => throw StateError('Expected secure session persistence failure'),
        ),
      );
    }

    return Right(
      AuthenticatedAccountEntity(
        userId: session.userId,
        profileLookup: profileResult.getOrElse(
          () => throw StateError('Expected profile lookup result'),
        ),
      ),
    );
  }
}
```

### `lib/user/features/authentication/account_access/feature_dependency_injection.dart`

```dart
import 'package:app_links/app_links.dart';
import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/features/user_profile/domain/repository_abstraction/user_profile_repository_abstraction.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/supabase_rest_configuration.dart';
import 'package:shopping/user/features/authentication/account_access/data/data.dart'
    as account_access_data;
import 'package:shopping/user/features/authentication/account_access/domain/domain.dart'
    as account_access_domain;
import 'package:shopping/user/features/authentication/account_access/presentation/presentation.dart'
    as account_access_presentation;
import 'package:shopping/user/features/authentication/supabase_session_management/domain/repository_abstraction/supabase_session_repository_abstraction.dart';

void registerAccountAccessFeatureDependencies({required GetIt serviceLocator}) {
  if (!serviceLocator.isRegistered<AppLinks>()) {
    serviceLocator.registerSingleton<AppLinks>(AppLinks());
  }

  serviceLocator.registerLazySingleton<
    account_access_domain.OAuthCallbackStreamAbstraction
  >(
    () => account_access_data.OAuthCallbackDataSource(
      appLinks: serviceLocator<AppLinks>(),
    ),
  );
  serviceLocator
      .registerLazySingleton<account_access_data.LocalDataSourceAbstraction>(
        () => account_access_data.LocalDataSourceImplementation(
          secureStorageHelper: serviceLocator<SecureStorageHelper>(),
        ),
      );
  serviceLocator
      .registerLazySingleton<account_access_data.RemoteDataSourceAbstraction>(
        () => account_access_data.RemoteDataSourceImplementation(
          dioHelper: serviceLocator<DioHelper>(),
          configuration: serviceLocator<SupabaseRestConfiguration>(),
        ),
      );
  serviceLocator.registerLazySingleton<
    account_access_domain.AccountAccessRepositoryAbstraction
  >(
    () => account_access_data.AccountAccessRepositoryImplementation(
      remoteDataSourceAbstraction:
          serviceLocator<account_access_data.RemoteDataSourceAbstraction>(),
      localDataSourceAbstraction:
          serviceLocator<account_access_data.LocalDataSourceAbstraction>(),
      configuration: serviceLocator<SupabaseRestConfiguration>(),
    ),
  );

  serviceLocator
      .registerLazySingleton<account_access_domain.SignUpWithEmailUseCase>(
        () => account_access_domain.SignUpWithEmailUseCase(
          accountAccessRepositoryAbstraction:
              serviceLocator<
                account_access_domain.AccountAccessRepositoryAbstraction
              >(),
        ),
      );
  serviceLocator
      .registerLazySingleton<account_access_domain.RequestPhoneOtpUseCase>(
        () => account_access_domain.RequestPhoneOtpUseCase(
          accountAccessRepositoryAbstraction:
              serviceLocator<
                account_access_domain.AccountAccessRepositoryAbstraction
              >(),
        ),
      );
  serviceLocator.registerLazySingleton<
    account_access_domain.SignInWithEmailPasswordUseCase
  >(
    () => account_access_domain.SignInWithEmailPasswordUseCase(
      accountAccessRepositoryAbstraction:
          serviceLocator<
            account_access_domain.AccountAccessRepositoryAbstraction
          >(),
      supabaseSessionRepositoryAbstraction:
          serviceLocator<SupabaseSessionRepositoryAbstraction>(),
      userProfileRepositoryAbstraction:
          serviceLocator<UserProfileRepositoryAbstraction>(),
    ),
  );
  serviceLocator
      .registerLazySingleton<account_access_domain.VerifyAccountCodeUseCase>(
        () => account_access_domain.VerifyAccountCodeUseCase(
          accountAccessRepositoryAbstraction:
              serviceLocator<
                account_access_domain.AccountAccessRepositoryAbstraction
              >(),
          supabaseSessionRepositoryAbstraction:
              serviceLocator<SupabaseSessionRepositoryAbstraction>(),
          userProfileRepositoryAbstraction:
              serviceLocator<UserProfileRepositoryAbstraction>(),
        ),
      );
  serviceLocator.registerLazySingleton<
    account_access_domain.ResendVerificationCodeUseCase
  >(
    () => account_access_domain.ResendVerificationCodeUseCase(
      accountAccessRepositoryAbstraction:
          serviceLocator<
            account_access_domain.AccountAccessRepositoryAbstraction
          >(),
    ),
  );
  serviceLocator
      .registerLazySingleton<account_access_domain.RestoreAccountAccessUseCase>(
        () => account_access_domain.RestoreAccountAccessUseCase(
          supabaseSessionRepositoryAbstraction:
              serviceLocator<SupabaseSessionRepositoryAbstraction>(),
          userProfileRepositoryAbstraction:
              serviceLocator<UserProfileRepositoryAbstraction>(),
        ),
      );
  serviceLocator
      .registerLazySingleton<account_access_domain.SignOutAccountUseCase>(
        () => account_access_domain.SignOutAccountUseCase(
          supabaseSessionRepositoryAbstraction:
              serviceLocator<SupabaseSessionRepositoryAbstraction>(),
        ),
      );
  serviceLocator
      .registerLazySingleton<account_access_domain.StartOAuthSignInUseCase>(
        () => account_access_domain.StartOAuthSignInUseCase(
          accountAccessRepositoryAbstraction:
              serviceLocator<
                account_access_domain.AccountAccessRepositoryAbstraction
              >(),
        ),
      );
  serviceLocator
      .registerLazySingleton<account_access_domain.CompleteOAuthSignInUseCase>(
        () => account_access_domain.CompleteOAuthSignInUseCase(
          accountAccessRepositoryAbstraction:
              serviceLocator<
                account_access_domain.AccountAccessRepositoryAbstraction
              >(),
          supabaseSessionRepositoryAbstraction:
              serviceLocator<SupabaseSessionRepositoryAbstraction>(),
          userProfileRepositoryAbstraction:
              serviceLocator<UserProfileRepositoryAbstraction>(),
        ),
      );
  serviceLocator
      .registerLazySingleton<account_access_domain.CancelOAuthSignInUseCase>(
        () => account_access_domain.CancelOAuthSignInUseCase(
          accountAccessRepositoryAbstraction:
              serviceLocator<
                account_access_domain.AccountAccessRepositoryAbstraction
              >(),
        ),
      );
  serviceLocator.registerLazySingleton<
    account_access_domain.RequestPasswordRecoveryUseCase
  >(
    () => account_access_domain.RequestPasswordRecoveryUseCase(
      accountAccessRepositoryAbstraction:
          serviceLocator<
            account_access_domain.AccountAccessRepositoryAbstraction
          >(),
    ),
  );
  serviceLocator.registerLazySingleton<
    account_access_domain.CompletePasswordRecoveryUseCase
  >(
    () => account_access_domain.CompletePasswordRecoveryUseCase(
      accountAccessRepositoryAbstraction:
          serviceLocator<
            account_access_domain.AccountAccessRepositoryAbstraction
          >(),
      supabaseSessionRepositoryAbstraction:
          serviceLocator<SupabaseSessionRepositoryAbstraction>(),
      userProfileRepositoryAbstraction:
          serviceLocator<UserProfileRepositoryAbstraction>(),
    ),
  );

  serviceLocator.registerFactory<
    account_access_presentation.AccountAccessCubit
  >(
    () => account_access_presentation.AccountAccessCubit(
      oauthCallbackDataSource:
          serviceLocator<
            account_access_domain.OAuthCallbackStreamAbstraction
          >(),
      configuration: serviceLocator<SupabaseRestConfiguration>(),
      signUpWithEmailUseCase:
          serviceLocator<account_access_domain.SignUpWithEmailUseCase>(),
      requestPhoneOtpUseCase:
          serviceLocator<account_access_domain.RequestPhoneOtpUseCase>(),
      signInWithEmailPasswordUseCase:
          serviceLocator<
            account_access_domain.SignInWithEmailPasswordUseCase
          >(),
      verifyAccountCodeUseCase:
          serviceLocator<account_access_domain.VerifyAccountCodeUseCase>(),
      resendVerificationCodeUseCase:
          serviceLocator<account_access_domain.ResendVerificationCodeUseCase>(),
      restoreAccountAccessUseCase:
          serviceLocator<account_access_domain.RestoreAccountAccessUseCase>(),
      signOutAccountUseCase:
          serviceLocator<account_access_domain.SignOutAccountUseCase>(),
      startOAuthSignInUseCase:
          serviceLocator<account_access_domain.StartOAuthSignInUseCase>(),
      completeOAuthSignInUseCase:
          serviceLocator<account_access_domain.CompleteOAuthSignInUseCase>(),
      cancelOAuthSignInUseCase:
          serviceLocator<account_access_domain.CancelOAuthSignInUseCase>(),
      requestPasswordRecoveryUseCase:
          serviceLocator<
            account_access_domain.RequestPasswordRecoveryUseCase
          >(),
      completePasswordRecoveryUseCase:
          serviceLocator<
            account_access_domain.CompletePasswordRecoveryUseCase
          >(),
    ),
  );
}
```

### `lib/user/features/authentication/account_access/feature.dart`

```dart
export 'data/data.dart';
export 'domain/domain.dart';
export 'feature_dependency_injection.dart';
export 'presentation/presentation.dart';
```

### `lib/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart`

```dart
import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/completed_user_profile_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_location_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart';
import 'package:shopping/user/core/services/remote/supabase_rest_configuration.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/oauth_callback_stream_abstraction.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/cancel_oauth_sign_in_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/complete_oauth_sign_in_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/complete_password_recovery_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/request_password_recovery_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/request_phone_otp_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/resend_verification_code_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/restore_account_access_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/sign_in_with_email_password_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/sign_out_account_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/sign_up_with_email_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/start_oauth_sign_in_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/verify_account_code_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_states.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/handlers/authentication_flow_handler.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/handlers/oauth_access_handler.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/handlers/password_recovery_handler.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/handlers/session_access_handler.dart';

class AccountAccessCubit extends Cubit<AccountAccessStates> {
  final OAuthCallbackStreamAbstraction oauthCallbackDataSource;
  final SupabaseRestConfiguration configuration;

  late final AuthenticationFlowHandler authenticationFlowHandler;
  late final SessionAccessHandler sessionAccessHandler;
  late final OAuthAccessHandler oauthAccessHandler;
  late final PasswordRecoveryHandler passwordRecoveryHandler;
  late final StreamSubscription<Uri> oauthSubscription;

  AccountAccessCubit({
    required this.oauthCallbackDataSource,
    required this.configuration,
    required SignUpWithEmailUseCase signUpWithEmailUseCase,
    required RequestPhoneOtpUseCase requestPhoneOtpUseCase,
    required SignInWithEmailPasswordUseCase signInWithEmailPasswordUseCase,
    required VerifyAccountCodeUseCase verifyAccountCodeUseCase,
    required ResendVerificationCodeUseCase resendVerificationCodeUseCase,
    required RestoreAccountAccessUseCase restoreAccountAccessUseCase,
    required SignOutAccountUseCase signOutAccountUseCase,
    required StartOAuthSignInUseCase startOAuthSignInUseCase,
    required CompleteOAuthSignInUseCase completeOAuthSignInUseCase,
    required CancelOAuthSignInUseCase cancelOAuthSignInUseCase,
    required RequestPasswordRecoveryUseCase requestPasswordRecoveryUseCase,
    required CompletePasswordRecoveryUseCase completePasswordRecoveryUseCase,
  }) : super(const AccountAccessInitial()) {
    authenticationFlowHandler = AuthenticationFlowHandler(
      cubit: this,
      signUpWithEmailUseCase: signUpWithEmailUseCase,
      requestPhoneOtpUseCase: requestPhoneOtpUseCase,
      signInWithEmailPasswordUseCase: signInWithEmailPasswordUseCase,
      verifyAccountCodeUseCase: verifyAccountCodeUseCase,
      resendVerificationCodeUseCase: resendVerificationCodeUseCase,
    );
    sessionAccessHandler = SessionAccessHandler(
      cubit: this,
      restoreAccountAccessUseCase: restoreAccountAccessUseCase,
      signOutAccountUseCase: signOutAccountUseCase,
    );
    oauthAccessHandler = OAuthAccessHandler(
      cubit: this,
      startOAuthSignInUseCase: startOAuthSignInUseCase,
      completeOAuthSignInUseCase: completeOAuthSignInUseCase,
      cancelOAuthSignInUseCase: cancelOAuthSignInUseCase,
    );
    passwordRecoveryHandler = PasswordRecoveryHandler(
      cubit: this,
      requestPasswordRecoveryUseCase: requestPasswordRecoveryUseCase,
      completePasswordRecoveryUseCase: completePasswordRecoveryUseCase,
    );
    oauthSubscription = oauthCallbackDataSource.callbackLinks.listen(
      (Uri uri) => handleOAuthCallback(uri: uri),
      onError: (Object error, StackTrace stackTrace) {
        emitFailure(message: 'Could not read the sign-in response.');
      },
    );
    unawaited(readInitialOAuthCallback());
  }

  Future<void> readInitialOAuthCallback() async {
    final Either<Failure, Uri?> result = await oauthCallbackDataSource
        .getInitialCallbackLink();
    if (isClosed) return;
    if (result.isLeft()) {
      if (state is AccountAccessRestoring) {
        sessionAccessHandler.cancelActiveRequest();
        emitStartupFailure('Could not read the sign-in response. Try again.');
      }
      return;
    }
    final Uri? uri = result.getOrElse(() => null);
    if (uri != null) handleOAuthCallback(uri: uri);
  }

  @override
  void emit(AccountAccessStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() async {
    await oauthSubscription.cancel();
    authenticationFlowHandler.dispose();
    sessionAccessHandler.dispose();
    oauthAccessHandler.dispose();
    passwordRecoveryHandler.dispose();
    await super.close();
  }

  Future<void> restoreAccount() => sessionAccessHandler.restoreAccount();

  Future<void> signUpWithEmail({
    required String email,
    required String password,
  }) => authenticationFlowHandler.signUpWithEmail(
    email: email,
    password: password,
  );

  Future<void> requestPhoneOtp({
    required String phone,
    required bool createUser,
    required String countryCode,
    required String countryKey,
  }) => authenticationFlowHandler.requestPhoneOtp(
    phone: phone,
    createUser: createUser,
    countryCode: countryCode,
    countryKey: countryKey,
  );

  Future<void> signInWithEmailPassword({
    required String email,
    required String password,
  }) => authenticationFlowHandler.signInWithEmailPassword(
    email: email,
    password: password,
  );

  Future<void> verifyCode({
    required VerificationChallengeEntity challenge,
    required String code,
  }) => authenticationFlowHandler.verifyCode(challenge: challenge, code: code);

  Future<void> resendCode({required VerificationChallengeEntity challenge}) =>
      authenticationFlowHandler.resendCode(challenge: challenge);

  Future<void> startOAuthSignIn({required OAuthProvider provider}) =>
      oauthAccessHandler.startSignIn(provider: provider);

  Future<void> cancelOAuthSignIn() => oauthAccessHandler.cancelSignIn();

  Future<void> requestPasswordRecovery({required String email}) =>
      passwordRecoveryHandler.requestRecovery(email: email);

  Future<void> completePasswordRecovery({
    required VerificationChallengeEntity challenge,
    required String code,
    required String newPassword,
  }) => passwordRecoveryHandler.completeRecovery(
    challenge: challenge,
    code: code,
    newPassword: newPassword,
  );

  Future<void> signOut() => sessionAccessHandler.signOut();

  void handleOAuthCallback({required Uri uri}) {
    if (!configuration.isConfigured) return;
    final Uri callbackUri = Uri.parse(
      SupabaseRestConfiguration.authCallbackUrl,
    );
    if (uri.scheme != callbackUri.scheme || uri.host != callbackUri.host) {
      return;
    }
    if (uri.path != callbackUri.path) return;
    if (state is AccountAccessRestoring) {
      sessionAccessHandler.cancelActiveRequest();
      emit(const AccountAccessInitial());
    }
    oauthAccessHandler.completeFromCallback(uri: uri);
  }

  void applyAuthenticatedAccount(AuthenticatedAccountEntity account) {
    final UserProfileLookupEntity lookup = account.profileLookup;
    final UserProfileEntity? profile = lookup.profile;
    final UserLocationEntity? homeLocation = lookup.homeLocation;
    if (profile != null && homeLocation != null && lookup.isReady) {
      emit(
        AccountAccessReady(
          profile: CompletedUserProfileEntity(
            profile: profile,
            homeLocation: homeLocation,
          ),
        ),
      );
      return;
    }
    emit(
      AccountAccessProfileRequired(
        userId: account.userId,
        profileLookup: lookup,
      ),
    );
  }

  void markProfileReady(CompletedUserProfileEntity profile) {
    emit(AccountAccessReady(profile: profile));
  }

  void emitWorking({
    required String message,
    VerificationChallengeEntity? challenge,
  }) {
    emit(AccountAccessWorking(message: message, challenge: challenge));
  }

  void emitFailure({
    required String message,
    VerificationChallengeEntity? challenge,
  }) {
    emit(AccountAccessFailure(message: message, challenge: challenge));
  }

  void emitStartupFailure(String message) {
    emit(AccountAccessStartupFailure(message: message));
  }

  void emitVerificationRequired(VerificationChallengeEntity challenge) {
    emit(AccountAccessVerificationRequired(challenge: challenge));
  }

  void leaveVerification() {
    emit(const AccountAccessSignedOut(remoteRevocationConfirmed: null));
  }

  void emitOAuthWaiting() {
    emit(const AccountAccessOAuthWaiting());
  }

  void emitSignedOut({required bool? remoteRevocationConfirmed}) {
    emit(
      AccountAccessSignedOut(
        remoteRevocationConfirmed: remoteRevocationConfirmed,
      ),
    );
  }
}
```

### `lib/user/features/authentication/account_access/presentation/controller/account_access_states.dart`

```dart
import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/completed_user_profile_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';

abstract class AccountAccessStates extends Equatable {
  const AccountAccessStates();

  @override
  List<Object?> get props => [];
}

class AccountAccessInitial extends AccountAccessStates {
  const AccountAccessInitial();
}

class AccountAccessRestoring extends AccountAccessStates {
  const AccountAccessRestoring();
}

class AccountAccessWorking extends AccountAccessStates {
  final String message;
  final VerificationChallengeEntity? challenge;

  const AccountAccessWorking({required this.message, required this.challenge});

  @override
  List<Object?> get props => [message, challenge];
}

class AccountAccessFailure extends AccountAccessStates {
  final String message;
  final VerificationChallengeEntity? challenge;

  const AccountAccessFailure({required this.message, required this.challenge});

  @override
  List<Object?> get props => [message, challenge];
}

class AccountAccessStartupFailure extends AccountAccessStates {
  final String message;

  const AccountAccessStartupFailure({required this.message});

  @override
  List<Object?> get props => [message];
}

class AccountAccessVerificationRequired extends AccountAccessStates {
  final VerificationChallengeEntity challenge;

  const AccountAccessVerificationRequired({required this.challenge});

  @override
  List<Object?> get props => [challenge];
}

class AccountAccessProfileRequired extends AccountAccessStates {
  final String userId;
  final UserProfileLookupEntity profileLookup;

  const AccountAccessProfileRequired({
    required this.userId,
    required this.profileLookup,
  });

  @override
  List<Object?> get props => [userId, profileLookup];
}

class AccountAccessReady extends AccountAccessStates {
  final CompletedUserProfileEntity profile;

  const AccountAccessReady({required this.profile});

  @override
  List<Object?> get props => [profile];
}

class AccountAccessSignedOut extends AccountAccessStates {
  final bool? remoteRevocationConfirmed;

  const AccountAccessSignedOut({required this.remoteRevocationConfirmed});

  @override
  List<Object?> get props => [remoteRevocationConfirmed];
}

class AccountAccessOAuthWaiting extends AccountAccessStates {
  const AccountAccessOAuthWaiting();
}
```

### `lib/user/features/authentication/account_access/presentation/controller/handlers/authentication_flow_handler.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/request_phone_otp_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/resend_verification_code_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/sign_in_with_email_password_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/sign_up_with_email_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/verify_account_code_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_states.dart';

class AuthenticationFlowHandler {
  final AccountAccessCubit cubit;
  final SignUpWithEmailUseCase signUpWithEmailUseCase;
  final RequestPhoneOtpUseCase requestPhoneOtpUseCase;
  final SignInWithEmailPasswordUseCase signInWithEmailPasswordUseCase;
  final VerifyAccountCodeUseCase verifyAccountCodeUseCase;
  final ResendVerificationCodeUseCase resendVerificationCodeUseCase;

  CancelToken? activeCancelToken;

  AuthenticationFlowHandler({
    required this.cubit,
    required this.signUpWithEmailUseCase,
    required this.requestPhoneOtpUseCase,
    required this.signInWithEmailPasswordUseCase,
    required this.verifyAccountCodeUseCase,
    required this.resendVerificationCodeUseCase,
  });

  bool get isBusy => cubit.state is AccountAccessWorking;

  Future<void> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    if (cubit.isClosed || isBusy) return;
    cubit.emitWorking(message: 'Sending confirmation code');
    activeCancelToken?.cancel();
    activeCancelToken = CancelToken();
    try {
      final Either<Failure, VerificationChallengeEntity> result =
          await signUpWithEmailUseCase.call(
            email: email,
            password: password,
            cancelToken: activeCancelToken!,
          );
      if (cubit.isClosed || activeCancelToken!.isCancelled) return;
      if (result.isLeft()) {
        cubit.emitFailure(
          message: result
              .swap()
              .getOrElse(
                () => throw StateError('Expected email-signup failure'),
              )
              .message,
        );
        return;
      }
      cubit.emitVerificationRequired(
        result.getOrElse(
          () => throw StateError('Expected an email verification challenge'),
        ),
      );
    } finally {
      activeCancelToken?.cancel();
      activeCancelToken = null;
    }
  }

  Future<void> requestPhoneOtp({
    required String phone,
    required bool createUser,
    required String countryCode,
    required String countryKey,
  }) async {
    if (cubit.isClosed || isBusy) return;
    cubit.emitWorking(message: 'Requesting SMS code');
    activeCancelToken?.cancel();
    activeCancelToken = CancelToken();
    try {
      final Either<Failure, VerificationChallengeEntity> result =
          await requestPhoneOtpUseCase.call(
            phone: phone,
            createUser: createUser,
            countryCode: countryCode,
            countryKey: countryKey,
            cancelToken: activeCancelToken!,
          );
      if (cubit.isClosed || activeCancelToken!.isCancelled) return;
      if (result.isLeft()) {
        cubit.emitFailure(
          message: result
              .swap()
              .getOrElse(
                () => throw StateError('Expected phone OTP request failure'),
              )
              .message,
        );
        return;
      }
      cubit.emitVerificationRequired(
        result.getOrElse(
          () => throw StateError('Expected a phone verification challenge'),
        ),
      );
    } finally {
      activeCancelToken?.cancel();
      activeCancelToken = null;
    }
  }

  Future<void> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    if (cubit.isClosed || isBusy) return;
    cubit.emitWorking(message: 'Signing in');
    activeCancelToken?.cancel();
    activeCancelToken = CancelToken();
    try {
      final Either<Failure, AuthenticatedAccountEntity> result =
          await signInWithEmailPasswordUseCase.call(
            email: email,
            password: password,
            cancelToken: activeCancelToken!,
          );
      if (cubit.isClosed || activeCancelToken!.isCancelled) return;
      if (result.isLeft()) {
        cubit.emitFailure(
          message: result
              .swap()
              .getOrElse(
                () => throw StateError('Expected email sign-in failure'),
              )
              .message,
        );
        return;
      }
      cubit.applyAuthenticatedAccount(
        result.getOrElse(
          () => throw StateError('Expected authenticated account data'),
        ),
      );
    } finally {
      activeCancelToken?.cancel();
      activeCancelToken = null;
    }
  }

  Future<void> verifyCode({
    required VerificationChallengeEntity challenge,
    required String code,
  }) async {
    if (cubit.isClosed || isBusy) return;
    cubit.emitWorking(message: 'Verifying code', challenge: challenge);
    activeCancelToken?.cancel();
    activeCancelToken = CancelToken();
    try {
      final Either<Failure, AuthenticatedAccountEntity> result =
          await verifyAccountCodeUseCase.call(
            challenge: challenge,
            code: code,
            cancelToken: activeCancelToken!,
          );
      if (cubit.isClosed || activeCancelToken!.isCancelled) return;
      if (result.isLeft()) {
        cubit.emitFailure(
          message: result
              .swap()
              .getOrElse(
                () => throw StateError('Expected verification failure'),
              )
              .message,
          challenge: challenge,
        );
        return;
      }
      cubit.applyAuthenticatedAccount(
        result.getOrElse(
          () => throw StateError('Expected authenticated account data'),
        ),
      );
    } finally {
      activeCancelToken?.cancel();
      activeCancelToken = null;
    }
  }

  Future<void> resendCode({
    required VerificationChallengeEntity challenge,
  }) async {
    if (cubit.isClosed || isBusy) return;
    cubit.emitWorking(message: 'Requesting another code', challenge: challenge);
    activeCancelToken?.cancel();
    activeCancelToken = CancelToken();
    try {
      final Either<Failure, Unit> result = await resendVerificationCodeUseCase
          .call(challenge: challenge, cancelToken: activeCancelToken!);
      if (cubit.isClosed || activeCancelToken!.isCancelled) return;
      if (result.isLeft()) {
        cubit.emitFailure(
          message: result
              .swap()
              .getOrElse(() => throw StateError('Expected code-resend failure'))
              .message,
          challenge: challenge,
        );
        return;
      }
      cubit.emitVerificationRequired(challenge);
    } finally {
      activeCancelToken?.cancel();
      activeCancelToken = null;
    }
  }

  void dispose() {
    activeCancelToken?.cancel();
    activeCancelToken = null;
  }
}
```

### `lib/user/features/authentication/account_access/presentation/controller/handlers/oauth_access_handler.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/services/remote/supabase_rest_configuration.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/cancel_oauth_sign_in_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/complete_oauth_sign_in_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/start_oauth_sign_in_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_states.dart';
import 'package:url_launcher/url_launcher.dart';

class OAuthAccessHandler {
  final AccountAccessCubit cubit;
  final StartOAuthSignInUseCase startOAuthSignInUseCase;
  final CompleteOAuthSignInUseCase completeOAuthSignInUseCase;
  final CancelOAuthSignInUseCase cancelOAuthSignInUseCase;

  CancelToken? activeCancelToken;

  OAuthAccessHandler({
    required this.cubit,
    required this.startOAuthSignInUseCase,
    required this.completeOAuthSignInUseCase,
    required this.cancelOAuthSignInUseCase,
  });

  Future<void> startSignIn({required OAuthProvider provider}) async {
    if (cubit.isClosed ||
        cubit.state is AccountAccessWorking ||
        cubit.state is AccountAccessOAuthWaiting) {
      return;
    }
    cubit.emitWorking(message: 'Opening secure sign-in');
    final Either<Failure, OAuthAuthorizationRequestEntity> requestResult =
        await startOAuthSignInUseCase.call(
          provider: provider,
          redirectUri: SupabaseRestConfiguration.authCallbackUrl,
        );
    if (cubit.isClosed) return;
    if (requestResult.isLeft()) {
      cubit.emitFailure(
        message: requestResult
            .swap()
            .getOrElse(() => throw StateError('Expected OAuth start failure'))
            .message,
      );
      return;
    }

    final OAuthAuthorizationRequestEntity request = requestResult.getOrElse(
      () => throw StateError('Expected OAuth authorization URI'),
    );
    cubit.emitOAuthWaiting();
    try {
      final bool launched = await launchUrl(
        request.authorizationUri,
        mode: LaunchMode.externalApplication,
      );
      if (cubit.isClosed || cubit.state is! AccountAccessOAuthWaiting) return;
      if (!launched) {
        await cancelPendingSignIn();
        cubit.emitFailure(
          message: 'Could not open the sign-in page. Please try again.',
        );
      }
    } catch (error, stackTrace) {
      await cancelPendingSignIn();
      if (cubit.isClosed) return;
      cubit.emitFailure(
        message: FailureMapper.fromObject(error, stackTrace).message,
      );
    }
  }

  Future<void> completeFromCallback({required Uri uri}) async {
    if (cubit.isClosed || cubit.state is AccountAccessWorking) return;
    final String? errorCode = uri.queryParameters['error'];
    final String? code = uri.queryParameters['code'];
    final String? state = uri.queryParameters['state'];
    if (errorCode != null || code == null || state == null) {
      await cancelPendingSignIn();
      if (cubit.isClosed) return;
      cubit.emitFailure(
        message: 'Sign-in was canceled or could not be completed.',
      );
      return;
    }

    cubit.emitWorking(message: 'Finishing secure sign-in');
    activeCancelToken?.cancel();
    activeCancelToken = CancelToken();
    try {
      final Either<Failure, AuthenticatedAccountEntity> result =
          await completeOAuthSignInUseCase.call(
            callback: OAuthCallbackEntity(code: code, state: state),
            cancelToken: activeCancelToken!,
          );
      if (cubit.isClosed || activeCancelToken!.isCancelled) return;
      if (result.isLeft()) {
        cubit.emitFailure(
          message: result
              .swap()
              .getOrElse(
                () => throw StateError('Expected OAuth completion failure'),
              )
              .message,
        );
        return;
      }
      cubit.applyAuthenticatedAccount(
        result.getOrElse(
          () => throw StateError('Expected authenticated account data'),
        ),
      );
    } finally {
      activeCancelToken?.cancel();
      activeCancelToken = null;
    }
  }

  Future<void> cancelSignIn() async {
    if (cubit.isClosed) return;
    activeCancelToken?.cancel();
    await cancelPendingSignIn();
    if (!cubit.isClosed) {
      cubit.emitFailure(message: 'Sign-in was canceled.');
    }
  }

  Future<void> cancelPendingSignIn() async {
    final Either<Failure, Unit> result = await cancelOAuthSignInUseCase.call();
    if (result.isLeft() && !cubit.isClosed) {
      cubit.emitFailure(
        message: result
            .swap()
            .getOrElse(() => throw StateError('Expected OAuth cleanup failure'))
            .message,
      );
    }
  }

  void dispose() {
    activeCancelToken?.cancel();
    activeCancelToken = null;
  }
}
```

### `lib/user/features/authentication/account_access/presentation/controller/handlers/password_recovery_handler.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/complete_password_recovery_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/request_password_recovery_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_states.dart';

class PasswordRecoveryHandler {
  final AccountAccessCubit cubit;
  final RequestPasswordRecoveryUseCase requestPasswordRecoveryUseCase;
  final CompletePasswordRecoveryUseCase completePasswordRecoveryUseCase;

  CancelToken? activeCancelToken;

  PasswordRecoveryHandler({
    required this.cubit,
    required this.requestPasswordRecoveryUseCase,
    required this.completePasswordRecoveryUseCase,
  });

  bool get isBusy => cubit.state is AccountAccessWorking;

  Future<void> requestRecovery({required String email}) async {
    if (cubit.isClosed || isBusy) return;
    cubit.emitWorking(message: 'Sending password reset code');
    activeCancelToken?.cancel();
    activeCancelToken = CancelToken();
    try {
      final Either<Failure, VerificationChallengeEntity> result =
          await requestPasswordRecoveryUseCase.call(
            email: email,
            cancelToken: activeCancelToken!,
          );
      if (cubit.isClosed || activeCancelToken!.isCancelled) return;
      if (result.isLeft()) {
        cubit.emitFailure(
          message: result
              .swap()
              .getOrElse(
                () => throw StateError('Expected recovery request failure'),
              )
              .message,
        );
        return;
      }
      cubit.emitVerificationRequired(
        result.getOrElse(
          () => throw StateError('Expected a password recovery challenge'),
        ),
      );
    } finally {
      activeCancelToken?.cancel();
      activeCancelToken = null;
    }
  }

  Future<void> completeRecovery({
    required VerificationChallengeEntity challenge,
    required String code,
    required String newPassword,
  }) async {
    if (cubit.isClosed || isBusy) return;
    cubit.emitWorking(message: 'Updating password', challenge: challenge);
    activeCancelToken?.cancel();
    activeCancelToken = CancelToken();
    try {
      final Either<Failure, AuthenticatedAccountEntity> result =
          await completePasswordRecoveryUseCase.call(
            challenge: challenge,
            code: code,
            newPassword: newPassword,
            cancelToken: activeCancelToken!,
          );
      if (cubit.isClosed || activeCancelToken!.isCancelled) return;
      if (result.isLeft()) {
        cubit.emitFailure(
          message: result
              .swap()
              .getOrElse(
                () => throw StateError('Expected password recovery failure'),
              )
              .message,
          challenge: challenge,
        );
        return;
      }
      cubit.applyAuthenticatedAccount(
        result.getOrElse(
          () => throw StateError('Expected authenticated account data'),
        ),
      );
    } finally {
      activeCancelToken?.cancel();
      activeCancelToken = null;
    }
  }

  void dispose() {
    activeCancelToken?.cancel();
    activeCancelToken = null;
  }
}
```

### `lib/user/features/authentication/account_access/presentation/controller/handlers/session_access_handler.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/restore_account_access_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/domain/use_cases/sign_out_account_use_case.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_states.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_logout_result_entity.dart';

class SessionAccessHandler {
  final AccountAccessCubit cubit;
  final RestoreAccountAccessUseCase restoreAccountAccessUseCase;
  final SignOutAccountUseCase signOutAccountUseCase;

  CancelToken? activeCancelToken;

  SessionAccessHandler({
    required this.cubit,
    required this.restoreAccountAccessUseCase,
    required this.signOutAccountUseCase,
  });

  Future<void> restoreAccount() async {
    if (cubit.isClosed || cubit.state is AccountAccessWorking) return;
    cubit.emit(const AccountAccessRestoring());
    activeCancelToken?.cancel();
    activeCancelToken = CancelToken();
    try {
      final Either<Failure, AccountAccessResolutionEntity> result =
          await restoreAccountAccessUseCase.call(
            cancelToken: activeCancelToken!,
          );
      if (cubit.isClosed || activeCancelToken!.isCancelled) return;
      if (result.isLeft()) {
        cubit.emitStartupFailure(
          result
              .swap()
              .getOrElse(
                () => throw StateError('Expected account restore failure'),
              )
              .message,
        );
        return;
      }

      final AccountAccessResolutionEntity resolution = result.getOrElse(
        () => throw StateError('Expected account restore result'),
      );
      final AuthenticatedAccountEntity? account =
          resolution.authenticatedAccount;
      if (account == null) {
        cubit.emitSignedOut(remoteRevocationConfirmed: null);
        return;
      }
      cubit.applyAuthenticatedAccount(account);
    } finally {
      activeCancelToken?.cancel();
      activeCancelToken = null;
    }
  }

  Future<void> signOut() async {
    if (cubit.isClosed || cubit.state is AccountAccessWorking) return;
    cubit.emitWorking(message: 'Signing out');
    activeCancelToken?.cancel();
    activeCancelToken = CancelToken();
    try {
      final Either<Failure, SupabaseLogoutResultEntity> result =
          await signOutAccountUseCase.call(cancelToken: activeCancelToken!);
      if (cubit.isClosed) return;
      if (result.isLeft()) {
        cubit.emitFailure(
          message: result
              .swap()
              .getOrElse(() => throw StateError('Expected sign-out failure'))
              .message,
        );
        return;
      }
      final SupabaseLogoutResultEntity logoutResult = result.getOrElse(
        () => throw StateError('Expected sign-out result'),
      );
      cubit.emitSignedOut(
        remoteRevocationConfirmed: logoutResult.remoteRevocationConfirmed,
      );
    } finally {
      activeCancelToken?.cancel();
      activeCancelToken = null;
    }
  }

  void cancelActiveRequest() {
    activeCancelToken?.cancel();
  }

  void dispose() {
    cancelActiveRequest();
  }
}
```

### `lib/user/features/authentication/account_access/presentation/presentation.dart`

```dart
export 'controller/account_access_cubit.dart';
export 'controller/account_access_states.dart';
export 'screen/account_access_screen.dart';
export 'screen/auth_gate_screen.dart';
export 'screen/verification_screen.dart';
```

### `lib/user/features/authentication/account_access/presentation/screen/account_access_screen.dart`

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:email_validator/email_validator.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';
import 'package:shopping/user/core/text_form_fields/unique_phone_form_field/country_picker/cubit/countries.dart';
import 'package:shopping/user/core/text_form_fields/unique_phone_form_field/country_picker/cubit/helpers.dart';
import 'package:shopping/user/core/text_form_fields/unique_phone_form_field/country_picker/presentation/widgets/custom_country_picker_button.dart';
import 'package:shopping/user/core/utils/international_phone_number.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_states.dart';

class AccountAccessScreen extends StatefulWidget {
  const AccountAccessScreen({super.key});

  @override
  State<AccountAccessScreen> createState() => AccountAccessScreenState();
}

class AccountAccessScreenState extends State<AccountAccessScreen> {
  final GlobalKey<FormState> emailFormKey = GlobalKey<FormState>();
  final GlobalKey<FormFieldState<String>> emailFieldKey =
      GlobalKey<FormFieldState<String>>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  bool isPhoneMode = false;
  bool isCreatingAccount = false;
  bool isPasswordVisible = false;
  String selectedCountryKey = 'EG';
  String selectedCountryCallingCode = '20';
  String? phoneError;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  Future<void> submitEmail() async {
    if (emailFormKey.currentState?.validate() != true) return;
    final AccountAccessCubit cubit = context.read<AccountAccessCubit>();
    if (isCreatingAccount) {
      await cubit.signUpWithEmail(
        email: emailController.text,
        password: passwordController.text,
      );
      return;
    }
    await cubit.signInWithEmailPassword(
      email: emailController.text,
      password: passwordController.text,
    );
  }

  Future<void> submitPhone() async {
    final PhoneNumber? parsedPhone = InternationalPhoneNumber.parseMobile(
      value: phoneController.text,
      countryCode: selectedCountryKey,
    );
    if (parsedPhone == null) {
      setState(() {
        phoneError = 'Enter a valid mobile number for this country.';
      });
      return;
    }
    setState(() {
      phoneError = null;
    });
    await context.read<AccountAccessCubit>().requestPhoneOtp(
      phone: parsedPhone.international,
      createUser: isCreatingAccount,
      countryCode: '+$selectedCountryCallingCode',
      countryKey: selectedCountryKey,
    );
  }

  Future<void> requestPasswordRecovery() async {
    if (emailFieldKey.currentState?.validate() != true) return;
    await context.read<AccountAccessCubit>().requestPasswordRecovery(
      email: emailController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool isSupabaseConfigured = context.select<AccountAccessCubit, bool>(
      (AccountAccessCubit cubit) => cubit.configuration.isConfigured,
    );
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: EdgeInsetsDirectional.fromSTEB(22.w, 36.h, 22.w, 32.h),
              children: [
                Container(
                  width: 56.r,
                  height: 56.r,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(18.r),
                  ),
                  child: Icon(
                    Icons.shopping_bag_outlined,
                    color: colors.onPrimaryContainer,
                    size: 28.r,
                  ),
                ),
                SizedBox(height: 22.h),
                Text(
                  'Welcome to Muzboot',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                if (!isSupabaseConfigured) ...[
                  SizedBox(height: 14.h),
                  Container(
                    padding: EdgeInsets.all(14.r),
                    decoration: BoxDecoration(
                      color: colors.errorContainer,
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Text(
                      'This build needs SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY. Pass them with --dart-define before signing in.',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.onErrorContainer),
                    ),
                  ),
                ],
                SizedBox(height: 8.h),
                Text(
                  isCreatingAccount
                      ? 'Create an account to get started.'
                      : 'Sign in to continue to your account.',
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
                SizedBox(height: 22.h),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('Sign in')),
                    ButtonSegment(value: true, label: Text('Create account')),
                  ],
                  selected: {isCreatingAccount},
                  onSelectionChanged: (Set<bool> selection) {
                    setState(() {
                      isCreatingAccount = selection.first;
                    });
                  },
                ),
                SizedBox(height: 12.h),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('Email')),
                    ButtonSegment(value: true, label: Text('Phone')),
                  ],
                  selected: {isPhoneMode},
                  onSelectionChanged: (Set<bool> selection) {
                    setState(() {
                      isPhoneMode = selection.first;
                    });
                  },
                ),
                SizedBox(height: 18.h),
                if (isPhoneMode) ...[
                  Text(
                    isCreatingAccount
                        ? 'Create an account with your phone'
                        : 'Sign in with a one-time code',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  SizedBox(height: 12.h),
                  TextFormField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.telephoneNumber],
                    decoration: InputDecoration(
                      labelText: 'Phone number',
                      hintText: 'Enter your mobile number',
                      errorText: phoneError,
                      prefixIcon: Padding(
                        padding: EdgeInsetsDirectional.only(start: 8.w),
                        child: CustomCountryPickerButton(
                          initialCountryCode: selectedCountryKey,
                          onCountryChanged: (Country country) {
                            setState(() {
                              selectedCountryKey = country.code;
                              selectedCountryCallingCode =
                                  country.phoneCallingCode;
                              phoneError = null;
                            });
                          },
                        ),
                      ),
                      prefixIconConstraints: const BoxConstraints(
                        minWidth: 0,
                        minHeight: 0,
                      ),
                    ),
                    onChanged: (String value) {
                      if (phoneError != null) {
                        setState(() {
                          phoneError = null;
                        });
                      }
                    },
                    onFieldSubmitted: (String value) => submitPhone(),
                  ),
                  SizedBox(height: 12.h),
                  Container(
                    padding: EdgeInsets.all(14.r),
                    decoration: BoxDecoration(
                      color: colors.tertiaryContainer,
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: colors.onTertiaryContainer,
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Text(
                            'Keep access to this number. If you lose it and have no recovery method, you may lose this account. A number reassigned by a carrier could receive its verification codes.',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colors.onTertiaryContainer),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 18.h),
                  BlocSelector<AccountAccessCubit, AccountAccessStates, bool>(
                    selector: (AccountAccessStates state) =>
                        state is AccountAccessWorking ||
                        state is AccountAccessRestoring,
                    builder: (BuildContext context, bool isWorking) {
                      return FilledButton(
                        onPressed: isWorking || !isSupabaseConfigured
                            ? null
                            : submitPhone,
                        child: isWorking
                            ? const CircularProgressIndicator()
                            : const Text('Send verification code'),
                      );
                    },
                  ),
                ] else ...[
                  Form(
                    key: emailFormKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          key: emailFieldKey,
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          decoration: const InputDecoration(
                            labelText: 'Email address',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          validator: (String? value) {
                            final String email = value?.trim() ?? '';
                            if (!EmailValidator.validate(email)) {
                              return 'Enter a valid email address.';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 14.h),
                        TextFormField(
                          controller: passwordController,
                          obscureText: !isPasswordVisible,
                          textInputAction: isCreatingAccount
                              ? TextInputAction.next
                              : TextInputAction.done,
                          autofillHints: isCreatingAccount
                              ? const [AutofillHints.newPassword]
                              : const [AutofillHints.password],
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              tooltip: isPasswordVisible
                                  ? 'Hide password'
                                  : 'Show password',
                              onPressed: () {
                                setState(() {
                                  isPasswordVisible = !isPasswordVisible;
                                });
                              },
                              icon: Icon(
                                isPasswordVisible
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                              ),
                            ),
                          ),
                          validator: (String? value) {
                            final String password = value ?? '';
                            if (password.isEmpty) return 'Enter your password.';
                            if (isCreatingAccount && password.length < 8) {
                              return 'Use at least 8 characters.';
                            }
                            return null;
                          },
                          onFieldSubmitted: (String value) {
                            if (!isCreatingAccount) submitEmail();
                          },
                        ),
                        if (isCreatingAccount) ...[
                          SizedBox(height: 14.h),
                          TextFormField(
                            controller: confirmPasswordController,
                            obscureText: !isPasswordVisible,
                            textInputAction: TextInputAction.done,
                            decoration: const InputDecoration(
                              labelText: 'Confirm password',
                              prefixIcon: Icon(Icons.lock_reset_outlined),
                            ),
                            validator: (String? value) {
                              if (value != passwordController.text) {
                                return 'Passwords do not match.';
                              }
                              return null;
                            },
                            onFieldSubmitted: (String value) => submitEmail(),
                          ),
                        ],
                        if (!isCreatingAccount) ...[
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: TextButton(
                              onPressed: isSupabaseConfigured
                                  ? requestPasswordRecovery
                                  : null,
                              child: const Text('Forgot password?'),
                            ),
                          ),
                        ],
                        SizedBox(height: 8.h),
                        BlocSelector<
                          AccountAccessCubit,
                          AccountAccessStates,
                          bool
                        >(
                          selector: (AccountAccessStates state) =>
                              state is AccountAccessWorking ||
                              state is AccountAccessRestoring,
                          builder: (BuildContext context, bool isWorking) {
                            return FilledButton(
                              onPressed: isWorking || !isSupabaseConfigured
                                  ? null
                                  : submitEmail,
                              child: isWorking
                                  ? const CircularProgressIndicator()
                                  : Text(
                                      isCreatingAccount
                                          ? 'Create account'
                                          : 'Sign in',
                                    ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
                SizedBox(height: 22.h),
                Row(
                  children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      child: Text(
                        'or continue with',
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ),
                    const Expanded(child: Divider()),
                  ],
                ),
                SizedBox(height: 16.h),
                BlocSelector<AccountAccessCubit, AccountAccessStates, bool>(
                  selector: (AccountAccessStates state) =>
                      state is AccountAccessWorking ||
                      state is AccountAccessRestoring,
                  builder: (BuildContext context, bool isWorking) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        OutlinedButton.icon(
                          onPressed: isWorking || !isSupabaseConfigured
                              ? null
                              : () => context
                                    .read<AccountAccessCubit>()
                                    .startOAuthSignIn(
                                      provider: OAuthProvider.google,
                                    ),
                          icon: const Icon(
                            Icons.g_mobiledata_rounded,
                            size: 28,
                          ),
                          label: const Text('Continue with Google'),
                        ),
                        SizedBox(height: 10.h),
                        OutlinedButton.icon(
                          onPressed: isWorking || !isSupabaseConfigured
                              ? null
                              : () => context
                                    .read<AccountAccessCubit>()
                                    .startOAuthSignIn(
                                      provider: OAuthProvider.apple,
                                    ),
                          icon: const Icon(Icons.apple_rounded),
                          label: const Text('Continue with Apple'),
                        ),
                      ],
                    );
                  },
                ),
                BlocSelector<AccountAccessCubit, AccountAccessStates, String?>(
                  selector: (AccountAccessStates state) {
                    if (state is AccountAccessFailure) return state.message;
                    if (state is AccountAccessStartupFailure) {
                      return state.message;
                    }
                    return null;
                  },
                  builder: (BuildContext context, String? failureMessage) {
                    if (failureMessage == null) return const SizedBox.shrink();
                    return Padding(
                      padding: EdgeInsets.only(top: 16.h),
                      child: Text(
                        failureMessage,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: colors.error),
                      ),
                    );
                  },
                ),
                BlocSelector<AccountAccessCubit, AccountAccessStates, bool?>(
                  selector: (AccountAccessStates state) =>
                      state is AccountAccessSignedOut
                      ? state.remoteRevocationConfirmed
                      : null,
                  builder:
                      (BuildContext context, bool? remoteRevocationConfirmed) {
                        if (remoteRevocationConfirmed != false) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: EdgeInsets.only(top: 14.h),
                          child: Text(
                            'You are signed out on this device. Remote sign-out could not be confirmed, so the current access token may remain valid until it expires.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        );
                      },
                ),
                BlocSelector<AccountAccessCubit, AccountAccessStates, bool>(
                  selector: (AccountAccessStates state) =>
                      state is AccountAccessOAuthWaiting,
                  builder: (BuildContext context, bool isWaiting) {
                    if (!isWaiting) return const SizedBox.shrink();
                    return Padding(
                      padding: EdgeInsets.only(top: 10.h),
                      child: TextButton(
                        onPressed: context
                            .read<AccountAccessCubit>()
                            .cancelOAuthSignIn,
                        child: const Text('Cancel sign-in'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

### `lib/user/features/authentication/account_access/presentation/screen/auth_gate_screen.dart`

```dart
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_states.dart';

class AuthGateScreen extends StatelessWidget {
  const AuthGateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: BlocSelector<AccountAccessCubit, AccountAccessStates, String>(
            selector: (AccountAccessStates state) =>
                state is AccountAccessRestoring
                ? 'Checking your secure session…'
                : state is AccountAccessWorking
                ? state.message
                : 'Preparing your account…',
            builder: (BuildContext context, String message) {
              return Padding(
                padding: EdgeInsets.all(28.r),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: colors.primary),
                    SizedBox(height: 18.h),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
```

### `lib/user/features/authentication/account_access/presentation/screen/supabase_home_screen.dart`

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_states.dart';

class SupabaseHomeScreen extends StatelessWidget {
  const SupabaseHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AccountAccessStates state = context.read<AccountAccessCubit>().state;
    if (state is! AccountAccessReady) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final String fullName = state.profile.profile.fullName;
    final String? imageLink = state.profile.profile.imageLink;
    final double latitude = state.profile.homeLocation.latitude;
    final double longitude = state.profile.homeLocation.longitude;
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your account'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: context.read<AccountAccessCubit>().signOut,
            icon: const Icon(Icons.logout_rounded),
          ),
          SizedBox(width: 8.w),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: EdgeInsets.all(22.r),
              children: [
                Container(
                  padding: EdgeInsets.all(20.r),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(22.r),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30.r,
                        foregroundImage: imageLink == null
                            ? null
                            : NetworkImage(imageLink),
                        child: imageLink == null
                            ? const Icon(Icons.person_outline_rounded)
                            : null,
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Signed in as',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: colors.onPrimaryContainer),
                            ),
                            SizedBox(height: 3.h),
                            Text(
                              fullName,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(color: colors.onPrimaryContainer),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(18.r),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Home',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'Latitude  ${latitude.toStringAsFixed(6)}\nLongitude  ${longitude.toStringAsFixed(6)}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20.h),
                Text(
                  'Your account and profile are connected to Supabase. Shopping features will be added in a later step.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
                BlocSelector<AccountAccessCubit, AccountAccessStates, String?>(
                  selector: (AccountAccessStates state) =>
                      state is AccountAccessFailure ? state.message : null,
                  builder: (BuildContext context, String? failureMessage) {
                    if (failureMessage == null) return const SizedBox.shrink();
                    return Padding(
                      padding: EdgeInsets.only(top: 16.h),
                      child: Text(
                        failureMessage,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: colors.error),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

### `lib/user/features/authentication/account_access/presentation/screen/verification_screen.dart`

```dart
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_states.dart';

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});

  @override
  State<VerificationScreen> createState() => VerificationScreenState();
}

class VerificationScreenState extends State<VerificationScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController codeController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  Timer? resendTimer;
  int resendSeconds = 60;

  VerificationChallengeEntity get challenge {
    final AccountAccessStates state = context.read<AccountAccessCubit>().state;
    if (state is AccountAccessVerificationRequired) return state.challenge;
    if (state is AccountAccessFailure && state.challenge != null) {
      return state.challenge!;
    }
    if (state is AccountAccessWorking && state.challenge != null) {
      return state.challenge!;
    }
    throw StateError('Verification screen opened without a challenge');
  }

  bool get isPasswordRecovery =>
      challenge.purpose == VerificationPurpose.passwordRecovery;

  @override
  void initState() {
    super.initState();
    startResendCooldown();
  }

  void startResendCooldown() {
    resendTimer?.cancel();
    setState(() {
      resendSeconds = 60;
    });
    resendTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (resendSeconds <= 1) {
        timer.cancel();
        setState(() {
          resendSeconds = 0;
        });
        return;
      }
      setState(() {
        resendSeconds--;
      });
    });
  }

  Future<void> submitCode() async {
    if (formKey.currentState?.validate() != true) return;
    final AccountAccessCubit cubit = context.read<AccountAccessCubit>();
    final VerificationChallengeEntity currentChallenge = challenge;
    if (isPasswordRecovery) {
      await cubit.completePasswordRecovery(
        challenge: currentChallenge,
        code: codeController.text,
        newPassword: newPasswordController.text,
      );
      return;
    }
    await cubit.verifyCode(
      challenge: currentChallenge,
      code: codeController.text,
    );
  }

  Future<void> resendCode() async {
    if (resendSeconds > 0) return;
    startResendCooldown();
    await context.read<AccountAccessCubit>().resendCode(challenge: challenge);
  }

  @override
  void dispose() {
    resendTimer?.cancel();
    codeController.dispose();
    newPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final VerificationChallengeEntity currentChallenge = challenge;
    final bool recovery =
        currentChallenge.purpose == VerificationPurpose.passwordRecovery;
    final String destination = currentChallenge.recipient;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to sign in',
          onPressed: context.read<AccountAccessCubit>().leaveVerification,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Verify your account'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: EdgeInsetsDirectional.fromSTEB(22.w, 20.h, 22.w, 32.h),
              children: [
                Icon(
                  recovery
                      ? Icons.lock_reset_rounded
                      : Icons.mark_email_read_outlined,
                  size: 42.r,
                  color: colors.primary,
                ),
                SizedBox(height: 18.h),
                Text(
                  recovery ? 'Reset your password' : 'Enter your code',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                SizedBox(height: 8.h),
                Text(
                  'We sent a verification code to $destination.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
                SizedBox(height: 26.h),
                Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: codeController,
                        keyboardType: TextInputType.number,
                        textInputAction: recovery
                            ? TextInputAction.next
                            : TextInputAction.done,
                        autofillHints: const [AutofillHints.oneTimeCode],
                        maxLength: 10,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(letterSpacing: 6),
                        decoration: const InputDecoration(
                          labelText: 'Verification code',
                          hintText: 'Enter the code',
                          counterText: '',
                        ),
                        validator: (String? value) {
                          if (!RegExp(r'^\d{4,10}$')
                              .hasMatch(value?.trim() ?? '')) {
                            return 'Enter the code from your message.';
                          }
                          return null;
                        },
                        onFieldSubmitted: (String value) {
                          if (!recovery) submitCode();
                        },
                      ),
                      if (recovery) ...[
                        SizedBox(height: 14.h),
                        TextFormField(
                          controller: newPasswordController,
                          obscureText: true,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.newPassword],
                          decoration: const InputDecoration(
                            labelText: 'New password',
                            prefixIcon: Icon(Icons.lock_outline_rounded),
                          ),
                          validator: (String? value) {
                            if ((value ?? '').length < 8) {
                              return 'Use at least 8 characters.';
                            }
                            return null;
                          },
                          onFieldSubmitted: (String value) => submitCode(),
                        ),
                      ],
                    ],
                  ),
                ),
                BlocSelector<AccountAccessCubit, AccountAccessStates, String?>(
                  selector: (AccountAccessStates state) =>
                      state is AccountAccessFailure ? state.message : null,
                  builder: (BuildContext context, String? errorMessage) {
                    if (errorMessage == null) return const SizedBox.shrink();
                    return Padding(
                      padding: EdgeInsets.only(top: 14.h),
                      child: Text(
                        errorMessage,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: colors.error),
                      ),
                    );
                  },
                ),
                SizedBox(height: 20.h),
                BlocSelector<AccountAccessCubit, AccountAccessStates, bool>(
                  selector: (AccountAccessStates state) =>
                      state is AccountAccessWorking,
                  builder: (BuildContext context, bool isWorking) {
                    return FilledButton(
                      onPressed: isWorking ? null : submitCode,
                      child: isWorking
                          ? const CircularProgressIndicator()
                          : Text(recovery ? 'Update password' : 'Verify code'),
                    );
                  },
                ),
                SizedBox(height: 10.h),
                TextButton(
                  onPressed: resendSeconds > 0 ? null : resendCode,
                  child: Text(
                    resendSeconds > 0
                        ? 'Resend code in ${resendSeconds}s'
                        : 'Resend code',
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(top: 10.h),
                  child: Text(
                    'If the code does not arrive, check your contact details and try again later.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

### `lib/user/features/authentication/supabase_session_management/data/data_source/local/local_data_source_abstraction.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class LocalDataSourceAbstraction {
  Future<Either<Failure, String?>> getRefreshToken();

  Future<Either<Failure, Unit>> saveRefreshToken({
    required String refreshToken,
  });

  Future<Either<Failure, Unit>> removeRefreshToken();
}
```

### `lib/user/features/authentication/supabase_session_management/data/data_source/local/local_data_source_implementation.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/data/data_source/local/local_data_source_abstraction.dart';

class LocalDataSourceImplementation implements LocalDataSourceAbstraction {
  static const String refreshTokenKey = 'supabase_refresh_token_v1';

  final SecureStorageHelper secureStorageHelper;

  LocalDataSourceImplementation({required this.secureStorageHelper});

  @override
  Future<Either<Failure, String?>> getRefreshToken() async {
    final Either<Failure, bool> containsResult = await secureStorageHelper
        .containsKey(key: refreshTokenKey);
    if (containsResult.isLeft()) {
      return Left(
        containsResult.swap().getOrElse(
          () => throw StateError('Expected a secure-storage failure'),
        ),
      );
    }

    final bool containsToken = containsResult.getOrElse(
      () => throw StateError('Expected a secure-storage lookup result'),
    );
    if (!containsToken) return const Right(null);

    final Either<Failure, String> tokenResult = await secureStorageHelper
        .getData(key: refreshTokenKey);
    if (tokenResult.isLeft()) {
      return Left(
        tokenResult.swap().getOrElse(
          () => throw StateError('Expected a secure-storage read failure'),
        ),
      );
    }

    return Right(
      tokenResult.getOrElse(
        () => throw StateError('Expected a stored refresh token'),
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> saveRefreshToken({
    required String refreshToken,
  }) => secureStorageHelper.saveData(key: refreshTokenKey, value: refreshToken);

  @override
  Future<Either<Failure, Unit>> removeRefreshToken() =>
      secureStorageHelper.removeData(key: refreshTokenKey);
}
```

### `lib/user/features/authentication/supabase_session_management/data/data_source/remote/remote_data_source_abstraction.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

abstract class RemoteDataSourceAbstraction {
  Future<Either<Failure, SupabaseSessionEntity>> refreshSession({
    required String refreshToken,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> revokeCurrentSession({
    required String accessToken,
    required CancelToken cancelToken,
  });
}
```

### `lib/user/features/authentication/supabase_session_management/data/data_source/remote/remote_data_source_implementation.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/supabase_rest_configuration.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/data/models/supabase_session_model.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

class RemoteDataSourceImplementation implements RemoteDataSourceAbstraction {
  final DioHelper dioHelper;
  final SupabaseRestConfiguration configuration;

  RemoteDataSourceImplementation({
    required this.dioHelper,
    required this.configuration,
  });

  Map<String, String> headers() => {
    'apikey': configuration.publishableKey,
    'Content-Type': 'application/json',
  };

  @override
  Future<Either<Failure, SupabaseSessionEntity>> refreshSession({
    required String refreshToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response<dynamic>> responseResult = await dioHelper
        .post<dynamic>(
          url: '${configuration.authUrl}/token',
          queryParameters: const {'grant_type': 'refresh_token'},
          data: {'refresh_token': refreshToken},
          accessToken: NoAccessToken(),
          options: Options(headers: headers()),
          cancelToken: cancelToken,
        );
    if (responseResult.isLeft()) {
      return Left(
        responseResult.swap().getOrElse(
          () => throw StateError('Expected a session-refresh failure'),
        ),
      );
    }

    final Response<dynamic> response = responseResult.getOrElse(
      () => throw StateError('Expected a session-refresh response'),
    );
    try {
      final dynamic responseData = response.data;
      if (responseData is! Map<String, dynamic>) {
        throw FormatException('Supabase session response was not an object');
      }
      final SupabaseSessionModel sessionModel = SupabaseSessionModel.fromJson(
        responseData,
      );
      return Right(sessionModel.toEntity());
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  @override
  Future<Either<Failure, Unit>> revokeCurrentSession({
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response<dynamic>> responseResult = await dioHelper
        .post<dynamic>(
          url: '${configuration.authUrl}/logout',
          queryParameters: const {'scope': 'local'},
          accessToken: SpecialAccessToken(accessToken),
          options: Options(headers: headers()),
          cancelToken: cancelToken,
        );
    if (responseResult.isLeft()) {
      return Left(
        responseResult.swap().getOrElse(
          () => throw StateError('Expected a session-revocation failure'),
        ),
      );
    }

    return const Right(unit);
  }
}
```

### `lib/user/features/authentication/supabase_session_management/data/data.dart`

```dart
export 'data_source/local/local_data_source_abstraction.dart';
export 'data_source/local/local_data_source_implementation.dart';
export 'data_source/remote/remote_data_source_abstraction.dart';
export 'data_source/remote/remote_data_source_implementation.dart';
export 'models/supabase_session_model.dart';
export 'repository_implementation/supabase_session_repository_implementation.dart';
```

### `lib/user/features/authentication/supabase_session_management/data/models/supabase_session_model.dart`

```dart
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

class SupabaseSessionModel {
  final String accessToken;
  final String refreshToken;
  final String userId;
  final DateTime expiresAt;
  final List<String> providers;

  const SupabaseSessionModel({
    required this.accessToken,
    required this.refreshToken,
    required this.userId,
    required this.expiresAt,
    required this.providers,
  });

  factory SupabaseSessionModel.fromJson(Map<String, dynamic> json) {
    final String accessToken = json['access_token'] as String? ?? '';
    final String refreshToken = json['refresh_token'] as String? ?? '';
    final dynamic userData = json['user'];
    final Map<String, dynamic>? user = userData is Map<String, dynamic>
        ? userData
        : null;
    final dynamic appMetadataValue = user?['app_metadata'];
    final Map<String, dynamic>? appMetadata =
        appMetadataValue is Map<String, dynamic> ? appMetadataValue : null;
    final dynamic providersValue = appMetadata?['providers'];
    final List<String> providers = [];
    if (providersValue != null) {
      if (providersValue is! List<dynamic>) {
        throw const FormatException('Supabase provider metadata was invalid');
      }
      for (final dynamic providerValue in providersValue) {
        if (providerValue is! String || providerValue.isEmpty) {
          throw const FormatException(
            'Supabase provider metadata was incomplete',
          );
        }
        providers.add(providerValue);
      }
    }
    final String userId = user?['id'] as String? ?? '';
    final dynamic expiresInValue = json['expires_in'];
    final int? expiresIn = expiresInValue is int
        ? expiresInValue
        : expiresInValue is num
        ? expiresInValue.toInt()
        : null;
    final dynamic expiresAtValue = json['expires_at'];
    final int? expiresAtEpoch = expiresAtValue is int
        ? expiresAtValue
        : expiresAtValue is num
        ? expiresAtValue.toInt()
        : null;

    if (accessToken.isEmpty ||
        refreshToken.isEmpty ||
        userId.isEmpty ||
        (expiresIn == null && expiresAtEpoch == null)) {
      throw FormatException('Supabase returned an incomplete session');
    }

    final DateTime expiresAt = expiresAtEpoch == null
        ? DateTime.now().add(Duration(seconds: expiresIn!))
        : DateTime.fromMillisecondsSinceEpoch(expiresAtEpoch * 1000);

    return SupabaseSessionModel(
      accessToken: accessToken,
      refreshToken: refreshToken,
      userId: userId,
      expiresAt: expiresAt,
      providers: providers,
    );
  }

  SupabaseSessionEntity toEntity() => SupabaseSessionEntity(
    accessToken: accessToken,
    refreshToken: refreshToken,
    userId: userId,
    expiresAt: expiresAt,
    providers: providers,
  );
}
```

### `lib/user/features/authentication/supabase_session_management/data/repository_implementation/supabase_session_repository_implementation.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/supabase_failure_mapper.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_logout_result_entity.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/repository_abstraction/supabase_session_repository_abstraction.dart';

class SupabaseSessionRepositoryImplementation
    implements SupabaseSessionRepositoryAbstraction {
  final LocalDataSourceAbstraction localDataSourceAbstraction;
  final RemoteDataSourceAbstraction remoteDataSourceAbstraction;

  SupabaseSessionEntity? currentSession;
  Future<Either<Failure, SupabaseSessionEntity>>? activeRefresh;

  SupabaseSessionRepositoryImplementation({
    required this.localDataSourceAbstraction,
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, Unit>> persistSession({
    required SupabaseSessionEntity session,
    required CancelToken cancelToken,
  }) async {
    if (cancelToken.isCancelled) {
      final CancelToken cleanupToken = CancelToken();
      try {
        await remoteDataSourceAbstraction.revokeCurrentSession(
          accessToken: session.accessToken,
          cancelToken: cleanupToken,
        );
      } finally {
        cleanupToken.cancel();
      }
      return Left(
        CancelledRequestFailure(
          rawError: StateError('Session persistence was cancelled'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    final Either<Failure, Unit> saveResult = await localDataSourceAbstraction
        .saveRefreshToken(refreshToken: session.refreshToken);
    if (saveResult.isLeft()) {
      final CancelToken cleanupToken = CancelToken();
      try {
        await remoteDataSourceAbstraction.revokeCurrentSession(
          accessToken: session.accessToken,
          cancelToken: cleanupToken,
        );
      } finally {
        cleanupToken.cancel();
      }
      return Left(
        saveResult.swap().getOrElse(
          () => throw StateError('Expected a refresh-token storage failure'),
        ),
      );
    }

    currentSession = session;
    return const Right(unit);
  }

  @override
  Future<Either<Failure, SupabaseSessionEntity?>> restoreSession({
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, String?> tokenResult =
        await localDataSourceAbstraction.getRefreshToken();
    if (tokenResult.isLeft()) {
      return Left(
        tokenResult.swap().getOrElse(
          () => throw StateError('Expected a refresh-token read failure'),
        ),
      );
    }

    final String? refreshToken = tokenResult.getOrElse(() => null);
    if (refreshToken == null) return const Right(null);

    final Either<Failure, SupabaseSessionEntity> refreshResult =
        await refreshSession(
          refreshToken: refreshToken,
          cancelToken: cancelToken,
        );
    if (refreshResult.isLeft()) {
      final Failure failure = refreshResult.swap().getOrElse(
        () => throw StateError('Expected a session-refresh failure'),
      );
      if (failure is RefreshTokenInvalidFailure ||
          failure is InvalidCredentialFailure ||
          failure is UnauthenticatedFailure) {
        final Either<Failure, Unit> removeResult =
            await localDataSourceAbstraction.removeRefreshToken();
        if (removeResult.isLeft()) {
          return Left(
            removeResult.swap().getOrElse(
              () => throw StateError('Expected session cleanup failure'),
            ),
          );
        }
        currentSession = null;
        return const Right(null);
      }
      return Left(failure);
    }

    return Right(
      refreshResult.getOrElse(
        () => throw StateError('Expected a refreshed session'),
      ),
    );
  }

  @override
  Future<Either<Failure, SupabaseSessionEntity>> getValidSession({
    required CancelToken cancelToken,
  }) async {
    final SupabaseSessionEntity? session = currentSession;
    if (session != null &&
        session.expiresAt.isAfter(
          DateTime.now().add(const Duration(seconds: 45)),
        )) {
      return Right(session);
    }

    final Either<Failure, String?> tokenResult =
        await localDataSourceAbstraction.getRefreshToken();
    if (tokenResult.isLeft()) {
      return Left(
        tokenResult.swap().getOrElse(
          () => throw StateError('Expected a refresh-token read failure'),
        ),
      );
    }

    final String? refreshToken = tokenResult.getOrElse(() => null);
    if (refreshToken == null) {
      return Left(
        UnauthenticatedFailure(
          rawError: StateError('No Supabase refresh token is stored'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    return refreshSession(refreshToken: refreshToken, cancelToken: cancelToken);
  }

  Future<Either<Failure, SupabaseSessionEntity>> refreshSession({
    required String refreshToken,
    required CancelToken cancelToken,
  }) async {
    final Future<Either<Failure, SupabaseSessionEntity>>? existingRefresh =
        activeRefresh;
    if (existingRefresh != null) return existingRefresh;

    final Future<Either<Failure, SupabaseSessionEntity>> refreshFuture =
        refreshAndPersistSession(
          refreshToken: refreshToken,
          cancelToken: cancelToken,
        );
    activeRefresh = refreshFuture;

    try {
      return await refreshFuture;
    } finally {
      if (identical(activeRefresh, refreshFuture)) activeRefresh = null;
    }
  }

  Future<Either<Failure, SupabaseSessionEntity>> refreshAndPersistSession({
    required String refreshToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, SupabaseSessionEntity> refreshResult =
        await remoteDataSourceAbstraction.refreshSession(
          refreshToken: refreshToken,
          cancelToken: cancelToken,
        );
    if (refreshResult.isLeft()) {
      final Failure rawFailure = refreshResult.swap().getOrElse(
        () => throw StateError('Expected a session-refresh failure'),
      );
      return Left(
        SupabaseFailureMapper.mapFailure(
          failure: rawFailure,
          context: SupabaseFailureContext.sessionRefresh,
        ),
      );
    }

    final SupabaseSessionEntity refreshedSession = refreshResult.getOrElse(
      () => throw StateError('Expected refreshed session data'),
    );
    final Either<Failure, Unit> saveResult = await localDataSourceAbstraction
        .saveRefreshToken(refreshToken: refreshedSession.refreshToken);
    if (saveResult.isLeft()) {
      currentSession = null;
      final CancelToken cleanupToken = CancelToken();
      try {
        await remoteDataSourceAbstraction.revokeCurrentSession(
          accessToken: refreshedSession.accessToken,
          cancelToken: cleanupToken,
        );
        await localDataSourceAbstraction.removeRefreshToken();
      } finally {
        cleanupToken.cancel();
      }
      return Left(
        saveResult.swap().getOrElse(
          () => throw StateError('Expected refresh-token rotation failure'),
        ),
      );
    }

    currentSession = refreshedSession;
    return Right(refreshedSession);
  }

  @override
  Future<Either<Failure, Unit>> revokeUnpersistedSession({
    required SupabaseSessionEntity session,
  }) async {
    final CancelToken cleanupToken = CancelToken();
    try {
      return await remoteDataSourceAbstraction.revokeCurrentSession(
        accessToken: session.accessToken,
        cancelToken: cleanupToken,
      );
    } finally {
      cleanupToken.cancel();
    }
  }

  @override
  Future<Either<Failure, SupabaseLogoutResultEntity>> logout({
    required CancelToken cancelToken,
  }) async {
    final SupabaseSessionEntity? session = currentSession;
    bool remoteRevocationConfirmed = false;

    if (session != null) {
      final Either<Failure, Unit> revokeResult =
          await remoteDataSourceAbstraction.revokeCurrentSession(
            accessToken: session.accessToken,
            cancelToken: cancelToken,
          );
      remoteRevocationConfirmed = revokeResult.isRight();
    }

    final Either<Failure, Unit> removeResult = await localDataSourceAbstraction
        .removeRefreshToken();
    if (removeResult.isLeft()) {
      return Left(
        removeResult.swap().getOrElse(
          () => throw StateError('Expected local session cleanup failure'),
        ),
      );
    }

    currentSession = null;
    return Right(
      SupabaseLogoutResultEntity(
        remoteRevocationConfirmed: remoteRevocationConfirmed,
      ),
    );
  }
}
```

### `lib/user/features/authentication/supabase_session_management/domain/domain.dart`

```dart
export 'entities/supabase_logout_result_entity.dart';
export 'entities/supabase_session_entity.dart';
export 'repository_abstraction/supabase_session_repository_abstraction.dart';
```

### `lib/user/features/authentication/supabase_session_management/domain/entities/supabase_logout_result_entity.dart`

```dart
import 'package:equatable/equatable.dart';

class SupabaseLogoutResultEntity extends Equatable {
  final bool remoteRevocationConfirmed;

  const SupabaseLogoutResultEntity({required this.remoteRevocationConfirmed});

  @override
  List<Object?> get props => [remoteRevocationConfirmed];
}
```

### `lib/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart`

```dart
import 'package:equatable/equatable.dart';

class SupabaseSessionEntity extends Equatable {
  final String accessToken;
  final String refreshToken;
  final String userId;
  final DateTime expiresAt;
  final List<String> providers;

  const SupabaseSessionEntity({
    required this.accessToken,
    required this.refreshToken,
    required this.userId,
    required this.expiresAt,
    this.providers = const [],
  });

  bool isExpiredAt(DateTime now) => !expiresAt.isAfter(now);

  bool get hasEmailPasswordIdentity => providers.contains('email');

  @override
  List<Object?> get props => [
    accessToken,
    refreshToken,
    userId,
    expiresAt,
    providers,
  ];
}
```

### `lib/user/features/authentication/supabase_session_management/domain/repository_abstraction/supabase_session_repository_abstraction.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_logout_result_entity.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

abstract class SupabaseSessionRepositoryAbstraction {
  Future<Either<Failure, Unit>> persistSession({
    required SupabaseSessionEntity session,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, SupabaseSessionEntity?>> restoreSession({
    required CancelToken cancelToken,
  });

  Future<Either<Failure, SupabaseSessionEntity>> getValidSession({
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> revokeUnpersistedSession({
    required SupabaseSessionEntity session,
  });

  Future<Either<Failure, SupabaseLogoutResultEntity>> logout({
    required CancelToken cancelToken,
  });
}
```

### `lib/user/features/authentication/supabase_session_management/feature_dependency_injection.dart`

```dart
import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/supabase_rest_configuration.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/data/data.dart'
    as supabase_session_data;
import 'package:shopping/user/features/authentication/supabase_session_management/domain/domain.dart'
    as supabase_session_domain;

void registerSupabaseSessionManagementFeatureDependencies({
  required GetIt serviceLocator,
}) {
  serviceLocator
      .registerLazySingleton<supabase_session_data.LocalDataSourceAbstraction>(
        () => supabase_session_data.LocalDataSourceImplementation(
          secureStorageHelper: serviceLocator<SecureStorageHelper>(),
        ),
      );
  serviceLocator
      .registerLazySingleton<supabase_session_data.RemoteDataSourceAbstraction>(
        () => supabase_session_data.RemoteDataSourceImplementation(
          dioHelper: serviceLocator<DioHelper>(),
          configuration: serviceLocator<SupabaseRestConfiguration>(),
        ),
      );
  serviceLocator.registerLazySingleton<
    supabase_session_domain.SupabaseSessionRepositoryAbstraction
  >(
    () => supabase_session_data.SupabaseSessionRepositoryImplementation(
      localDataSourceAbstraction:
          serviceLocator<supabase_session_data.LocalDataSourceAbstraction>(),
      remoteDataSourceAbstraction:
          serviceLocator<supabase_session_data.RemoteDataSourceAbstraction>(),
    ),
  );
}
```

### `lib/user/features/authentication/supabase_session_management/feature.dart`

```dart
export 'data/data.dart';
export 'domain/domain.dart';
export 'feature_dependency_injection.dart';
```

### `lib/user/core/features/user_profile/data/data_source/local/local_data_source_abstraction.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_profile/data/models/profile_image_data_model.dart';

abstract class LocalDataSourceAbstraction {
  Future<Either<Failure, ProfileImageDataModel>> readProfileImage({
    required String imagePath,
    required String mimeType,
  });
}
```

### `lib/user/core/features/user_profile/data/data_source/local/local_data_source_implementation.dart`

```dart
import 'dart:io';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/failures/media_failures/media_failures.dart';
import 'package:shopping/user/core/features/user_profile/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/core/features/user_profile/data/models/profile_image_data_model.dart';

class LocalDataSourceImplementation implements LocalDataSourceAbstraction {
  static const int maximumImageBytes = 5242880;

  @override
  Future<Either<Failure, ProfileImageDataModel>> readProfileImage({
    required String imagePath,
    required String mimeType,
  }) async {
    final String imageExtension = switch (mimeType) {
      'image/jpeg' => 'jpg',
      'image/png' => 'png',
      'image/webp' => 'webp',
      _ => '',
    };
    if (imageExtension.isEmpty) {
      return Left(
        MediaDecodeFailure(
          rawError: FormatException('Unsupported profile image type'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    try {
      final File imageFile = File(imagePath);
      final bool exists = await imageFile.exists();
      if (!exists) {
        return Left(
          MediaDecodeFailure(
            rawError: FileSystemException('Profile image was not found'),
            stackTrace: StackTrace.current,
          ),
        );
      }

      final Uint8List imageBytes = await imageFile.readAsBytes();
      if (imageBytes.isEmpty || imageBytes.length > maximumImageBytes) {
        return Left(
          MediaFailure(
            message: 'Choose an image smaller than 5 MB',
            rawError: StateError('Profile image size was outside the limit'),
            stackTrace: StackTrace.current,
          ),
        );
      }

      return Right(
        ProfileImageDataModel(
          bytes: imageBytes,
          mimeType: mimeType,
          extension: imageExtension,
        ),
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }
}
```

### `lib/user/core/features/user_profile/data/data_source/remote/remote_data_source_abstraction.dart`

```dart
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_profile/data/models/completed_user_profile_model.dart';
import 'package:shopping/user/core/features/user_profile/data/models/uploaded_avatar_model.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_location_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_entity.dart';

abstract class RemoteDataSourceAbstraction {
  Future<Either<Failure, UserProfileEntity?>> getMyProfile({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, UserLocationEntity?>> getHomeLocation({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, UploadedAvatarModel>> uploadAvatar({
    required String userId,
    required Uint8List imageBytes,
    required String mimeType,
    required String extension,
    required String accessToken,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> deleteAvatar({
    required String objectPath,
    required String accessToken,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, CompletedUserProfileModel>> completeMyProfile({
    required String fullName,
    required String? imageLink,
    required double latitude,
    required double longitude,
    required String accessToken,
    required CancelToken cancelToken,
  });
}
```

### `lib/user/core/features/user_profile/data/data_source/remote/remote_data_source_implementation.dart`

```dart
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/failures/supabase_failure_mapper.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/supabase_rest_configuration.dart';
import 'package:shopping/user/core/features/user_profile/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/user_profile/data/models/completed_user_profile_model.dart';
import 'package:shopping/user/core/features/user_profile/data/models/uploaded_avatar_model.dart';
import 'package:shopping/user/core/features/user_profile/data/models/user_location_model.dart';
import 'package:shopping/user/core/features/user_profile/data/models/user_profile_model.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_location_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_entity.dart';

class RemoteDataSourceImplementation implements RemoteDataSourceAbstraction {
  static const String avatarBucket = 'avatars';

  final DioHelper dioHelper;
  final SupabaseRestConfiguration configuration;

  RemoteDataSourceImplementation({
    required this.dioHelper,
    required this.configuration,
  });

  Options jsonOptions() => Options(
    headers: {
      'apikey': configuration.publishableKey,
      'Content-Type': 'application/json',
    },
  );

  Options authenticatedJsonOptions() => Options(
    headers: {
      'apikey': configuration.publishableKey,
      'Content-Type': 'application/json',
    },
  );

  @override
  Future<Either<Failure, UserProfileEntity?>> getMyProfile({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response<List<dynamic>>> responseResult =
        await dioHelper.get<List<dynamic>>(
          url: '${configuration.restUrl}/users',
          queryParameters: {
            'select': 'id,full_name,image_link',
            'id': 'eq.$userId',
          },
          accessToken: SpecialAccessToken(accessToken),
          options: authenticatedJsonOptions(),
          cancelToken: cancelToken,
        );
    if (responseResult.isLeft()) {
      final Failure failure = responseResult.swap().getOrElse(
        () => throw StateError('Expected a profile read failure'),
      );
      return Left(
        SupabaseFailureMapper.mapFailure(
          failure: failure,
          context: SupabaseFailureContext.profile,
        ),
      );
    }

    final Response<List<dynamic>> response = responseResult.getOrElse(
      () => throw StateError('Expected a profile read response'),
    );
    final dynamic responseData = response.data;
    if (responseData is! List<dynamic> || responseData.length > 1) {
      return Left(
        InvalidResponseFailure(
          rawError: responseData,
          stackTrace: StackTrace.current,
        ),
      );
    }
    if (responseData.isEmpty) return const Right(null);

    try {
      final dynamic row = responseData.single;
      if (row is! Map<String, dynamic>) {
        throw const FormatException('Profile row was not an object');
      }
      return Right(UserProfileModel.fromJson(row).toEntity());
    } on FormatException catch (error, stackTrace) {
      return Left(
        InvalidResponseFailure(
          message: error.message,
          rawError: error,
          stackTrace: stackTrace,
        ),
      );
    } on TypeError catch (error, stackTrace) {
      return Left(
        InvalidResponseFailure(rawError: error, stackTrace: stackTrace),
      );
    }
  }

  @override
  Future<Either<Failure, UserLocationEntity?>> getHomeLocation({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response<List<dynamic>>> responseResult =
        await dioHelper.get<List<dynamic>>(
          url: '${configuration.restUrl}/user_locations',
          queryParameters: {
            'select': 'id,user_id,name,latitude,longitude',
            'user_id': 'eq.$userId',
            'name': 'eq.Home',
          },
          accessToken: SpecialAccessToken(accessToken),
          options: authenticatedJsonOptions(),
          cancelToken: cancelToken,
        );
    if (responseResult.isLeft()) {
      final Failure failure = responseResult.swap().getOrElse(
        () => throw StateError('Expected a Home location read failure'),
      );
      return Left(
        SupabaseFailureMapper.mapFailure(
          failure: failure,
          context: SupabaseFailureContext.profile,
        ),
      );
    }

    final Response<List<dynamic>> response = responseResult.getOrElse(
      () => throw StateError('Expected a Home location read response'),
    );
    final dynamic responseData = response.data;
    if (responseData is! List<dynamic> || responseData.length > 1) {
      return Left(
        InvalidResponseFailure(
          rawError: responseData,
          stackTrace: StackTrace.current,
        ),
      );
    }
    if (responseData.isEmpty) return const Right(null);

    try {
      final dynamic row = responseData.single;
      if (row is! Map<String, dynamic>) {
        throw const FormatException('Home location row was not an object');
      }
      final UserLocationModel locationModel = UserLocationModel.fromJson(row);
      if (locationModel.userId != userId || locationModel.name != 'Home') {
        throw const FormatException('Home location ownership did not match');
      }
      return Right(locationModel.toEntity());
    } on FormatException catch (error, stackTrace) {
      return Left(
        InvalidResponseFailure(
          message: error.message,
          rawError: error,
          stackTrace: stackTrace,
        ),
      );
    } on TypeError catch (error, stackTrace) {
      return Left(
        InvalidResponseFailure(rawError: error, stackTrace: stackTrace),
      );
    }
  }

  @override
  Future<Either<Failure, UploadedAvatarModel>> uploadAvatar({
    required String userId,
    required Uint8List imageBytes,
    required String mimeType,
    required String extension,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    final Random secureRandom = Random.secure();
    final List<int> randomBytes = [];
    for (int byteIndex = 0; byteIndex < 18; byteIndex++) {
      randomBytes.add(secureRandom.nextInt(256));
    }
    final String randomName = base64Url.encode(randomBytes).replaceAll('=', '');
    final String fileName = '$randomName.$extension';
    final String objectPath = '$userId/$fileName';
    final String encodedPath = objectPath
        .split('/')
        .map(Uri.encodeComponent)
        .join('/');
    final Either<Failure, Response<dynamic>> responseResult = await dioHelper
        .post<dynamic>(
          url: '${configuration.storageUrl}/object/$avatarBucket/$encodedPath',
          data: imageBytes,
          accessToken: SpecialAccessToken(accessToken),
          options: Options(
            headers: {
              'apikey': configuration.publishableKey,
              'Content-Type': mimeType,
              'x-upsert': 'false',
            },
          ),
          cancelToken: cancelToken,
        );
    if (responseResult.isLeft()) {
      final Failure failure = responseResult.swap().getOrElse(
        () => throw StateError('Expected an avatar upload failure'),
      );
      return Left(
        SupabaseFailureMapper.mapFailure(
          failure: failure,
          context: SupabaseFailureContext.profile,
        ),
      );
    }

    final String publicUrl =
        '${configuration.storageUrl}/object/public/$avatarBucket/$encodedPath';
    return Right(
      UploadedAvatarModel(objectPath: objectPath, publicUrl: publicUrl),
    );
  }

  @override
  Future<Either<Failure, Unit>> deleteAvatar({
    required String objectPath,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response<dynamic>> responseResult = await dioHelper
        .delete<dynamic>(
          url: '${configuration.storageUrl}/object/$avatarBucket',
          data: {
            'prefixes': [objectPath],
          },
          accessToken: SpecialAccessToken(accessToken),
          options: jsonOptions(),
          cancelToken: cancelToken,
        );
    if (responseResult.isLeft()) {
      return Left(
        responseResult.swap().getOrElse(
          () => throw StateError('Expected an avatar cleanup failure'),
        ),
      );
    }
    return const Right(unit);
  }

  @override
  Future<Either<Failure, CompletedUserProfileModel>> completeMyProfile({
    required String fullName,
    required String? imageLink,
    required double latitude,
    required double longitude,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response<dynamic>> responseResult = await dioHelper
        .post<dynamic>(
          url: '${configuration.restUrl}/rpc/complete_my_profile',
          data: {
            'full_name_input': fullName,
            'image_link_input': imageLink,
            'latitude_input': latitude,
            'longitude_input': longitude,
          },
          accessToken: SpecialAccessToken(accessToken),
          options: jsonOptions(),
          cancelToken: cancelToken,
        );
    if (responseResult.isLeft()) {
      final Failure failure = responseResult.swap().getOrElse(
        () => throw StateError('Expected a profile completion failure'),
      );
      return Left(
        SupabaseFailureMapper.mapFailure(
          failure: failure,
          context: SupabaseFailureContext.profile,
        ),
      );
    }

    final Response<dynamic> response = responseResult.getOrElse(
      () => throw StateError('Expected a profile completion response'),
    );
    try {
      final dynamic responseData = response.data;
      if (responseData is! Map<String, dynamic>) {
        throw const FormatException('Profile completion response was invalid');
      }
      return Right(CompletedUserProfileModel.fromJson(responseData));
    } on FormatException catch (error, stackTrace) {
      return Left(
        InvalidResponseFailure(
          message: error.message,
          rawError: error,
          stackTrace: stackTrace,
        ),
      );
    } on TypeError catch (error, stackTrace) {
      return Left(
        InvalidResponseFailure(rawError: error, stackTrace: stackTrace),
      );
    }
  }
}
```

### `lib/user/core/features/user_profile/data/data.dart`

```dart
export 'data_source/local/local_data_source_abstraction.dart';
export 'data_source/local/local_data_source_implementation.dart';
export 'data_source/remote/remote_data_source_abstraction.dart';
export 'data_source/remote/remote_data_source_implementation.dart';
export 'models/completed_user_profile_model.dart';
export 'models/profile_image_data_model.dart';
export 'models/uploaded_avatar_model.dart';
export 'models/user_location_model.dart';
export 'models/user_profile_model.dart';
export 'repository_implementation/user_profile_repository_implementation.dart';
```

### `lib/user/core/features/user_profile/data/models/completed_user_profile_model.dart`

```dart
import 'package:shopping/user/core/features/user_profile/data/models/user_location_model.dart';
import 'package:shopping/user/core/features/user_profile/data/models/user_profile_model.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/completed_user_profile_entity.dart';

class CompletedUserProfileModel {
  final UserProfileModel profile;
  final UserLocationModel homeLocation;

  const CompletedUserProfileModel({
    required this.profile,
    required this.homeLocation,
  });

  factory CompletedUserProfileModel.fromJson(Map<String, dynamic> json) {
    final dynamic profileValue = json['user'];
    final dynamic homeValue = json['home'];
    if (profileValue is! Map<String, dynamic> ||
        homeValue is! Map<String, dynamic>) {
      throw const FormatException('Completed profile response was incomplete');
    }

    return CompletedUserProfileModel(
      profile: UserProfileModel.fromJson(profileValue),
      homeLocation: UserLocationModel.fromJson(homeValue),
    );
  }

  CompletedUserProfileEntity toEntity() => CompletedUserProfileEntity(
    profile: profile.toEntity(),
    homeLocation: homeLocation.toEntity(),
  );
}
```

### `lib/user/core/features/user_profile/data/models/profile_image_data_model.dart`

```dart
import 'dart:typed_data';

class ProfileImageDataModel {
  final Uint8List bytes;
  final String mimeType;
  final String extension;

  const ProfileImageDataModel({
    required this.bytes,
    required this.mimeType,
    required this.extension,
  });
}
```

### `lib/user/core/features/user_profile/data/models/uploaded_avatar_model.dart`

```dart
class UploadedAvatarModel {
  final String objectPath;
  final String publicUrl;

  const UploadedAvatarModel({
    required this.objectPath,
    required this.publicUrl,
  });
}
```

### `lib/user/core/features/user_profile/data/models/user_location_model.dart`

```dart
import 'package:shopping/user/core/features/user_profile/domain/entities/user_location_entity.dart';

class UserLocationModel {
  final String id;
  final String userId;
  final String name;
  final double latitude;
  final double longitude;

  const UserLocationModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  factory UserLocationModel.fromJson(Map<String, dynamic> json) {
    final String id = json['id'] as String? ?? '';
    final String userId = json['user_id'] as String? ?? '';
    final String name = json['name'] as String? ?? '';
    final dynamic latitudeValue = json['latitude'];
    final dynamic longitudeValue = json['longitude'];
    final double? latitude = latitudeValue is num
        ? latitudeValue.toDouble()
        : null;
    final double? longitude = longitudeValue is num
        ? longitudeValue.toDouble()
        : null;

    if (id.isEmpty ||
        userId.isEmpty ||
        name.isEmpty ||
        latitude == null ||
        longitude == null ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      throw const FormatException('Location response was incomplete');
    }

    return UserLocationModel(
      id: id,
      userId: userId,
      name: name,
      latitude: latitude,
      longitude: longitude,
    );
  }

  UserLocationEntity toEntity() => UserLocationEntity(
    id: id,
    userId: userId,
    name: name,
    latitude: latitude,
    longitude: longitude,
  );
}
```

### `lib/user/core/features/user_profile/data/models/user_profile_model.dart`

```dart
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_entity.dart';

class UserProfileModel {
  final String id;
  final String fullName;
  final String? imageLink;

  const UserProfileModel({
    required this.id,
    required this.fullName,
    required this.imageLink,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    final String id = json['id'] as String? ?? '';
    final String fullName = json['full_name'] as String? ?? '';
    final dynamic imageLinkValue = json['image_link'];
    if (id.isEmpty ||
        fullName.trim().isEmpty ||
        (imageLinkValue != null && imageLinkValue is! String)) {
      throw const FormatException('Profile response was incomplete');
    }

    return UserProfileModel(
      id: id,
      fullName: fullName,
      imageLink: imageLinkValue as String?,
    );
  }

  UserProfileEntity toEntity() =>
      UserProfileEntity(id: id, fullName: fullName, imageLink: imageLink);
}
```

### `lib/user/core/features/user_profile/data/repository_implementation/user_profile_repository_implementation.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/bad_response/bad_response_failures.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/user_profile/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/core/features/user_profile/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/user_profile/data/models/completed_user_profile_model.dart';
import 'package:shopping/user/core/features/user_profile/data/models/profile_image_data_model.dart';
import 'package:shopping/user/core/features/user_profile/data/models/uploaded_avatar_model.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/completed_user_profile_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/profile_setup_input_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_location_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/repository_abstraction/user_profile_repository_abstraction.dart';

class UserProfileRepositoryImplementation
    implements UserProfileRepositoryAbstraction {
  final RemoteDataSourceAbstraction remoteDataSourceAbstraction;
  final LocalDataSourceAbstraction localDataSourceAbstraction;

  UserProfileRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
    required this.localDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, UserProfileLookupEntity>> getMyProfile({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, UserProfileEntity?> profileResult =
        await remoteDataSourceAbstraction.getMyProfile(
          userId: userId,
          accessToken: accessToken,
          cancelToken: cancelToken,
        );
    if (profileResult.isLeft()) {
      return Left(
        profileResult.swap().getOrElse(
          () => throw StateError('Expected a profile-read failure'),
        ),
      );
    }

    final UserProfileEntity? profile = profileResult.getOrElse(() => null);
    if (profile == null) {
      return const Right(
        UserProfileLookupEntity(profile: null, homeLocation: null),
      );
    }
    if (profile.id != userId) {
      return Left(
        InvalidResponseFailure(
          message: 'The returned profile did not match the signed-in user',
          rawError: StateError('Supabase profile owner did not match'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    final Either<Failure, UserLocationEntity?> homeResult =
        await remoteDataSourceAbstraction.getHomeLocation(
          userId: userId,
          accessToken: accessToken,
          cancelToken: cancelToken,
        );
    if (homeResult.isLeft()) {
      return Left(
        homeResult.swap().getOrElse(
          () => throw StateError('Expected a Home-location failure'),
        ),
      );
    }

    final UserLocationEntity? homeLocation = homeResult.getOrElse(() => null);
    return Right(
      UserProfileLookupEntity(profile: profile, homeLocation: homeLocation),
    );
  }

  @override
  Future<Either<Failure, CompletedUserProfileEntity>> completeMyProfile({
    required String userId,
    required String accessToken,
    required ProfileSetupInputEntity input,
    required CancelToken cancelToken,
  }) async {
    final String? imagePath = input.imagePath;
    final String? imageMimeType = input.imageMimeType;
    if ((imagePath == null) != (imageMimeType == null)) {
      return Left(
        InvalidArgumentFailure(
          message: 'The selected profile image is incomplete',
          rawError: StateError('Profile image path and MIME type must match'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    UploadedAvatarModel? uploadedAvatar;
    String? imageLink;
    if (imagePath != null && imageMimeType != null) {
      final Either<Failure, ProfileImageDataModel> imageResult =
          await localDataSourceAbstraction.readProfileImage(
            imagePath: imagePath,
            mimeType: imageMimeType,
          );
      if (imageResult.isLeft()) {
        return Left(
          imageResult.swap().getOrElse(
            () => throw StateError('Expected a local-image failure'),
          ),
        );
      }

      final ProfileImageDataModel imageData = imageResult.getOrElse(
        () => throw StateError('Expected profile image bytes'),
      );
      final Either<Failure, UploadedAvatarModel> uploadResult =
          await remoteDataSourceAbstraction.uploadAvatar(
            userId: userId,
            imageBytes: imageData.bytes,
            mimeType: imageData.mimeType,
            extension: imageData.extension,
            accessToken: accessToken,
            cancelToken: cancelToken,
          );
      if (uploadResult.isLeft()) {
        return Left(
          uploadResult.swap().getOrElse(
            () => throw StateError('Expected an avatar-upload failure'),
          ),
        );
      }

      uploadedAvatar = uploadResult.getOrElse(
        () => throw StateError('Expected uploaded avatar metadata'),
      );
      imageLink = uploadedAvatar.publicUrl;
    }

    final Either<Failure, CompletedUserProfileModel> completionResult =
        await remoteDataSourceAbstraction.completeMyProfile(
          fullName: input.fullName.trim(),
          imageLink: imageLink,
          latitude: input.latitude,
          longitude: input.longitude,
          accessToken: accessToken,
          cancelToken: cancelToken,
        );
    if (completionResult.isLeft()) {
      final Failure originalFailure = completionResult.swap().getOrElse(
        () => throw StateError('Expected a profile-completion failure'),
      );
      if (uploadedAvatar != null &&
          isDefinitiveRejectedProfileWrite(originalFailure)) {
        final CancelToken cleanupToken = CancelToken();
        try {
          await remoteDataSourceAbstraction.deleteAvatar(
            objectPath: uploadedAvatar.objectPath,
            accessToken: accessToken,
            cancelToken: cleanupToken,
          );
        } finally {
          cleanupToken.cancel();
        }
      }
      return Left(originalFailure);
    }

    final CompletedUserProfileModel completedProfileModel = completionResult
        .getOrElse(() => throw StateError('Expected completed profile data'));
    final CompletedUserProfileEntity completedProfile = completedProfileModel
        .toEntity();
    if (completedProfile.profile.id != userId ||
        completedProfile.homeLocation.userId != userId ||
        completedProfile.homeLocation.name != 'Home') {
      return Left(
        InvalidResponseFailure(
          message: 'The completed profile did not match the signed-in user',
          rawError: StateError('Completed profile ownership did not match'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    if (uploadedAvatar != null &&
        completedProfile.profile.imageLink != uploadedAvatar.publicUrl) {
      final CancelToken cleanupToken = CancelToken();
      try {
        await remoteDataSourceAbstraction.deleteAvatar(
          objectPath: uploadedAvatar.objectPath,
          accessToken: accessToken,
          cancelToken: cleanupToken,
        );
      } finally {
        cleanupToken.cancel();
      }
    }

    return Right(completedProfile);
  }

  bool isDefinitiveRejectedProfileWrite(Failure failure) {
    final Object? rawError = failure.rawError;
    if (rawError is! DioException) return false;
    final int? statusCode = rawError.response?.statusCode;
    return statusCode != null &&
        statusCode >= 400 &&
        statusCode < 500 &&
        statusCode != 408;
  }
}
```

### `lib/user/core/features/user_profile/domain/domain.dart`

```dart
export 'entities/completed_user_profile_entity.dart';
export 'entities/profile_setup_input_entity.dart';
export 'entities/user_location_entity.dart';
export 'entities/user_profile_entity.dart';
export 'entities/user_profile_lookup_entity.dart';
export 'repository_abstraction/user_profile_repository_abstraction.dart';
export 'use_cases/complete_my_profile_use_case.dart';
export 'use_cases/get_my_profile_use_case.dart';
```

### `lib/user/core/features/user_profile/domain/entities/completed_user_profile_entity.dart`

```dart
import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_location_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_entity.dart';

class CompletedUserProfileEntity extends Equatable {
  final UserProfileEntity profile;
  final UserLocationEntity homeLocation;

  const CompletedUserProfileEntity({
    required this.profile,
    required this.homeLocation,
  });

  @override
  List<Object?> get props => [profile, homeLocation];
}
```

### `lib/user/core/features/user_profile/domain/entities/profile_setup_input_entity.dart`

```dart
import 'package:equatable/equatable.dart';

class ProfileSetupInputEntity extends Equatable {
  final String fullName;
  final double latitude;
  final double longitude;
  final String? imagePath;
  final String? imageMimeType;

  const ProfileSetupInputEntity({
    required this.fullName,
    required this.latitude,
    required this.longitude,
    required this.imagePath,
    required this.imageMimeType,
  });

  @override
  List<Object?> get props => [
    fullName,
    latitude,
    longitude,
    imagePath,
    imageMimeType,
  ];
}
```

### `lib/user/core/features/user_profile/domain/entities/user_location_entity.dart`

```dart
import 'package:equatable/equatable.dart';

class UserLocationEntity extends Equatable {
  final String id;
  final String userId;
  final String name;
  final double latitude;
  final double longitude;

  const UserLocationEntity({
    required this.id,
    required this.userId,
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  @override
  List<Object?> get props => [id, userId, name, latitude, longitude];
}
```

### `lib/user/core/features/user_profile/domain/entities/user_profile_entity.dart`

```dart
import 'package:equatable/equatable.dart';

class UserProfileEntity extends Equatable {
  final String id;
  final String fullName;
  final String? imageLink;

  const UserProfileEntity({
    required this.id,
    required this.fullName,
    required this.imageLink,
  });

  @override
  List<Object?> get props => [id, fullName, imageLink];
}
```

### `lib/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart`

```dart
import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_location_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_entity.dart';

class UserProfileLookupEntity extends Equatable {
  final UserProfileEntity? profile;
  final UserLocationEntity? homeLocation;

  const UserProfileLookupEntity({
    required this.profile,
    required this.homeLocation,
  });

  bool get isReady => profile != null && homeLocation != null;

  @override
  List<Object?> get props => [profile, homeLocation];
}
```

### `lib/user/core/features/user_profile/domain/repository_abstraction/relied_supabase_session_repository.dart`

```dart
export 'package:shopping/user/features/authentication/supabase_session_management/domain/repository_abstraction/supabase_session_repository_abstraction.dart';
```

### `lib/user/core/features/user_profile/domain/repository_abstraction/user_profile_repository_abstraction.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/completed_user_profile_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/profile_setup_input_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart';

abstract class UserProfileRepositoryAbstraction {
  Future<Either<Failure, UserProfileLookupEntity>> getMyProfile({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, CompletedUserProfileEntity>> completeMyProfile({
    required String userId,
    required String accessToken,
    required ProfileSetupInputEntity input,
    required CancelToken cancelToken,
  });
}
```

### `lib/user/core/features/user_profile/domain/use_cases/complete_my_profile_use_case.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/bad_response/bad_response_failures.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/completed_user_profile_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/profile_setup_input_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/repository_abstraction/user_profile_repository_abstraction.dart';
import 'package:shopping/user/core/features/user_profile/domain/repository_abstraction/relied_supabase_session_repository.dart';
import 'package:shopping/user/features/authentication/supabase_session_management/domain/entities/supabase_session_entity.dart';

class CompleteMyProfileUseCase {
  final UserProfileRepositoryAbstraction userProfileRepositoryAbstraction;
  final SupabaseSessionRepositoryAbstraction
  supabaseSessionRepositoryAbstraction;

  CompleteMyProfileUseCase({
    required this.userProfileRepositoryAbstraction,
    required this.supabaseSessionRepositoryAbstraction,
  });

  Future<Either<Failure, CompletedUserProfileEntity>> call({
    required ProfileSetupInputEntity input,
    required CancelToken cancelToken,
  }) async {
    final String fullName = input.fullName.trim();
    if (fullName.isEmpty || fullName.length > 120) {
      return Left(
        InvalidArgumentFailure(
          message: 'Enter a name that is between 1 and 120 characters',
          rawError: ArgumentError.value(input.fullName, 'fullName'),
          stackTrace: StackTrace.current,
        ),
      );
    }
    if (!input.latitude.isFinite ||
        input.latitude < -90 ||
        input.latitude > 90 ||
        !input.longitude.isFinite ||
        input.longitude < -180 ||
        input.longitude > 180) {
      return Left(
        InvalidArgumentFailure(
          message: 'Choose a valid Home location from the map',
          rawError: ArgumentError('Invalid Home coordinates'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    final Either<Failure, SupabaseSessionEntity> sessionResult =
        await supabaseSessionRepositoryAbstraction.getValidSession(
          cancelToken: cancelToken,
        );
    if (sessionResult.isLeft()) {
      return Left(
        sessionResult.swap().getOrElse(
          () => throw StateError('Expected active-session failure'),
        ),
      );
    }

    final SupabaseSessionEntity session = sessionResult.getOrElse(
      () => throw StateError('Expected the active Supabase session'),
    );
    return await userProfileRepositoryAbstraction.completeMyProfile(
      userId: session.userId,
      accessToken: session.accessToken,
      input: ProfileSetupInputEntity(
        fullName: fullName,
        latitude: input.latitude,
        longitude: input.longitude,
        imagePath: input.imagePath,
        imageMimeType: input.imageMimeType,
      ),
      cancelToken: cancelToken,
    );
  }
}
```

### `lib/user/core/features/user_profile/domain/use_cases/get_my_profile_use_case.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/user_profile_lookup_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/repository_abstraction/user_profile_repository_abstraction.dart';

class GetMyProfileUseCase {
  final UserProfileRepositoryAbstraction userProfileRepositoryAbstraction;

  GetMyProfileUseCase({required this.userProfileRepositoryAbstraction});

  Future<Either<Failure, UserProfileLookupEntity>> call({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  }) => userProfileRepositoryAbstraction.getMyProfile(
    userId: userId,
    accessToken: accessToken,
    cancelToken: cancelToken,
  );
}
```

### `lib/user/core/features/user_profile/feature_dependency_injection.dart`

```dart
import 'package:get_it/get_it.dart';
import 'package:shopping/user/core/features/user_profile/data/data.dart'
    as user_profile_data;
import 'package:shopping/user/core/features/user_profile/domain/domain.dart'
    as user_profile_domain;
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/supabase_rest_configuration.dart';
import 'package:shopping/user/core/features/user_profile/presentation/presentation.dart'
    as user_profile_presentation;
import 'package:shopping/user/features/authentication/supabase_session_management/domain/repository_abstraction/supabase_session_repository_abstraction.dart';

void registerUserProfileFeatureDependencies({required GetIt serviceLocator}) {
  serviceLocator
      .registerLazySingleton<user_profile_data.LocalDataSourceAbstraction>(
        () => user_profile_data.LocalDataSourceImplementation(),
      );
  serviceLocator
      .registerLazySingleton<user_profile_data.RemoteDataSourceAbstraction>(
        () => user_profile_data.RemoteDataSourceImplementation(
          dioHelper: serviceLocator<DioHelper>(),
          configuration: serviceLocator<SupabaseRestConfiguration>(),
        ),
      );
  serviceLocator.registerLazySingleton<
    user_profile_domain.UserProfileRepositoryAbstraction
  >(
    () => user_profile_data.UserProfileRepositoryImplementation(
      remoteDataSourceAbstraction:
          serviceLocator<user_profile_data.RemoteDataSourceAbstraction>(),
      localDataSourceAbstraction:
          serviceLocator<user_profile_data.LocalDataSourceAbstraction>(),
    ),
  );
  serviceLocator.registerLazySingleton<user_profile_domain.GetMyProfileUseCase>(
    () => user_profile_domain.GetMyProfileUseCase(
      userProfileRepositoryAbstraction:
          serviceLocator<
            user_profile_domain.UserProfileRepositoryAbstraction
          >(),
    ),
  );
  serviceLocator
      .registerLazySingleton<user_profile_domain.CompleteMyProfileUseCase>(
        () => user_profile_domain.CompleteMyProfileUseCase(
          userProfileRepositoryAbstraction:
              serviceLocator<
                user_profile_domain.UserProfileRepositoryAbstraction
              >(),
          supabaseSessionRepositoryAbstraction:
              serviceLocator<SupabaseSessionRepositoryAbstraction>(),
        ),
      );
  serviceLocator.registerFactory<user_profile_presentation.ProfileSetupCubit>(
    () => user_profile_presentation.ProfileSetupCubit(
      completeMyProfileUseCase:
          serviceLocator<user_profile_domain.CompleteMyProfileUseCase>(),
    ),
  );
}
```

### `lib/user/core/features/user_profile/feature.dart`

```dart
export 'data/data.dart';
export 'domain/domain.dart';
export 'feature_dependency_injection.dart';
export 'presentation/presentation.dart';
```

### `lib/user/core/features/user_profile/presentation/controller/handlers/profile_setup_handler.dart`

```dart
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/completed_user_profile_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/profile_setup_input_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/use_cases/complete_my_profile_use_case.dart';
import 'package:shopping/user/core/features/user_profile/presentation/controller/profile_setup_states.dart';
import 'package:shopping/user/core/features/user_profile/presentation/controller/profile_setup_cubit.dart';

class ProfileSetupHandler {
  final ProfileSetupCubit cubit;
  final CompleteMyProfileUseCase completeMyProfileUseCase;

  CancelToken? activeCancelToken;

  ProfileSetupHandler({
    required this.cubit,
    required this.completeMyProfileUseCase,
  });

  Future<void> completeProfile({required ProfileSetupInputEntity input}) async {
    if (cubit.isClosed || cubit.state is ProfileSetupWorking) return;
    cubit.emitWorking();
    activeCancelToken?.cancel();
    activeCancelToken = CancelToken();
    try {
      final Either<Failure, CompletedUserProfileEntity> result =
          await completeMyProfileUseCase.call(
            input: input,
            cancelToken: activeCancelToken!,
          );
      if (cubit.isClosed || activeCancelToken!.isCancelled) return;
      if (result.isLeft()) {
        cubit.emitFailure(
          message: result
              .swap()
              .getOrElse(
                () => throw StateError('Expected profile completion failure'),
              )
              .message,
        );
        return;
      }
      cubit.emitCompleted(
        state: ProfileSetupCompleted(
          profile: result.getOrElse(
            () => throw StateError('Expected a completed profile'),
          ),
        ),
      );
    } finally {
      activeCancelToken?.cancel();
      activeCancelToken = null;
    }
  }

  void dispose() {
    activeCancelToken?.cancel();
    activeCancelToken = null;
  }
}
```

### `lib/user/core/features/user_profile/presentation/controller/profile_setup_cubit.dart`

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/profile_setup_input_entity.dart';
import 'package:shopping/user/core/features/user_profile/domain/use_cases/complete_my_profile_use_case.dart';
import 'package:shopping/user/core/features/user_profile/presentation/controller/handlers/profile_setup_handler.dart';
import 'package:shopping/user/core/features/user_profile/presentation/controller/profile_setup_states.dart';

class ProfileSetupCubit extends Cubit<ProfileSetupStates> {
  late final ProfileSetupHandler profileSetupHandler;

  ProfileSetupCubit({
    required CompleteMyProfileUseCase completeMyProfileUseCase,
  }) : super(const ProfileSetupInitial()) {
    profileSetupHandler = ProfileSetupHandler(
      cubit: this,
      completeMyProfileUseCase: completeMyProfileUseCase,
    );
  }

  Future<void> completeProfile({required ProfileSetupInputEntity input}) =>
      profileSetupHandler.completeProfile(input: input);

  void emitWorking() => emit(const ProfileSetupWorking());

  void emitFailure({required String message}) =>
      emit(ProfileSetupFailure(message: message));

  void emitCompleted({required ProfileSetupCompleted state}) => emit(state);

  @override
  Future<void> close() async {
    profileSetupHandler.dispose();
    await super.close();
  }
}
```

### `lib/user/core/features/user_profile/presentation/controller/profile_setup_states.dart`

```dart
import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/completed_user_profile_entity.dart';

abstract class ProfileSetupStates extends Equatable {
  const ProfileSetupStates();

  @override
  List<Object?> get props => [];
}

class ProfileSetupInitial extends ProfileSetupStates {
  const ProfileSetupInitial();
}

class ProfileSetupWorking extends ProfileSetupStates {
  const ProfileSetupWorking();
}

class ProfileSetupFailure extends ProfileSetupStates {
  final String message;

  const ProfileSetupFailure({required this.message});

  @override
  List<Object?> get props => [message];
}

class ProfileSetupCompleted extends ProfileSetupStates {
  final CompletedUserProfileEntity profile;

  const ProfileSetupCompleted({required this.profile});

  @override
  List<Object?> get props => [profile];
}
```

### `lib/user/core/features/user_profile/presentation/presentation.dart`

```dart
export 'controller/profile_setup_cubit.dart';
export 'controller/profile_setup_states.dart';
export 'screen/profile_setup_screen.dart';
export 'controller/handlers/profile_setup_handler.dart';
```

### `lib/user/core/features/user_profile/presentation/screen/profile_setup_screen.dart`

```dart
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mime/mime.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/profile_setup_input_entity.dart';
import 'package:shopping/user/core/features/user_profile/presentation/controller/profile_setup_cubit.dart';
import 'package:shopping/user/core/features/user_profile/presentation/controller/profile_setup_states.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_states.dart';
import 'package:shopping/user/features/google_maps/domain/entities/searched_location_entity.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => ProfileSetupScreenState();
}

class ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController fullNameController = TextEditingController();
  final ImagePicker imagePicker = ImagePicker();

  LatLng? selectedHomeLocation;
  String? selectedImagePath;
  String? selectedImageMimeType;
  String? pickerError;

  @override
  void initState() {
    super.initState();
    final AccountAccessStates accountState = context
        .read<AccountAccessCubit>()
        .state;
    if (accountState is AccountAccessProfileRequired) {
      final String? savedName = accountState.profileLookup.profile?.fullName;
      if (savedName != null) fullNameController.text = savedName;
      final double? latitude =
          accountState.profileLookup.homeLocation?.latitude;
      final double? longitude =
          accountState.profileLookup.homeLocation?.longitude;
      if (latitude != null && longitude != null) {
        selectedHomeLocation = LatLng(latitude, longitude);
      }
    }
  }

  @override
  void dispose() {
    fullNameController.dispose();
    super.dispose();
  }

  Future<void> chooseProfileImage() async {
    try {
      final XFile? image = await imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 88,
      );
      if (!mounted || image == null) return;
      final String? mimeType = lookupMimeType(image.path);
      if (mimeType != 'image/jpeg' &&
          mimeType != 'image/png' &&
          mimeType != 'image/webp') {
        setState(() {
          pickerError = 'Choose a JPEG, PNG, or WebP image.';
        });
        return;
      }
      setState(() {
        selectedImagePath = image.path;
        selectedImageMimeType = mimeType;
        pickerError = null;
      });
    } catch (error, stackTrace) {
      if (!mounted) return;
      final Failure failure = FailureMapper.fromObject(error, stackTrace);
      setState(() {
        pickerError = failure.message;
      });
    }
  }

  Future<void> chooseHomeLocation() async {
    final Object? result = await context.push<Object?>(
      '/profile/map',
      extra: {
        'initialLocation': selectedHomeLocation,
        'dontUpdateRemotely': true,
      },
    );
    if (!mounted || result is! LocationLatLngAndDisplayNameEntity) return;
    setState(() {
      selectedHomeLocation = LatLng(
        result.lat.toDouble(),
        result.lon.toDouble(),
      );
    });
  }

  Future<void> submitProfile() async {
    if (formKey.currentState?.validate() != true) return;
    final LatLng? homeLocation = selectedHomeLocation;
    if (homeLocation == null) {
      setState(() {
        pickerError = 'Choose your Home location on the map.';
      });
      return;
    }
    setState(() {
      pickerError = null;
    });
    await context.read<ProfileSetupCubit>().completeProfile(
      input: ProfileSetupInputEntity(
        fullName: fullNameController.text,
        latitude: homeLocation.latitude,
        longitude: homeLocation.longitude,
        imagePath: selectedImagePath,
        imageMimeType: selectedImageMimeType,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final AccountAccessProfileRequired accountState =
        context.read<AccountAccessCubit>().state
            as AccountAccessProfileRequired;
    final String? existingImageLink =
        accountState.profileLookup.profile?.imageLink;

    return BlocListener<ProfileSetupCubit, ProfileSetupStates>(
      listener: (BuildContext context, ProfileSetupStates state) {
        if (state is ProfileSetupCompleted) {
          context.read<AccountAccessCubit>().markProfileReady(state.profile);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Set up your profile')),
        body: SafeArea(
          child: Form(
            key: formKey,
            child: ListView(
              padding: EdgeInsetsDirectional.fromSTEB(20.w, 14.h, 20.w, 32.h),
              children: [
                Text(
                  'A few details before you start',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                SizedBox(height: 8.h),
                Text(
                  'Your name and Home location help us personalize your account.',
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
                SizedBox(height: 24.h),
                Center(
                  child: Semantics(
                    label: 'Profile photo preview',
                    child: CircleAvatar(
                      radius: 48.r,
                      backgroundColor: colors.primaryContainer,
                      foregroundImage: selectedImagePath != null
                          ? FileImage(File(selectedImagePath!))
                          : existingImageLink == null
                          ? null
                          : NetworkImage(existingImageLink),
                      child: Icon(
                        Icons.person_rounded,
                        size: 46.r,
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                Center(
                  child: TextButton.icon(
                    onPressed: chooseProfileImage,
                    icon: const Icon(Icons.add_a_photo_outlined),
                    label: Text(
                      selectedImagePath == null
                          ? 'Add an optional photo'
                          : 'Choose a different photo',
                    ),
                  ),
                ),
                Text(
                  'Profile photos use a public image link. Anyone with that link can view the photo.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
                SizedBox(height: 24.h),
                TextFormField(
                  controller: fullNameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  maxLength: 120,
                  decoration: const InputDecoration(
                    labelText: 'Full name',
                    hintText: 'Your name',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  validator: (String? value) {
                    final String fullName = value?.trim() ?? '';
                    if (fullName.isEmpty) return 'Enter your name.';
                    if (fullName.length > 120) {
                      return 'Use 120 characters or fewer.';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16.h),
                OutlinedButton.icon(
                  onPressed: chooseHomeLocation,
                  icon: const Icon(Icons.location_on_outlined),
                  label: Text(
                    selectedHomeLocation == null
                        ? 'Choose Home on the map'
                        : 'Change Home location',
                  ),
                ),
                if (selectedHomeLocation != null) ...[
                  SizedBox(height: 8.h),
                  Text(
                    'Home coordinates: ${selectedHomeLocation!.latitude.toStringAsFixed(5)}, ${selectedHomeLocation!.longitude.toStringAsFixed(5)}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ],
                if (pickerError != null) ...[
                  SizedBox(height: 12.h),
                  Text(
                    pickerError!,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: colors.error),
                  ),
                ],
                BlocSelector<ProfileSetupCubit, ProfileSetupStates, String?>(
                  selector: (ProfileSetupStates state) =>
                      state is ProfileSetupFailure ? state.message : null,
                  builder: (BuildContext context, String? errorMessage) {
                    if (errorMessage == null) return const SizedBox.shrink();
                    return Padding(
                      padding: EdgeInsets.only(top: 12.h),
                      child: Text(
                        errorMessage,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: colors.error),
                      ),
                    );
                  },
                ),
                SizedBox(height: 22.h),
                BlocSelector<ProfileSetupCubit, ProfileSetupStates, bool>(
                  selector: (ProfileSetupStates state) =>
                      state is ProfileSetupWorking,
                  builder: (BuildContext context, bool isWorking) {
                    return FilledButton(
                      onPressed: isWorking ? null : submitProfile,
                      child: isWorking
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Continue'),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

### `lib/user/core/failures/supabase_failure_mapper.dart`

```dart
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';

enum SupabaseFailureContext {
  authentication,
  emailSignUp,
  phoneOtpRequest,
  emailPasswordSignIn,
  otpVerification,
  sessionRefresh,
  profile,
}

class SupabaseFailureMapper {
  static Failure mapFailure({
    required Failure failure,
    required SupabaseFailureContext context,
  }) {
    final dynamic rawError = failure.rawError;
    if (rawError is! DioException) return failure;

    final Response<dynamic>? response = rawError.response;
    final int? statusCode = response?.statusCode;
    final dynamic responseData = response?.data;
    final Map<String, dynamic>? errorData = responseData is Map<String, dynamic>
        ? responseData
        : null;
    final String errorCode = readErrorCode(errorData).toLowerCase();
    final StackTrace stackTrace = failure.stackTrace ?? StackTrace.current;

    if (statusCode == 429 ||
        errorCode.contains('rate_limit') ||
        errorCode.contains('too_many')) {
      return TooManyRequestsFailure(rawError: rawError, stackTrace: stackTrace);
    }

    if (context == SupabaseFailureContext.sessionRefresh &&
        (statusCode == 400 ||
            statusCode == 401 ||
            errorCode.contains('refresh_token') ||
            errorCode == 'invalid_grant')) {
      return RefreshTokenInvalidFailure(
        rawError: rawError,
        stackTrace: stackTrace,
      );
    }

    if (context == SupabaseFailureContext.otpVerification &&
        (errorCode.contains('otp') ||
            errorCode.contains('token_expired') ||
            errorCode.contains('invalid_token'))) {
      return InvalidOtpFailure(rawError: rawError, stackTrace: stackTrace);
    }

    if (errorCode == 'email_not_confirmed') {
      return EmailNotVerifiedFailure(
        rawError: rawError,
        stackTrace: stackTrace,
      );
    }

    if (errorCode == 'phone_not_confirmed') {
      return PhoneNotVerifiedFailure(
        rawError: rawError,
        stackTrace: stackTrace,
      );
    }

    if (context == SupabaseFailureContext.emailSignUp &&
        errorCode == 'user_already_exists') {
      return EmailAlreadyInUseFailure(
        message: 'Could not complete signup. Try signing in or resetting your password.',
        rawError: rawError,
        stackTrace: stackTrace,
      );
    }

    if (context == SupabaseFailureContext.phoneOtpRequest &&
        (errorCode == 'user_already_exists' ||
            errorCode == 'phone_exists' ||
            errorCode == 'phone_already_exists')) {
      return AuthFailure(
        message: 'Could not send a code. If you already have an account, switch to sign in.',
        rawError: rawError,
        stackTrace: stackTrace,
      );
    }

    if (context == SupabaseFailureContext.emailPasswordSignIn &&
        (errorCode == 'invalid_credentials' ||
            errorCode == 'invalid_grant' ||
            statusCode == 400 ||
            statusCode == 401)) {
      return InvalidCredentialFailure(
        rawError: rawError,
        stackTrace: stackTrace,
      );
    }

    if (context == SupabaseFailureContext.profile && statusCode == 401) {
      return SessionExpiredFailure(rawError: rawError, stackTrace: stackTrace);
    }

    if (errorCode == 'weak_password') {
      return WeakPasswordFailure(rawError: rawError, stackTrace: stackTrace);
    }

    return failure;
  }

  static String readErrorCode(Map<String, dynamic>? errorData) {
    final dynamic errorCode = errorData?['error_code'];
    if (errorCode is String) return errorCode;
    final dynamic code = errorData?['code'];
    if (code is String) return code;
    final dynamic error = errorData?['error'];
    if (error is String) return error;
    return '';
  }
}
```

### `lib/user/core/router/supabase_routes.dart`

```dart
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/features/user_profile/presentation/presentation.dart';
import 'package:shopping/user/core/router/route_paths.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/presentation.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/screen/supabase_home_screen.dart';
import 'package:shopping/user/features/google_maps/presentation/map/controller/google_maps_cubit.dart';
import 'package:shopping/user/features/google_maps/presentation/map/screen/map_screen.dart';
import 'package:shopping/user/features/google_maps/presentation/search/controller/search_location_cubit.dart';
import 'package:shopping/user/features/google_maps/presentation/search/screen/search_location_screen.dart';
import 'package:shopping/user/features/google_maps/domain/entities/map_selection_boundary_entity.dart';
import 'package:shopping/user/injection_container.dart' as user_di;

class SupabaseRoutePaths {
  static const String startup = '/startup';
  static const String authentication = '/auth';
  static const String verification = '/verification';
  static const String profileSetup = '/profile';
  static const String profileMap = '/profile/map';
  static const String home = '/home';
  static const String placeSearch = RoutePaths.searchPlacesScreen;
}

class SupabaseRouterRefreshListenable extends ChangeNotifier {
  final AccountAccessCubit accountAccessCubit;
  late final StreamSubscription<AccountAccessStates> subscription;

  SupabaseRouterRefreshListenable({required this.accountAccessCubit}) {
    subscription = accountAccessCubit.stream.listen((
      AccountAccessStates state,
    ) {
      notifyListeners();
    });
  }

  @override
  void dispose() {
    subscription.cancel();
    super.dispose();
  }
}

class SupabaseRoutes {
  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>();

  static GoRouter createRouter({
    required AccountAccessCubit accountAccessCubit,
    required SupabaseRouterRefreshListenable refreshListenable,
  }) {
    return GoRouter(
      initialLocation: SupabaseRoutePaths.startup,
      navigatorKey: rootNavigatorKey,
      refreshListenable: refreshListenable,
      redirect: (BuildContext context, GoRouterState state) {
        final AccountAccessStates accessState = accountAccessCubit.state;
        final String location = state.matchedLocation;
        final bool isStartup = location == SupabaseRoutePaths.startup;
        final bool isAuthentication =
            location == SupabaseRoutePaths.authentication;
        final bool isVerification = location == SupabaseRoutePaths.verification;
        final bool isProfileSetup = location == SupabaseRoutePaths.profileSetup;
        final bool isMapRoute =
            location == SupabaseRoutePaths.profileMap ||
            location == SupabaseRoutePaths.placeSearch;
        final bool isHome = location == SupabaseRoutePaths.home;

        if (accessState is AccountAccessInitial ||
            accessState is AccountAccessRestoring) {
          return isStartup ? null : SupabaseRoutePaths.startup;
        }
        if (accessState is AccountAccessStartupFailure ||
            accessState is AccountAccessSignedOut) {
          return isAuthentication ? null : SupabaseRoutePaths.authentication;
        }
        if (accessState is AccountAccessVerificationRequired) {
          return isVerification ? null : SupabaseRoutePaths.verification;
        }
        if (accessState is AccountAccessProfileRequired) {
          return isProfileSetup || isMapRoute
              ? null
              : SupabaseRoutePaths.profileSetup;
        }
        if (accessState is AccountAccessReady) {
          return isHome || isMapRoute ? null : SupabaseRoutePaths.home;
        }
        if (accessState is AccountAccessFailure) {
          if (accessState.challenge != null) {
            return isVerification ? null : SupabaseRoutePaths.verification;
          }
          if (isStartup) return SupabaseRoutePaths.authentication;
          return null;
        }
        if (accessState is AccountAccessOAuthWaiting) {
          return isAuthentication ? null : SupabaseRoutePaths.authentication;
        }
        if (accessState is AccountAccessWorking) {
          if (accessState.challenge != null) {
            return isVerification ? null : SupabaseRoutePaths.verification;
          }
          if (isStartup || isAuthentication || isHome) return null;
          return SupabaseRoutePaths.authentication;
        }
        return SupabaseRoutePaths.authentication;
      },
      routes: [
        GoRoute(
          path: SupabaseRoutePaths.startup,
          builder: (BuildContext context, GoRouterState state) =>
              const AuthGateScreen(),
        ),
        GoRoute(
          path: SupabaseRoutePaths.authentication,
          builder: (BuildContext context, GoRouterState state) =>
              const AccountAccessScreen(),
        ),
        GoRoute(
          path: SupabaseRoutePaths.verification,
          builder: (BuildContext context, GoRouterState state) =>
              const VerificationScreen(),
        ),
        GoRoute(
          path: SupabaseRoutePaths.profileSetup,
          builder: (BuildContext context, GoRouterState state) =>
              BlocProvider<ProfileSetupCubit>(
                create: (BuildContext context) =>
                    user_di.sl<ProfileSetupCubit>(),
                child: const ProfileSetupScreen(),
              ),
        ),
        GoRoute(
          path: SupabaseRoutePaths.profileMap,
          builder: (BuildContext context, GoRouterState state) {
            final Object? extra = state.extra;
            final Map<String, dynamic> map = extra is Map<String, dynamic>
                ? extra
                : const <String, dynamic>{};
            final LatLng? initialLocation = map['initialLocation'] as LatLng?;
            final bool dontUpdateRemotely =
                map['dontUpdateRemotely'] as bool? ?? true;
            final MapSelectionBoundaryEntity? selectionBoundary =
                map['selectionBoundary'] as MapSelectionBoundaryEntity?;
            return BlocProvider<GoogleMapsCubit>(
              create: (BuildContext context) => user_di.sl<GoogleMapsCubit>(
                param1: dontUpdateRemotely,
                param2: selectionBoundary,
              )..onCameraIdle(initialLocation: initialLocation),
              child: MapScreen(initialLocation: initialLocation),
            );
          },
        ),
        GoRoute(
          path: SupabaseRoutePaths.placeSearch,
          builder: (BuildContext context, GoRouterState state) =>
              BlocProvider<SearchLocationCubit>(
                create: (BuildContext context) =>
                    user_di.sl<SearchLocationCubit>(),
                child: SearchLocationScreen(),
              ),
        ),
        GoRoute(
          path: SupabaseRoutePaths.home,
          builder: (BuildContext context, GoRouterState state) =>
              const SupabaseHomeScreen(),
        ),
      ],
    );
  }
}
```

### `lib/user/core/services/remote/supabase_rest_configuration.dart`

```dart
class SupabaseRestConfiguration {
  static const String authCallbackUrl = 'com.example.shopping.auth://callback';

  final String projectUrl;
  final String publishableKey;

  const SupabaseRestConfiguration({
    required this.projectUrl,
    required this.publishableKey,
  });

  const SupabaseRestConfiguration.fromEnvironment()
    : projectUrl = const String.fromEnvironment('SUPABASE_URL'),
      publishableKey = const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  bool get isConfigured {
    final Uri? projectUri = Uri.tryParse(projectUrl);
    if (projectUri == null ||
        projectUri.host.isEmpty ||
        projectUri.userInfo.isNotEmpty ||
        projectUri.hasQuery ||
        projectUri.hasFragment ||
        publishableKey.trim().isEmpty) {
      return false;
    }
    return projectUri.scheme == 'https' ||
        (projectUri.scheme == 'http' &&
            (projectUri.host == 'localhost' || projectUri.host == '127.0.0.1'));
  }

  String get normalizedProjectUrl => projectUrl.trim().endsWith('/')
      ? projectUrl.trim().substring(0, projectUrl.trim().length - 1)
      : projectUrl.trim();

  String get authUrl => '$normalizedProjectUrl/auth/v1';

  String get restUrl => '$normalizedProjectUrl/rest/v1';

  String get storageUrl => '$normalizedProjectUrl/storage/v1';
}
```

### `supabase/migrations/20261201000000_auth_profile.sql`

```sql
create table public.users (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text not null check (char_length(btrim(full_name)) between 1 and 120),
  image_link text
);

create table public.user_locations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users (id) on delete cascade,
  name text not null check (char_length(btrim(name)) between 1 and 80),
  latitude double precision not null check (latitude between -90 and 90),
  longitude double precision not null check (longitude between -180 and 180)
);

create unique index user_locations_one_home_per_user
  on public.user_locations (user_id)
  where name = 'Home';

alter table public.users enable row level security;
alter table public.user_locations enable row level security;

revoke all on table public.users from anon, authenticated;
revoke all on table public.user_locations from anon, authenticated;

grant select on table public.users to authenticated;
grant select on table public.user_locations to authenticated;

create policy users_select_own
  on public.users
  for select
  to authenticated
  using (id = (select auth.uid()));

create policy locations_select_own
  on public.user_locations
  for select
  to authenticated
  using (user_id = (select auth.uid()));

create or replace function public.complete_my_profile(
  full_name_input text,
  image_link_input text,
  latitude_input double precision,
  longitude_input double precision
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $function$
declare
  current_user_id uuid := auth.uid();
  user_row public.users%rowtype;
  home_row public.user_locations%rowtype;
begin
  if current_user_id is null then
    raise exception using errcode = '28000', message = 'Authentication required';
  end if;

  if full_name_input is null
    or char_length(btrim(full_name_input)) not between 1 and 120 then
    raise exception using errcode = '22023', message = 'Invalid full name';
  end if;

  if latitude_input is null or latitude_input not between -90 and 90
    or longitude_input is null or longitude_input not between -180 and 180 then
    raise exception using errcode = '22023', message = 'Invalid Home coordinates';
  end if;

  if image_link_input is not null
    and (char_length(image_link_input) > 2048
      or image_link_input !~ (
        '^https://[^/]+/storage/v1/object/public/avatars/'
        || current_user_id::text
        || '/[^/]+$'
      )) then
    raise exception using errcode = '22023', message = 'Invalid profile image URL';
  end if;

  insert into public.users (id, full_name, image_link)
  values (current_user_id, btrim(full_name_input), image_link_input)
  on conflict (id) do nothing;

  insert into public.user_locations (user_id, name, latitude, longitude)
  values (current_user_id, 'Home', latitude_input, longitude_input)
  on conflict (user_id) where name = 'Home' do nothing;

  select * into user_row
  from public.users
  where id = current_user_id;

  select * into home_row
  from public.user_locations
  where user_id = current_user_id and name = 'Home';

  return jsonb_build_object(
    'user', jsonb_build_object(
      'id', user_row.id,
      'full_name', user_row.full_name,
      'image_link', user_row.image_link
    ),
    'home', jsonb_build_object(
      'id', home_row.id,
      'user_id', home_row.user_id,
      'name', home_row.name,
      'latitude', home_row.latitude,
      'longitude', home_row.longitude
    )
  );
end;
$function$;

revoke all on function public.complete_my_profile(text, text, double precision, double precision)
  from public, anon, authenticated;
grant execute on function public.complete_my_profile(text, text, double precision, double precision)
  to authenticated;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'avatars',
  'avatars',
  true,
  5242880,
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do nothing;

do $bucket_check$
begin
  if not exists (
    select 1
    from storage.buckets
    where id = 'avatars' and public = true
  ) then
    raise exception 'The avatars bucket already exists and is not public; review it before applying this migration.';
  end if;
end;
$bucket_check$;

create policy avatar_objects_insert_own
  on storage.objects
  for insert
  to authenticated
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid()::text)
  );

create policy avatar_objects_update_own
  on storage.objects
  for update
  to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid()::text)
  )
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid()::text)
  );

create policy avatar_objects_delete_own
  on storage.objects
  for delete
  to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid()::text)
  );
```

## فروق الملفات الموجودة التي تغيرت

التغيير في هذا القسم هو `git diff HEAD^ HEAD` للملفات التالية عند تنفيذ Auth/Profile: README والجذر، Dio/Bloc/DI/bootstrap، إعدادات Android وiOS، تبعيات Flutter والملفات المسجلة المولدة.

```diff
diff --git a/.gitignore b/.gitignore
index 3820a95c..7a1a662e 100644
--- a/.gitignore
+++ b/.gitignore
@@ -28,6 +28,7 @@ migrate_working_dir/
 **/ios/Flutter/.last_build_id
 .dart_tool/
 .flutter-plugins-dependencies
+windows/flutter/ephemeral/.plugin_symlinks/
 .pub-cache/
 .pub/
 /build/
diff --git a/README.md b/README.md
index d4f20361..3082e2d4 100644
--- a/README.md
+++ b/README.md
@@ -17,48 +17,34 @@ samples, guidance on mobile development, and a full API reference.
␠
 ## Supabase client configuration
␠
-Build the user app with the project's public anon key:
+The user app now starts with the Supabase Auth/Profile flow. It uses REST through
+Dio and does not use the Supabase Flutter SDK. Run the user flavor with the
+project URL and its public publishable/anon key:
␠
 ```powershell
 flutter run --flavor user -t lib/user/main_user.dart `
+  --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co `
   --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
 ```
␠
-Use only the public anon/publishable key in the client. Supabase `service_role`
-keys bypass Row Level Security and must stay on a trusted backend. Since this
-app authenticates users with Firebase, configure Firebase as a Supabase third
-party auth provider and add the `authenticated` role claim to Firebase ID
-tokens. Storage uploads, listing, and deletion require narrowly scoped
-user-folder policies; do not grant broad anonymous delete access to make the
-client calls succeed. Without this project setup, the authenticated Storage
-requests intentionally fail closed.
+Never include a Supabase `service_role` or secret key in the client. Apply the
+profile/Auth migration and configure email/SMS delivery, OAuth providers, and
+the redirect allow-list before expecting live sign-in to work. See
+[the implementation guide](supabase/AUTH_PROFILE_IMPLEMENTATION.md) for exact
+setup, security boundaries, and current limitations.
␠
 ## Account session behavior
␠
-- Every successful account login stores its refresh token in the active-session
-  slot. The app keeps a separate remembered-account token when the user selects
-  Remember Me and no account is already saved. A later sign-in cannot replace
-  that saved account; only Remove saved account deletes it.
-- `isLoggedIn` records whether an authenticated account session is active;
-  guest browsing leaves it false. `wasRememberMe` indicates that a remembered
-  account is available on this device.
-- On startup, an active session refreshes its active token and loads the account
-  before opening Home. A logged-out session with `wasRememberMe == true`
-  refreshes the remembered token and opens the Remember Me screen. A logged-out session with
-  `wasRememberMe == false` opens Register.
-- Logging out always sets `isLoggedIn` to false and removes the active-session
-  token. The remembered token remains and the app opens Remember Me when a
-  saved account exists; it is deleted only through Remove saved account.
-- `AppCubit.clearAppData()` clears in-memory account data. The Remember Me
-  account-switch action clears `AppConstants` token memory in its Cubit; it does
-  not change the remembered token or session preferences.
-- Continue as guest only opens Home in guest mode; it does not change
-  `isLoggedIn`, `wasRememberMe`, or the remembered refresh token. Another
-  account can sign in using the active token slot; their logout leaves the
-  remembered account available. After a restart, `wasRememberMe` decides
-  whether the saved account appears on the Remember Me screen or the app opens
-  Register.
-- These writes span secure storage and local preferences, so the client cannot
-  make them one atomic transaction. Each write is performed sequentially and a
-  failure is returned to the caller; server-backed session coordination can
-  replace this client workflow later.
+- The user app keeps the Supabase refresh token in secure storage and the access
+  token in memory. Startup refreshes the session, then checks for both the
+  user's profile and Home coordinates before routing to the temporary account
+  screen.
+- A missing profile or Home location routes to profile setup. Creating the
+  profile row and Home location uses one database RPC transaction; optional
+  avatar upload is a separate Storage request and its URL is public.
+- This starts a new user system. It does not import Firebase accounts or data,
+  and the legacy Firebase-dependent shopping features are not reachable from
+  this Supabase entry flow yet. The admin entry point remains separate.
+- Phone sign-in always uses OTP. Losing access to a phone without an active
+  session or recovery option can permanently prevent a new login; a reassigned
+  number could receive OTP for the prior account. The app discloses this risk.
diff --git a/android/app/src/main/AndroidManifest.xml b/android/app/src/main/AndroidManifest.xml
index 7766326f..f181360b 100644
--- a/android/app/src/main/AndroidManifest.xml
+++ b/android/app/src/main/AndroidManifest.xml
@@ -59,6 +59,14 @@
                 <action android:name="android.intent.action.MAIN"/>
                 <category android:name="android.intent.category.LAUNCHER"/>
             </intent-filter>
+        <intent-filter>
+            <action android:name="android.intent.action.VIEW" />
+            <category android:name="android.intent.category.DEFAULT" />
+            <category android:name="android.intent.category.BROWSABLE" />
+            <data
+                android:scheme="com.example.shopping.auth"
+                android:host="callback" />
+        </intent-filter>
         </activity>
         <!-- Don't delete the meta-data below.
              This is used by the Flutter tool to generate GeneratedPluginRegistrant.java -->
@@ -82,4 +90,4 @@
                 android:mimeType="text/plain"/>
         </intent>
     </queries>
-</manifest>
\ No newline at end of file
+</manifest>
diff --git a/ios/Runner/Info.plist b/ios/Runner/Info.plist
index 75367dc8..0f741628 100644
--- a/ios/Runner/Info.plist
+++ b/ios/Runner/Info.plist
@@ -22,6 +22,19 @@
 		<string>????</string>
 		<key>CFBundleVersion</key>
 		<string>$(FLUTTER_BUILD_NUMBER)</string>
+		<key>CFBundleURLTypes</key>
+		<array>
+			<dict>
+				<key>CFBundleTypeRole</key>
+				<string>Editor</string>
+				<key>CFBundleURLName</key>
+				<string>com.example.shopping.auth</string>
+				<key>CFBundleURLSchemes</key>
+				<array>
+					<string>com.example.shopping.auth</string>
+				</array>
+			</dict>
+		</array>
 		<key>LSRequiresIPhoneOS</key>
 		<true/>
 		<key>NSCameraUsageDescription</key>
diff --git a/lib/user/core/services/remote/dio_helper.dart b/lib/user/core/services/remote/dio_helper.dart
index 026f9fb2..3809fe8d 100644
--- a/lib/user/core/services/remote/dio_helper.dart
+++ b/lib/user/core/services/remote/dio_helper.dart
@@ -166,6 +166,8 @@ class DioHelper {
   /// Result-based DELETE request for migrated features.
   Future<Either<Failure, Response<T>>> delete<T>({
     required String url,
+    dynamic data,
+    Map<String, dynamic>? queryParameters,
     required AccessTokenType accessToken,
     Options? options,
     CancelToken? cancelToken,
@@ -173,6 +175,8 @@ class DioHelper {
     return _request<T>(
       () => dio.delete<T>(
         url,
+        data: data,
+        queryParameters: queryParameters,
         options: _mergeOptions(options, accessToken),
         cancelToken: cancelToken,
       ),
diff --git a/lib/user/core/utils/bloc_observer.dart b/lib/user/core/utils/bloc_observer.dart
index c3d06e5f..b972490d 100644
--- a/lib/user/core/utils/bloc_observer.dart
+++ b/lib/user/core/utils/bloc_observer.dart
@@ -14,7 +14,10 @@ class MyBlocObserver extends BlocObserver {
   @override
   void onChange(BlocBase bloc, Change change) {
     super.onChange(bloc, change);
-    developer.log('🔸 onChange: ${bloc.runtimeType} $change');
+    developer.log(
+      '🔸 onChange: ${bloc.runtimeType} '
+      '${change.currentState.runtimeType} -> ${change.nextState.runtimeType}',
+    );
   }
␠
   @override
diff --git a/lib/user/injection_container.dart b/lib/user/injection_container.dart
index f1e579de..b531fe8f 100644
--- a/lib/user/injection_container.dart
+++ b/lib/user/injection_container.dart
@@ -3,6 +3,15 @@ import 'package:dio/dio.dart';
 import 'package:flutter/widgets.dart';
 import 'package:flutter_secure_storage/flutter_secure_storage.dart';
 import 'package:get_it/get_it.dart';
+import 'package:shopping/user/core/features/user_profile/feature.dart'
+    as user_profile_feature;
+import 'package:shopping/user/core/services/remote/supabase_rest_configuration.dart';
+import 'package:shopping/user/features/authentication/account_access/feature.dart'
+    as account_access_feature;
+import 'package:shopping/user/features/authentication/supabase_session_management/feature.dart'
+    as supabase_session_feature;
+import 'package:shopping/user/features/google_maps/feature.dart'
+    as google_maps_feature;
 import 'package:shared_preferences/shared_preferences.dart';
 import 'package:shopping/user/core/app_cubit/controller/app_cubit.dart';
 import 'package:shopping/user/core/app_cubit/controller/app_states.dart';
@@ -131,6 +140,58 @@ import 'features/conversations/presentation/controller/conversations_cubit.dart'
␠
 final GetIt sl = GetIt.instance;
␠
+Future<bool> initSupabaseAuth() async {
+  sl.registerLazySingleton<SupabaseRestConfiguration>(
+    () => const SupabaseRestConfiguration.fromEnvironment(),
+  );
+  final SharedPreferences sharedPreferences =
+      await SharedPreferences.getInstance();
+  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);
+  sl.registerLazySingleton<CacheHelper>(
+    () => CacheHelper(sharedPreferences: sl<SharedPreferences>()),
+  );
+  sl.registerLazySingleton<SecureStorageHelper>(
+    () => SecureStorageHelper(flutterSecureStorage: FlutterSecureStorage()),
+  );
+  sl.registerLazySingleton<Dio>(() {
+    final Dio dio = Dio(
+      BaseOptions(
+        receiveDataWhenStatusError: true,
+        sendTimeout: const Duration(seconds: 25),
+        connectTimeout: const Duration(seconds: 25),
+        receiveTimeout: const Duration(seconds: 25),
+      ),
+    );
+    dio.interceptors.addAll([
+      DioPrettyLogger.interceptor,
+      ContentTypeInterceptor(),
+    ]);
+    return dio;
+  });
+  sl.registerLazySingleton<DioHelper>(() => DioHelper(dio: sl<Dio>()));
+  sl.registerLazySingleton<PermissionHandlerService>(
+    PermissionHandlerService.new,
+  );
+
+  supabase_session_feature.registerSupabaseSessionManagementFeatureDependencies(
+    serviceLocator: sl,
+  );
+  user_profile_feature.registerUserProfileFeatureDependencies(
+    serviceLocator: sl,
+  );
+  account_access_feature.registerAccountAccessFeatureDependencies(
+    serviceLocator: sl,
+  );
+  google_maps_feature.registerGoogleMapsFeatureDependencies(serviceLocator: sl);
+
+  final Either<Failure, dynamic> themePreferenceResult = sl<CacheHelper>()
+      .getData(key: sl<CacheHelper>().isDarkKey);
+  final dynamic savedThemePreference = themePreferenceResult.getOrElse(
+    () => false,
+  );
+  return savedThemePreference is bool && savedThemePreference;
+}
+
 Future<void> init() async {
   /// Features
␠
diff --git a/lib/user/main_user.dart b/lib/user/main_user.dart
index 4f2ffa45..a581c08a 100644
--- a/lib/user/main_user.dart
+++ b/lib/user/main_user.dart
@@ -1,20 +1,35 @@
 import 'package:flutter_bloc/flutter_bloc.dart';
+import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';
 import 'package:shopping/user/injection_container.dart' as user_di;
-import 'package:shopping/user/features/authentication/splash/feature.dart';
 import 'package:material_ui/material_ui.dart';
 import 'package:shopping/user/muzboot_app.dart';
+
 import 'core/utils/bloc_observer.dart';
␠
 void main() async {
   WidgetsFlutterBinding.ensureInitialized();
-  await user_di.init();
-  await initializeSplashVideoPlayer(serviceLocator: user_di.sl);
+  final bool initialIsDarkTheme = await user_di.initSupabaseAuth();
   Bloc.observer = MyBlocObserver();
-  runApp(const UserApp());
+  runApp(
+    UserApp(
+      accountAccessCubit: user_di.sl<AccountAccessCubit>(),
+      initialIsDarkTheme: initialIsDarkTheme,
+    ),
+  );
 }
␠
 class UserApp extends StatelessWidget {
-  const UserApp({super.key});
+  final AccountAccessCubit accountAccessCubit;
+  final bool initialIsDarkTheme;
+
+  const UserApp({
+    super.key,
+    required this.accountAccessCubit,
+    required this.initialIsDarkTheme,
+  });
   @override
-  Widget build(_) => const MuzbootApp();
+  Widget build(BuildContext context) => MuzbootApp(
+    accountAccessCubit: accountAccessCubit,
+    initialIsDarkTheme: initialIsDarkTheme,
+  );
 }
diff --git a/lib/user/muzboot_app.dart b/lib/user/muzboot_app.dart
index 0f37c67b..552da9bc 100644
--- a/lib/user/muzboot_app.dart
+++ b/lib/user/muzboot_app.dart
@@ -1,107 +1,67 @@
 import 'dart:async';
␠
-import 'package:material_ui/material_ui.dart';
 import 'package:flutter_bloc/flutter_bloc.dart';
 import 'package:flutter_screenutil/flutter_screenutil.dart';
-import 'package:shopping/user/core/utils/app_constants.dart';
-import 'package:shopping/user/features/authentication/splash/feature.dart';
-import 'package:shopping/user/injection_container.dart' as user_di;
-import 'core/utils/app_theme.dart';
-import 'core/utils/dialog.dart';
-import 'core/app_cubit/controller/app_cubit.dart';
-import 'core/app_cubit/controller/app_states.dart';
-import 'core/router/routes.dart';
+import 'package:go_router/go_router.dart';
+import 'package:material_ui/material_ui.dart';
+import 'package:shopping/user/core/router/supabase_routes.dart';
+import 'package:shopping/user/core/utils/app_theme.dart';
+import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';
␠
 class MuzbootApp extends StatefulWidget {
-  const MuzbootApp({super.key});
+  final AccountAccessCubit accountAccessCubit;
+  final bool initialIsDarkTheme;
+
+  const MuzbootApp({
+    super.key,
+    required this.accountAccessCubit,
+    required this.initialIsDarkTheme,
+  });
␠
   @override
-  State<MuzbootApp> createState() => _MuzbootAppState();
+  State<MuzbootApp> createState() => MuzbootAppState();
 }
␠
-class _MuzbootAppState extends State<MuzbootApp> with WidgetsBindingObserver {
-  late final AppCubit _appCubit = AppConstants.appCubit;
+class MuzbootAppState extends State<MuzbootApp> {
+  late final SupabaseRouterRefreshListenable refreshListenable;
+  late final GoRouter router;
␠
   @override
   void initState() {
     super.initState();
-    WidgetsBinding.instance.addObserver(this);
-    final lifecycleState = WidgetsBinding.instance.lifecycleState;
-    unawaited(
-      _appCubit.setPresenceForeground(
-        lifecycleState == null || lifecycleState == AppLifecycleState.resumed,
-      ),
+    refreshListenable = SupabaseRouterRefreshListenable(
+      accountAccessCubit: widget.accountAccessCubit,
     );
-    unawaited(_appCubit.setPresenceUserId(AppConstants.user?.id));
-  }
-
-  @override
-  void didChangeAppLifecycleState(AppLifecycleState state) {
-    unawaited(
-      _appCubit.setPresenceForeground(state == AppLifecycleState.resumed),
+    router = SupabaseRoutes.createRouter(
+      accountAccessCubit: widget.accountAccessCubit,
+      refreshListenable: refreshListenable,
     );
+    unawaited(widget.accountAccessCubit.restoreAccount());
   }
␠
   @override
   void dispose() {
-    WidgetsBinding.instance.removeObserver(this);
-    unawaited(_appCubit.setPresenceForeground(false));
-    unawaited(disposeSplashVideoPlayer(serviceLocator: user_di.sl));
+    router.dispose();
+    refreshListenable.dispose();
     super.dispose();
   }
␠
-  void _listener(BuildContext context, AppStates state) {
-    unawaited(_appCubit.setPresenceUserId(AppConstants.user?.id));
-
-    if (state is TokenFailedState) {
-      final navContext = rootNavigatorKey.currentContext;
-      if (navContext == null) return;
-
-      showAppJustOkDialog(
-        context: navContext,
-        title: 'WARNING',
-        content: 'UnAuthorized token:\nlogout',
-        type: DialogType.warning,
-        onOk: () async {
-          final String? logoutRoute = await AppConstants.appCubit.logout();
-          if (logoutRoute == null) return;
-          Routes.resetTo(logoutRoute);
-        },
-      );
-    }
-  }
-
   @override
   Widget build(BuildContext context) {
     return ScreenUtilInit(
       designSize: const Size(384.0, 805.3),
       minTextAdapt: true,
-      builder: (_, __) {
-        return BlocProvider.value(
-          value: AppConstants.appCubit,
-          child: BlocSelector<AppCubit, AppStates, bool>(
-            selector: (AppStates state) => state.isDarkTheme,
-            builder: (_, isDarkTheme) {
-              return ValueListenableBuilder<int>(
-                valueListenable: Routes.session,
-                builder: (_, sessionId, __) {
-                  return MaterialApp.router(
-                    key: ValueKey(sessionId),
-                    debugShowCheckedModeBanner: false,
-                    theme: AppThemes.lightTheme,
-                    darkTheme: AppThemes.darkTheme,
-                    themeMode: isDarkTheme ? ThemeMode.dark : ThemeMode.light,
-                    routerConfig: Routes.createRouter(sessionId),
-                    builder: (_, child) {
-                      return BlocListener<AppCubit, AppStates>(
-                        listener: _listener,
-                        child: child!,
-                      );
-                    },
-                  );
-                },
-              );
-            },
+      builder: (BuildContext context, Widget? child) {
+        return BlocProvider<AccountAccessCubit>.value(
+          value: widget.accountAccessCubit,
+          child: MaterialApp.router(
+            debugShowCheckedModeBanner: false,
+            theme: AppThemes.lightTheme,
+            darkTheme: AppThemes.darkTheme,
+            themeMode: widget.initialIsDarkTheme
+                ? ThemeMode.dark
+                : ThemeMode.light,
+            routerConfig: router,
           ),
         );
       },
diff --git a/linux/flutter/generated_plugin_registrant.cc b/linux/flutter/generated_plugin_registrant.cc
index 85a24130..b005e601 100644
--- a/linux/flutter/generated_plugin_registrant.cc
+++ b/linux/flutter/generated_plugin_registrant.cc
@@ -6,14 +6,22 @@
␠
 #include "generated_plugin_registrant.h"
␠
+#include <app_links_linux/app_links_plugin_linux.h>
 #include <file_selector_linux/file_selector_plugin.h>
 #include <flutter_secure_storage_linux/flutter_secure_storage_linux_plugin.h>
+#include <url_launcher_linux/url_launcher_plugin.h>
␠
 void fl_register_plugins(FlPluginRegistry* registry) {
+  g_autoptr(FlPluginRegistrar) app_links_linux_registrar =
+      fl_plugin_registry_get_registrar_for_plugin(registry, "AppLinksPluginLinux");
+  app_links_plugin_linux_register_with_registrar(app_links_linux_registrar);
   g_autoptr(FlPluginRegistrar) file_selector_linux_registrar =
       fl_plugin_registry_get_registrar_for_plugin(registry, "FileSelectorPlugin");
   file_selector_plugin_register_with_registrar(file_selector_linux_registrar);
   g_autoptr(FlPluginRegistrar) flutter_secure_storage_linux_registrar =
       fl_plugin_registry_get_registrar_for_plugin(registry, "FlutterSecureStorageLinuxPlugin");
   flutter_secure_storage_linux_plugin_register_with_registrar(flutter_secure_storage_linux_registrar);
+  g_autoptr(FlPluginRegistrar) url_launcher_linux_registrar =
+      fl_plugin_registry_get_registrar_for_plugin(registry, "UrlLauncherPlugin");
+  url_launcher_plugin_register_with_registrar(url_launcher_linux_registrar);
 }
diff --git a/linux/flutter/generated_plugins.cmake b/linux/flutter/generated_plugins.cmake
index 7aea3ec1..0c43f633 100644
--- a/linux/flutter/generated_plugins.cmake
+++ b/linux/flutter/generated_plugins.cmake
@@ -3,8 +3,10 @@
 #
␠
 list(APPEND FLUTTER_PLUGIN_LIST
+  app_links_linux
   file_selector_linux
   flutter_secure_storage_linux
+  url_launcher_linux
 )
␠
 list(APPEND FLUTTER_FFI_PLUGIN_LIST
diff --git a/macos/Flutter/GeneratedPluginRegistrant.swift b/macos/Flutter/GeneratedPluginRegistrant.swift
index dfeb9ab9..1f2215c8 100644
--- a/macos/Flutter/GeneratedPluginRegistrant.swift
+++ b/macos/Flutter/GeneratedPluginRegistrant.swift
@@ -5,6 +5,7 @@
 import FlutterMacOS
 import Foundation
␠
+import app_links
 import connectivity_plus
 import device_info_plus
 import file_selector_macos
@@ -14,9 +15,11 @@ import package_info_plus
 import path_provider_foundation
 import shared_preferences_foundation
 import sqflite_darwin
+import url_launcher_macos
 import video_player_avfoundation
␠
 func RegisterGeneratedPlugins(registry: FlutterPluginRegistry) {
+  AppLinksMacosPlugin.register(with: registry.registrar(forPlugin: "AppLinksMacosPlugin"))
   ConnectivityPlusPlugin.register(with: registry.registrar(forPlugin: "ConnectivityPlusPlugin"))
   DeviceInfoPlusMacosPlugin.register(with: registry.registrar(forPlugin: "DeviceInfoPlusMacosPlugin"))
   FileSelectorPlugin.register(with: registry.registrar(forPlugin: "FileSelectorPlugin"))
@@ -26,5 +29,6 @@ func RegisterGeneratedPlugins(registry: FlutterPluginRegistry) {
   PathProviderPlugin.register(with: registry.registrar(forPlugin: "PathProviderPlugin"))
   SharedPreferencesPlugin.register(with: registry.registrar(forPlugin: "SharedPreferencesPlugin"))
   SqflitePlugin.register(with: registry.registrar(forPlugin: "SqflitePlugin"))
+  UrlLauncherPlugin.register(with: registry.registrar(forPlugin: "UrlLauncherPlugin"))
   VideoPlayerPlugin.register(with: registry.registrar(forPlugin: "VideoPlayerPlugin"))
 }
diff --git a/pubspec.lock b/pubspec.lock
index b6948abb..471e7810 100644
--- a/pubspec.lock
+++ b/pubspec.lock
@@ -9,6 +9,38 @@ packages:
       url: "https://pub.dev"
     source: hosted
     version: "2.0.3"
+  app_links:
+    dependency: "direct main"
+    description:
+      name: app_links
+      sha256: "08ba88bf19d9edea33130cb71c8ced2cb982b4e00b82efef4a434d1357bc69c3"
+      url: "https://pub.dev"
+    source: hosted
+    version: "7.2.2"
+  app_links_linux:
+    dependency: transitive
+    description:
+      name: app_links_linux
+      sha256: "734aa57a2f65d1b35c3643384ccfbe668730157a08479bfa488e10a9da847853"
+      url: "https://pub.dev"
+    source: hosted
+    version: "1.0.5"
+  app_links_platform_interface:
+    dependency: transitive
+    description:
+      name: app_links_platform_interface
+      sha256: "7546f09a6e93f4a2df2fe2bd40a5c6c64310ac461b036d82b43033be7a59f809"
+      url: "https://pub.dev"
+    source: hosted
+    version: "2.0.4"
+  app_links_web:
+    dependency: transitive
+    description:
+      name: app_links_web
+      sha256: "382d32c6f486f15b1d7f5d6a37a70a481a4fc08382eef419d373169921a3e765"
+      url: "https://pub.dev"
+    source: hosted
+    version: "1.0.5"
   archive:
     dependency: transitive
     description:
@@ -138,13 +170,13 @@ packages:
     source: hosted
     version: "0.3.5+1"
   crypto:
-    dependency: transitive
+    dependency: "direct main"
     description:
       name: crypto
-      sha256: c8ea0233063ba03258fbcf2ca4d6dadfefe14f02fab57702265467a19f27fadf
+      sha256: e3626ae6270383c9e3a549f34c9e4cd26c09ae6a9adaab2bf4737a00340efdc4
       url: "https://pub.dev"
     source: hosted
-    version: "3.0.7"
+    version: "3.0.8"
   csslib:
     dependency: transitive
     description:
@@ -1338,6 +1370,70 @@ packages:
       url: "https://pub.dev"
     source: hosted
     version: "2.3.1"
+  url_launcher:
+    dependency: "direct main"
+    description:
+      name: url_launcher
+      sha256: e8cc955c97e06df9879140a1fe301f3d493f01b7c62dec7f46834be31d7e9fda
+      url: "https://pub.dev"
+    source: hosted
+    version: "6.3.3"
+  url_launcher_android:
+    dependency: transitive
+    description:
+      name: url_launcher_android
+      sha256: b8073b1e5173d63afe1a18985a75896d72f759d3bc1817eb1ae8d26e8527cceb
+      url: "https://pub.dev"
+    source: hosted
+    version: "6.3.35"
+  url_launcher_ios:
+    dependency: transitive
+    description:
+      name: url_launcher_ios
+      sha256: "8faa1aab294f1ab4040b43660c887b0418d5fa4f0cffef76a484e6aa1092eb4a"
+      url: "https://pub.dev"
+    source: hosted
+    version: "6.4.2"
+  url_launcher_linux:
+    dependency: transitive
+    description:
+      name: url_launcher_linux
+      sha256: "10f86fef4c2c43563fa6c211ff9cf757adf4d3ab762c56bd430664a947d70cd0"
+      url: "https://pub.dev"
+    source: hosted
+    version: "3.2.3"
+  url_launcher_macos:
+    dependency: transitive
+    description:
+      name: url_launcher_macos
+      sha256: "5e835a3b869c2d70325349c81c5a45c28e20791265b67b2669da6b08c5cd5201"
+      url: "https://pub.dev"
+    source: hosted
+    version: "3.2.6"
+  url_launcher_platform_interface:
+    dependency: transitive
+    description:
+      name: url_launcher_platform_interface
+      sha256: "552f8a1e663569be95a8190206a38187b531910283c3e982193e4f2733f01029"
+      url: "https://pub.dev"
+    source: hosted
+    version: "2.3.2"
+  url_launcher_web:
+    dependency: transitive
+    description:
+      name: url_launcher_web
+      sha256: "85c81589622fbc87c1c683aaea164d3604a7777495a79d91e39ffcdec39ddb34"
+      url: "https://pub.dev"
+    source: hosted
+    version: "2.4.3"
+  url_launcher_windows:
+    dependency: transitive
+    description:
+      name: url_launcher_windows
+      sha256: "6c5ad3f22cd4c38e089b81963b3cd7bb83b111b2df5dce008bb066162f42e429"
+      url: "https://pub.dev"
+    source: hosted
+    version: "3.1.6"
   uuid:
     dependency: transitive
     description:
diff --git a/pubspec.yaml b/pubspec.yaml
index db4ee023..d4964143 100644
--- a/pubspec.yaml
+++ b/pubspec.yaml
@@ -31,6 +31,10 @@ dependencies:
   flutter:
     sdk: flutter
␠
+  app_links: ^7.2.2
+  crypto: ^3.0.8
+  url_launcher: ^6.3.3
+
   # The following adds the Cupertino Icons font to your application.
   # Use with the CupertinoIcons class for iOS style icons.
   cupertino_icons: ^1.0.8
diff --git a/windows/flutter/generated_plugin_registrant.cc b/windows/flutter/generated_plugin_registrant.cc
index 797e4ed6..c5280850 100644
--- a/windows/flutter/generated_plugin_registrant.cc
+++ b/windows/flutter/generated_plugin_registrant.cc
@@ -6,13 +6,17 @@
␠
 #include "generated_plugin_registrant.h"
␠
+#include <app_links/app_links_plugin_c_api.h>
 #include <connectivity_plus/connectivity_plus_windows_plugin.h>
 #include <file_selector_windows/file_selector_windows.h>
 #include <flutter_secure_storage_windows/flutter_secure_storage_windows_plugin.h>
 #include <geolocator_windows/geolocator_windows.h>
 #include <permission_handler_windows/permission_handler_windows_plugin.h>
+#include <url_launcher_windows/url_launcher_windows.h>
␠
 void RegisterPlugins(flutter::PluginRegistry* registry) {
+  AppLinksPluginCApiRegisterWithRegistrar(
+      registry->GetRegistrarForPlugin("AppLinksPluginCApi"));
   ConnectivityPlusWindowsPluginRegisterWithRegistrar(
       registry->GetRegistrarForPlugin("ConnectivityPlusWindowsPlugin"));
   FileSelectorWindowsRegisterWithRegistrar(
@@ -23,4 +27,6 @@ void RegisterPlugins(flutter::PluginRegistry* registry) {
       registry->GetRegistrarForPlugin("GeolocatorWindows"));
   PermissionHandlerWindowsPluginRegisterWithRegistrar(
       registry->GetRegistrarForPlugin("PermissionHandlerWindowsPlugin"));
+  UrlLauncherWindowsRegisterWithRegistrar(
+      registry->GetRegistrarForPlugin("UrlLauncherWindows"));
 }
diff --git a/windows/flutter/generated_plugins.cmake b/windows/flutter/generated_plugins.cmake
index 55af6966..ecbd5f72 100644
--- a/windows/flutter/generated_plugins.cmake
+++ b/windows/flutter/generated_plugins.cmake
@@ -3,11 +3,13 @@
 #
␠
 list(APPEND FLUTTER_PLUGIN_LIST
+  app_links
   connectivity_plus
   file_selector_windows
   flutter_secure_storage_windows
   geolocator_windows
   permission_handler_windows
+  url_launcher_windows
 )
␠
 list(APPEND FLUTTER_FFI_PLUGIN_LIST
```

