enum JwtType { non, stored, special }

/// API-key authentication is opt-in; omit the `apiKey` argument when unneeded.
enum ApiKeyType { stored, special }

const String dioJwtExtraKey = 'jwt';
const String dioTokenExtraKey = 'token';
const String dioApiKeyExtraKey = 'apiKey';
const String dioApiKeyMapExtraKey = 'apiKeyMap';
const String dioRefreshSessionRequestExtraKey = '__is_refresh_call__';
const String dioRetryExtraKey = '__token_retry__';
