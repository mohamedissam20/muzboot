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

  const hookSecret: string | undefined = Deno.env.get('SEND_SMS_HOOK_SECRET')
  const ycloudApiKey: string | undefined = Deno.env.get('YCLOUD_API_KEY')
  const ycloudFromNumber: string | undefined = Deno.env.get('YCLOUD_FROM_NUMBER')

  if (!hookSecret || !ycloudApiKey || !ycloudFromNumber) {
    return errorResponse(500, 'SMS delivery is not configured')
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

  if (!isRecord(event) || !isRecord(event.user) || !isRecord(event.sms)) {
    return errorResponse(400, 'Invalid SMS hook payload')
  }

  const phone: unknown = event.user.phone
  const smsToken: unknown = event.sms.otp

  if (
    typeof phone !== 'string'
    || !/^\+[1-9]\d{7,14}$/.test(phone)
    || typeof smsToken !== 'string'
    || !/^\d{6}$/.test(smsToken)
  ) {
    return errorResponse(400, 'Invalid SMS recipient or code')
  }

  const ycloudSenderId: string = ycloudFromNumber.trim()

  if (ycloudSenderId.length === 0) {
    return errorResponse(500, 'SMS sender ID is not configured')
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
    return errorResponse(503, 'SMS delivery provider is temporarily unavailable', true)
  }

  if (!ycloudResponse.ok) {
    const retryable: boolean = ycloudResponse.status === 429 || ycloudResponse.status >= 500
    const status: number = retryable ? 503 : 502

    return errorResponse(status, 'SMS delivery provider rejected the request', retryable)
  }

  return jsonResponse(200, {})
})
