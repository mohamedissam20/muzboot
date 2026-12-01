class OAuthTransactionModel {
  final String codeVerifier;
  final String state;

  const OAuthTransactionModel({
    required this.codeVerifier,
    required this.state,
  });
}
