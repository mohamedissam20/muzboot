import { Webhook } from 'https://esm.sh/standardwebhooks@1.0.0'

const maxPayloadBytes: number = 20_000

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null && !Array.isArray(value)
}

function jsonResponse(status: number, body: unknown, retryable: boolean = false): Response {
  const headers: Headers = new Headers({ 'Content-Type': 'application/json' })

  if (retryable) {
    headers.set('retry-after', 'true')
  }

  return new Response(JSON.stringify(body), { status, headers })
}

function errorResponse(status: number, message: string, retryable: boolean = false): Response {
  return jsonResponse(status, { error: { http_code: status, message } }, retryable)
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
    return errorResponse(405, 'Method not allowed')
  }

  const hookSecret: string | undefined = Deno.env.get('SEND_EMAIL_HOOK_SECRET')
  const emailjsServiceId: string | undefined = Deno.env.get('EMAILJS_SERVICE_ID')
  const emailjsTemplateId: string | undefined = Deno.env.get('EMAILJS_TEMPLATE_ID')
  const emailjsPublicKey: string | undefined = Deno.env.get('EMAILJS_PUBLIC_KEY')
  const emailjsPrivateKey: string | undefined = Deno.env.get('EMAILJS_PRIVATE_KEY')

  if (!hookSecret || !emailjsServiceId || !emailjsTemplateId || !emailjsPublicKey || !emailjsPrivateKey) {
    return errorResponse(500, 'Email delivery is not configured')
  }

  let payload: string

  try {
    payload = await request.text()
  } catch {
    return errorResponse(400, 'Invalid request body')
  }

  const payloadBytes: number = new TextEncoder().encode(payload).byteLength

  if (payloadBytes > maxPayloadBytes) {
    return errorResponse(413, 'Request body is too large')
  }

  let event: unknown

  try {
    event = verifyWebhook(request, payload, hookSecret)
  } catch {
    return errorResponse(401, 'Invalid webhook signature')
  }

  if (!isRecord(event) || !isRecord(event.user) || !isRecord(event.email_data)) {
    return errorResponse(400, 'Invalid email hook payload')
  }

  const email: unknown = event.user.email
  const emailToken: unknown = event.email_data.token
  const emailActionType: unknown = event.email_data.email_action_type

  if (
    typeof email !== 'string'
    || email.length > 320
    || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)
    || typeof emailToken !== 'string'
    || !/^\d{4,10}$/.test(emailToken)
    || (emailActionType !== 'signup' && emailActionType !== 'recovery')
  ) {
    return errorResponse(400, 'Unsupported or invalid email action')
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
    return errorResponse(503, 'Email delivery provider is temporarily unavailable', true)
  }

  if (!emailjsResponse.ok) {
    const retryable: boolean = emailjsResponse.status === 429 || emailjsResponse.status >= 500
    const status: number = retryable ? 503 : 502
    let emailjsResponseBody: string = ''

    try {
      emailjsResponseBody = await emailjsResponse.text()
    } catch {
      emailjsResponseBody = 'Unable to read provider response body'
    }

    const sensitiveValues: string[] = [
      email,
      emailToken,
      emailjsServiceId,
      emailjsTemplateId,
      emailjsPublicKey,
      emailjsPrivateKey,
    ]
    let safeResponseBody: string = emailjsResponseBody

    for (const sensitiveValue of sensitiveValues) {
      safeResponseBody = safeResponseBody.replaceAll(sensitiveValue, '[redacted]')
    }

    console.error('EmailJS request rejected', {
      status: emailjsResponse.status,
      response: safeResponseBody.slice(0, 300),
    })

    return errorResponse(status, 'Email delivery provider rejected the request', retryable)
  }

  return jsonResponse(200, {})
})
