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
