---
trigger: always_on
description: "Scalable centralized Error Handler and exhaustive error discovery."
---

# Error Handling Rules

The project uses a centralized, scalable Error Handler reused across projects.

Do not create random feature-specific exception systems.

Treat errors as structured application data and map low-level errors centrally.

## Whenever implementing a feature

Identify realistic errors relevant to the operation and tell me:
1. Which errors can occur.
2. Which existing Error classes should represent them.
3. Which new Error classes may be needed.
4. Where each error should be mapped.
5. Which layer should handle it.

Consider applicable categories:

### Network
- no internet
- connection failure
- connection reset
- DNS/socket failure
- network unavailable

### HTTP
- 400 Bad Request
- 401 Unauthorized
- 403 Forbidden
- 404 Not Found
- 408 Request Timeout
- 409 Conflict
- 429 Too Many Requests
- 5xx Server Errors

### Dio
- connectionTimeout
- sendTimeout
- receiveTimeout
- connectionError
- badResponse
- cancel
- badCertificate
- unknown

### Authentication
- invalid credentials
- expired token
- invalid token
- refresh failure
- unauthorized
- session expired

### Parsing
- invalid JSON
- malformed response
- missing required field
- invalid type
- serialization/deserialization failure

### Storage
- cache failure
- local database failure
- local storage failure
- corrupted data

### File/Media
- file not found
- read/write failure
- upload failure
- invalid media

### Permissions
- denied
- permanently denied
- unavailable

### Location
- unavailable
- permission denied
- timeout
- service disabled

### Stream/SSE
- connection failure
- interruption
- malformed event
- invalid JSON event
- authentication failure
- cancellation
- timeout

### Platform
- platform exception
- unsupported operation
- native API failure

### Unknown
Always provide a safe unknown/unexpected path.

Do not silently ignore relevant error paths.
