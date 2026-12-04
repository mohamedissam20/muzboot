import 'package:flutter_test/flutter_test.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_states.dart';

void main() {
  test('navigation state differs from the loading state so Cubit emits it', () {
    const previousState = RegisterStates(
      startLoading: true,
      selectedIndex: 0,
      rememberMe: false,
    );
    const userData = UserDataEntity(
      userEntity: UserEntity(
        firstname: 'First',
        lastname: 'Last',
        phone: '+201000000000',
        email: 'person@example.test',
        lat: null,
        lng: null,
        id: 'user-1',
        writtenLocation: '',
        image: null,
        pin: null,
        countryKey: '+20',
        countryCode: 'EG',
      ),
      likes: [],
    );

    final NavigateToHomeScreen navigationState = NavigateToHomeScreen(
      previousState: previousState,
      userDataEntity: userData,
    );

    expect(navigationState, isNot(previousState));
    expect(navigationState.props, contains(userData));
  });
}
