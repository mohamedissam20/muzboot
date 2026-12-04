import { Webhook } from 'https://esm.sh/standardwebhooks@1.0.0'

const maxPayloadBytes: number = 20_000

interface ProviderFailure {
  errorCode: string
  message: string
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
  const responseMessage: string = `AUTH_ERROR_CODE=${errorCode}; ${message}`

  return jsonResponse(status, {
    error: {
      http_code: status,
      error_code: errorCode,
      message: responseMessage,
    },
  })
}

function sanitizeProviderMessage(value: string, sensitiveValues: string[]): string {
  let sanitizedMessage: string = value

  for (const sensitiveValue of sensitiveValues) {
    if (sensitiveValue.length > 0) {
      sanitizedMessage = sanitizedMessage.replaceAll(sensitiveValue, '[redacted]')
    }
  }

  sanitizedMessage = sanitizedMessage
    .replace(/[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}/gi, '[redacted email]')
    .replace(/\+?[1-9]\d{7,14}/g, '[redacted phone]')
    .replace(/\b\d{4,10}\b/g, '[redacted code]')
    .replace(/[\u0000-\u001F\u007F]/g, ' ')
    .replace(/\s+/g, ' ')
    .trim()

  return sanitizedMessage.slice(0, 180)
}

function classifyEmailJsRejection(
  status: number,
  responseBody: string,
  sensitiveValues: string[],
): ProviderFailure {
  const normalizedBody: string = responseBody.toLowerCase()

  if (normalizedBody.includes('template id not found')) {
    return {
      errorCode: 'EMAILJS_TEMPLATE_NOT_FOUND',
      message: 'EmailJS could not find the configured email template. Correct EMAILJS_TEMPLATE_ID in Supabase Edge Function Secrets.',
    }
  }

  if (normalizedBody.includes('service id not found')) {
    return {
      errorCode: 'EMAILJS_SERVICE_NOT_FOUND',
      message: 'EmailJS could not find the configured email service. Correct EMAILJS_SERVICE_ID in Supabase Edge Function Secrets.',
    }
  }

  if (normalizedBody.includes('public key is invalid') || normalizedBody.includes('user_id parameter is required')) {
    return {
      errorCode: 'EMAILJS_PUBLIC_KEY_INVALID',
      message: 'EmailJS rejected the configured public key. Check EMAILJS_PUBLIC_KEY in Supabase Edge Function Secrets.',
    }
  }

  if (normalizedBody.includes('private key is invalid') || normalizedBody.includes('access token is invalid')) {
    return {
      errorCode: 'EMAILJS_PRIVATE_KEY_INVALID',
      message: 'EmailJS rejected the configured private key. Check EMAILJS_PRIVATE_KEY in Supabase Edge Function Secrets.',
    }
  }

  if (status === 429) {
    return {
      errorCode: 'EMAILJS_RATE_LIMITED',
      message: 'EmailJS is rate-limiting email delivery. Wait before requesting another code.',
    }
  }

  if (status >= 500) {
    return {
      errorCode: 'EMAILJS_PROVIDER_UNAVAILABLE',
      message: `EmailJS could not process the email request (HTTP ${status}). Try again later.`,
    }
  }

  const safeProviderMessage: string = sanitizeProviderMessage(responseBody, sensitiveValues)

  return {
    errorCode: 'EMAILJS_REQUEST_REJECTED',
    message: safeProviderMessage.length > 0
      ? `EmailJS rejected the email request (HTTP ${status}): ${safeProviderMessage}`
      : `EmailJS rejected the email request with HTTP ${status}. Check the service, template parameters, and account keys.`,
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
    return errorResponse(405, 'EMAIL_HOOK_METHOD_NOT_ALLOWED', 'The email delivery hook only accepts POST requests.')
  }

  const hookSecret: string | undefined = Deno.env.get('SEND_EMAIL_HOOK_SECRET')
  const emailjsServiceId: string | undefined = Deno.env.get('EMAILJS_SERVICE_ID')
  const emailjsTemplateId: string | undefined = Deno.env.get('EMAILJS_TEMPLATE_ID')
  const emailjsPublicKey: string | undefined = Deno.env.get('EMAILJS_PUBLIC_KEY')
  const emailjsPrivateKey: string | undefined = Deno.env.get('EMAILJS_PRIVATE_KEY')

  if (!hookSecret) {
    return errorResponse(500, 'EMAIL_HOOK_SECRET_MISSING', 'The Send Email Hook signing secret is missing from Supabase Edge Function Secrets.')
  }

  let payload: string

  try {
    payload = await request.text()
  } catch {
    return errorResponse(400, 'EMAIL_HOOK_BODY_UNREADABLE', 'The email hook request body could not be read.')
  }

  const payloadBytes: number = new TextEncoder().encode(payload).byteLength

  if (payloadBytes > maxPayloadBytes) {
    return errorResponse(413, 'EMAIL_HOOK_BODY_TOO_LARGE', 'The email hook request body exceeds the 20 KB limit.')
  }

  let event: unknown

  try {
    event = verifyWebhook(request, payload, hookSecret)
  } catch {
    return errorResponse(401, 'EMAIL_HOOK_SIGNATURE_INVALID', 'Supabase Auth could not be verified. Check the Send Email Hook signing secret.')
  }

  if (!isRecord(event) || !isRecord(event.user) || !isRecord(event.email_data)) {
    return errorResponse(400, 'EMAIL_HOOK_PAYLOAD_INVALID', 'Supabase Auth sent an email hook payload with missing or invalid fields.')
  }

  if (!emailjsServiceId) {
    return errorResponse(500, 'EMAILJS_SERVICE_ID_MISSING', 'EMAILJS_SERVICE_ID is missing from Supabase Edge Function Secrets.')
  }
  if (!emailjsTemplateId) {
    return errorResponse(500, 'EMAILJS_TEMPLATE_ID_MISSING', 'EMAILJS_TEMPLATE_ID is missing from Supabase Edge Function Secrets.')
  }
  if (!emailjsPublicKey) {
    return errorResponse(500, 'EMAILJS_PUBLIC_KEY_MISSING', 'EMAILJS_PUBLIC_KEY is missing from Supabase Edge Function Secrets.')
  }
  if (!emailjsPrivateKey) {
    return errorResponse(500, 'EMAILJS_PRIVATE_KEY_MISSING', 'EMAILJS_PRIVATE_KEY is missing from Supabase Edge Function Secrets.')
  }

  const email: unknown = event.user.email
  const emailToken: unknown = event.email_data.token
  const emailActionType: unknown = event.email_data.email_action_type

  if (typeof email !== 'string' || email.length > 320 || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
    return errorResponse(400, 'EMAIL_RECIPIENT_INVALID', 'Supabase Auth provided an invalid email recipient.')
  }

  if (typeof emailToken !== 'string' || !/^\d{4,10}$/.test(emailToken)) {
    return errorResponse(400, 'EMAIL_OTP_INVALID', 'Supabase Auth provided an email code outside the supported 4 to 10 digit format.')
  }

  if (emailActionType !== 'signup' && emailActionType !== 'recovery') {
    return errorResponse(400, 'EMAIL_ACTION_UNSUPPORTED', 'The email action must be signup or password recovery.')
  }

  const emailjsRequestBody: Record<string, unknown> = {
    service_id: emailjsServiceId,
    template_id: emailjsTemplateId,
    user_id: emailjsPublicKey,
    accessToken: emailjsPrivateKey,
    template_params: {
      email,
      passcode: emailToken,
      app_name: 'Shopping',
      email_action_type: emailActionType,
    },
  }

  let emailjsResponse: Response

  try {
    emailjsResponse = await fetch('https://api.emailjs.com/api/v1.0/email/send', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(emailjsRequestBody),
      signal: AbortSignal.timeout(2500),
    })
  } catch {
    console.error('EmailJS request failed', { error_code: 'EMAILJS_NETWORK_ERROR' })
    return errorResponse(502, 'EMAILJS_NETWORK_ERROR', 'The server could not reach EmailJS before its 2.5 second timeout. Request another code to retry.')
  }

  if (!emailjsResponse.ok) {
    let emailjsResponseBody: string = ''

    try {
      emailjsResponseBody = await emailjsResponse.text()
    } catch {
      emailjsResponseBody = ''
    }

    const sensitiveValues: string[] = [
      email,
      emailToken,
      hookSecret,
      emailjsServiceId,
      emailjsTemplateId,
      emailjsPublicKey,
      emailjsPrivateKey,
    ]
    const providerFailure: ProviderFailure = classifyEmailJsRejection(
      emailjsResponse.status,
      emailjsResponseBody,
      sensitiveValues,
    )

    console.error('EmailJS request rejected', {
      error_code: providerFailure.errorCode,
      provider_http_status: emailjsResponse.status,
    })

    return errorResponse(502, providerFailure.errorCode, providerFailure.message)
  }

  return jsonResponse(200, {})
})
