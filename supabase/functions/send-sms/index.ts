import { Webhook } from 'https://esm.sh/standardwebhooks@1.0.0'

const maxPayloadBytes: number = 20_000

interface ProviderFailure {
  errorCode: string
  message: string
  requestId: string | null
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null && !Array.isArray(value)
}

function jsonResponse(status: number, body: unknown): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json' },
  })
}

function errorResponse(status: number, errorCode: string, message: string): Response {
  console.error('Send SMS hook request failed', {
    error_code: errorCode,
    http_status: status,
  })

  const responseMessage: string = `AUTH_ERROR_CODE=${errorCode}; ${message}`

  return jsonResponse(status, {
    error: {
      http_code: status,
      error_code: errorCode,
      message: responseMessage,
    },
  })
}

function classifyYCloudRejection(
  status: number,
  responseBody: string,
): ProviderFailure {
  let providerError: Record<string, unknown> | null = null

  try {
    const responseData: unknown = JSON.parse(responseBody)
    if (isRecord(responseData) && isRecord(responseData.error)) {
      providerError = responseData.error
    }
  } catch {
    providerError = null
  }

  const rawProviderCode: unknown = providerError?.code
  const providerCode: string = typeof rawProviderCode === 'string'
      && /^[A-Za-z][A-Za-z0-9_]{0,63}$/.test(rawProviderCode)
      ? rawProviderCode.toUpperCase()
      : `HTTP_${status}`
  const rawRequestId: unknown = providerError?.requestId
  const requestId: string | null = typeof rawRequestId === 'string'
      && /^[A-Za-z0-9_-]{1,100}$/.test(rawRequestId)
      ? rawRequestId
      : null

  if (providerCode === 'SENDER_ID_UNAVAILABLE') {
    return {
      errorCode: 'YCLOUD_SENDER_ID_UNAVAILABLE',
      message: 'YCloud says the configured sender ID is not registered or is still under review. Check YCLOUD_FROM_NUMBER in YCloud.',
      requestId,
    }
  }

  if (providerCode === 'ACCOUNT_LIMITED') {
    return {
      errorCode: 'YCLOUD_ACCOUNT_LIMITED',
      message: 'YCloud limits this account from sending to this destination. Trial accounts may need the destination phone number verified in YCloud.',
      requestId,
    }
  }

  if (providerCode === 'ACCOUNT_UNAVAILABLE') {
    return {
      errorCode: 'YCLOUD_ACCOUNT_UNAVAILABLE',
      message: 'YCloud reports that the account is unavailable. Check the YCloud account status or contact YCloud support.',
      requestId,
    }
  }

  if (providerCode === 'BALANCE_INSUFFICIENT') {
    return {
      errorCode: 'YCLOUD_BALANCE_INSUFFICIENT',
      message: 'The YCloud account does not have enough balance to send this SMS. Add balance in YCloud before retrying.',
      requestId,
    }
  }

  if (providerCode === 'MESSAGING_REGION_UNSUPPORTED') {
    return {
      errorCode: 'YCLOUD_REGION_UNSUPPORTED',
      message: 'YCloud does not support SMS delivery to this destination region. Use a supported region or configure another SMS provider.',
      requestId,
    }
  }

  if (providerCode === 'SMS_SIGNATURE_UNAVAILABLE') {
    return {
      errorCode: 'YCLOUD_SMS_SIGNATURE_UNAVAILABLE',
      message: 'YCloud says the configured SMS signature is not approved for the destination region.',
      requestId,
    }
  }

  if (
    providerCode === 'PARAM_INVALID'
    || providerCode === 'PARAM_INVALID_LENGTH'
    || providerCode === 'PARAM_MISSING'
    || providerCode === 'PARAM_NOT_MATCH'
    || providerCode === 'BAD_REQUEST'
  ) {
    return {
      errorCode: 'YCLOUD_PARAMETER_INVALID',
      message: 'YCloud rejected an SMS parameter. Check that the destination uses E.164 format and that the sender ID is configured for this route.',
      requestId,
    }
  }

  if (
    providerCode === 'ACCOUNT_RATE_LIMITED'
    || providerCode === 'SENDER_RATE_LIMITED'
    || providerCode === 'TOO_MANY_REQUESTS'
  ) {
    return {
      errorCode: 'YCLOUD_RATE_LIMITED',
      message: 'YCloud rate-limited SMS delivery. Wait before requesting another code.',
      requestId,
    }
  }

  if (providerCode === 'UNAUTHORIZED') {
    return {
      errorCode: 'YCLOUD_API_KEY_REJECTED',
      message: 'YCloud rejected the configured API key. Check YCLOUD_API_KEY in Supabase Edge Function Secrets.',
      requestId,
    }
  }

  if (providerCode === 'RECIPIENT_IN_BLOCK_LIST' || providerCode === 'RECIPIENT_UNSUBSCRIBED') {
    return {
      errorCode: 'YCLOUD_RECIPIENT_BLOCKED',
      message: 'YCloud will not send messages to this destination because it is blocked or unsubscribed. Review the recipient status in YCloud.',
      requestId,
    }
  }

  if (providerCode === 'CONTENT_PROHIBITED') {
    return {
      errorCode: 'YCLOUD_CONTENT_PROHIBITED',
      message: 'YCloud blocked the SMS content under its messaging rules. Review the verification message configuration.',
      requestId,
    }
  }

  if (providerCode === 'CONTENT_TOO_LARGE') {
    return {
      errorCode: 'YCLOUD_CONTENT_TOO_LARGE',
      message: 'YCloud rejected the SMS because its content is too long. Shorten the verification message and retry.',
      requestId,
    }
  }

  if (
    providerCode === 'SERVICE_UNAVAILABLE'
    || providerCode === 'INTERNAL_SERVER_ERROR'
    || status >= 500
  ) {
    return {
      errorCode: 'YCLOUD_PROVIDER_UNAVAILABLE',
      message: 'YCloud is temporarily unable to process SMS delivery. Request another code later.',
      requestId,
    }
  }

  if (providerCode === 'FORBIDDEN') {
    return {
      errorCode: `YCLOUD_${providerCode}`,
      message: `YCloud denied this SMS request (code ${providerCode}). Check account permissions and sender configuration.`,
      requestId,
    }
  }

  return {
    errorCode: `YCLOUD_${providerCode}`,
    message: requestId === null
        ? `YCloud rejected the SMS request with HTTP ${status} (code ${providerCode}). Check the YCloud account configuration or contact support.`
        : `YCloud rejected the SMS request with HTTP ${status} (code ${providerCode}). Contact support with request ID ${requestId}.`,
    requestId,
  }
}

function verifyWebhook(request: Request, payload: string, secret: string): unknown {
  const signatures: string[] = secret.split('|')
  let verifiedPayload: unknown

  for (const signature of signatures) {
    const trimmedSignature: string = signature.trim()

    if (!trimmedSignature.startsWith('v1,whsec_')) {
      continue
    }

    const encodedSecret: string = trimmedSignature.slice('v1,whsec_'.length)

    try {
      const webhook: Webhook = new Webhook(encodedSecret)
      verifiedPayload = webhook.verify(payload, Object.fromEntries(request.headers))
      return verifiedPayload
    } catch {
      // Continue in case the project is rotating between multiple hook secrets.
    }
  }

  throw new Error('Webhook signature verification failed')
}

Deno.serve(async (request: Request): Promise<Response> => {
  if (request.method !== 'POST') {
    return errorResponse(405, 'SMS_HOOK_METHOD_NOT_ALLOWED', 'The SMS delivery hook only accepts POST requests.')
  }

  const hookSecret: string | undefined = Deno.env.get('SEND_SMS_HOOK_SECRET')
  const ycloudApiKey: string | undefined = Deno.env.get('YCLOUD_API_KEY')
  const ycloudFromNumber: string | undefined = Deno.env.get('YCLOUD_FROM_NUMBER')

  if (!hookSecret) {
    return errorResponse(500, 'SMS_HOOK_SECRET_MISSING', 'The Send SMS Hook signing secret is missing from Supabase Edge Function Secrets.')
  }

  let payload: string

  try {
    payload = await request.text()
  } catch {
    return errorResponse(400, 'SMS_HOOK_BODY_UNREADABLE', 'The SMS hook request body could not be read.')
  }

  const payloadBytes: number = new TextEncoder().encode(payload).byteLength

  if (payloadBytes > maxPayloadBytes) {
    return errorResponse(413, 'SMS_HOOK_BODY_TOO_LARGE', 'The SMS hook request body exceeds the 20 KB limit.')
  }

  let event: unknown

  try {
    event = verifyWebhook(request, payload, hookSecret)
  } catch {
    return errorResponse(401, 'SMS_HOOK_SIGNATURE_INVALID', 'Supabase Auth could not be verified. Check the Send SMS Hook signing secret.')
  }

  if (!isRecord(event) || !isRecord(event.user) || !isRecord(event.sms)) {
    return errorResponse(400, 'SMS_HOOK_PAYLOAD_INVALID', 'Supabase Auth sent an SMS hook payload with missing or invalid fields.')
  }

  if (!ycloudApiKey) {
    return errorResponse(500, 'YCLOUD_API_KEY_MISSING', 'YCLOUD_API_KEY is missing from Supabase Edge Function Secrets.')
  }
  if (!ycloudFromNumber) {
    return errorResponse(500, 'YCLOUD_FROM_NUMBER_MISSING', 'YCLOUD_FROM_NUMBER is missing from Supabase Edge Function Secrets.')
  }

  const phone: unknown = event.user.phone
  const smsToken: unknown = event.sms.otp

  if (typeof phone !== 'string' || !/^\+[1-9]\d{7,14}$/.test(phone)) {
    const phoneValue: string | null = typeof phone === 'string' ? phone : null
    const phoneDigitCount: number | null = phoneValue === null
        ? null
        : (phoneValue.match(/\d/g) ?? []).length

    console.error('Supabase Auth provided an invalid SMS recipient format', {
      phone_type: phone === null ? 'null' : typeof phone,
      phone_length: phoneValue?.length ?? null,
      phone_digit_count: phoneDigitCount,
      phone_starts_with_plus: phoneValue?.startsWith('+') ?? false,
      phone_contains_whitespace: phoneValue === null ? null : /\s/.test(phoneValue),
    })

    return errorResponse(400, 'SMS_RECIPIENT_INVALID', 'Supabase Auth provided a phone number that is not in E.164 format.')
  }

  if (typeof smsToken !== 'string' || !/^\d{6}$/.test(smsToken)) {
    return errorResponse(400, 'SMS_OTP_INVALID', 'Supabase Auth provided an SMS code outside the configured 6 digit format.')
  }

  const ycloudSenderId: string = ycloudFromNumber.trim()

  if (ycloudSenderId.length === 0) {
    return errorResponse(500, 'YCLOUD_FROM_NUMBER_EMPTY', 'YCLOUD_FROM_NUMBER is present but empty in Supabase Edge Function Secrets.')
  }

  let ycloudResponse: Response

  try {
    ycloudResponse = await fetch('https://api.ycloud.com/v2/sms', {
      method: 'POST',
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'X-API-Key': ycloudApiKey,
      },
      body: JSON.stringify({
        to: phone,
        text: `Muzboot code: ${smsToken}. Do not share.`,
        senderId: ycloudSenderId,
      }),
      signal: AbortSignal.timeout(2500),
    })
  } catch {
    console.error('YCloud request failed', { error_code: 'YCLOUD_NETWORK_ERROR' })
    return errorResponse(502, 'YCLOUD_NETWORK_ERROR', 'The server could not reach YCloud before its 2.5 second timeout. Request another code to retry.')
  }

  if (!ycloudResponse.ok) {
    let ycloudResponseBody: string = ''

    try {
      ycloudResponseBody = await ycloudResponse.text()
    } catch {
      ycloudResponseBody = ''
    }

    const providerFailure: ProviderFailure = classifyYCloudRejection(
      ycloudResponse.status,
      ycloudResponseBody,
    )

    console.error('YCloud request rejected', {
      error_code: providerFailure.errorCode,
      provider_http_status: ycloudResponse.status,
      provider_request_id: providerFailure.requestId,
    })

    return errorResponse(502, providerFailure.errorCode, providerFailure.message)
  }

  return jsonResponse(200, {})
})
