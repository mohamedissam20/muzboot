class AuthenticationRoutePaths {
  static const String registerScreen = "/registerScreen";
  static const String forgetPasswordScreen = "/forgetPasswordScreen";
  static const String verifyOtpScreen = "/verifyOtpScreen";
  static const String resetPasswordScreen = "/resetPasswordScreen";
  static const String rememberMeScreen = "/rememberMeScreen";

  // These Authentication routes can open Register without that navigation
  // being a logout from the application.
  static const Set<String> authenticationRoutePathsForRegisterLogoutDetection = {registerScreen, forgetPasswordScreen, verifyOtpScreen, resetPasswordScreen, rememberMeScreen,};
}
