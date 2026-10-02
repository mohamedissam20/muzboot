---
trigger: always_on
description: "Dio/DioHelper networking and Content-Type behavior."
---

# Networking Rules

Use Dio and the project's centralized DioHelper.

Do not create independent Dio clients inside features when centralized networking infrastructure already exists.

## Content-Type

Content-Type is a DEFAULT, not an unconditional override.

If the request has no Content-Type:
    application/json

If the request already has a Content-Type:
    preserve the provided value exactly.

Possible values include:
- application/json
- multipart/form-data
- text/event-stream
- other API-specific values

Never blindly overwrite an existing Content-Type.

## Cancellation

Use Dio CancelToken where appropriate, especially for:
- search
- long-running requests
- streaming
- page-owned requests
- requests owned by a Cubit's lifecycle

Preserve the existing interceptor architecture for authentication, tokens, Content-Type, and error mapping.
