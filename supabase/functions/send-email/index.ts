import { Webhook } from "https://esm.sh/standardwebhooks@1.0.0";

interface EmailJsFailure {
  httpCode: number;
  code: string;
  message: string;
  shouldRetry: boolean;
}

interface ProviderDiagnostics {
  providerCode: string | null;
  providerRequestId: string | null;
}

const emailJsSendUrl: string = "https://api.emailjs.com/api/v1.0/email/send";
const appName: string = "Shopping";
const maximumPayloadSizeBytes: number = 20 * 1024;
const emailJsTimeoutMilliseconds: number = 3500;

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

function readString(value: unknown): string | null {
  if (typeof value !== "string") {
    return null;
  }

  const trimmedValue: string = value.trim();
  return trimmedValue.length > 0 ? trimmedValue : null;
}

function readSecret(secretName: string): string | null {
  const secretValue: string | undefined = Deno.env.get(secretName);
  return secretValue?.trim() || null;
}

function createHookErrorResponse(
  httpCode: number,
  errorCode: string,
  message: string,
  shouldRetry: boolean = false,
): Response {
  const responseHeaders: Headers = new Headers({
    "Content-Type": "application/json; charset=utf-8",
  });

  if (shouldRetry) {
    responseHeaders.set("Retry-After", "true");
  }

  const responseBody = {
    error: {
      code: errorCode,
      http_code: httpCode,
      message: `[${errorCode}] ${message}`,
    },
  };

  return new Response(JSON.stringify(responseBody), {
    status: httpCode,
    headers: responseHeaders,
  });
}

function getSafeProviderIdentifier(value: string | null): string | null {
  if (value === null || !/^[A-Za-z0-9._-]{1,120}$/.test(value)) {
    return null;
  }

  return value;
}

function getProviderDiagnostics(providerBody: string): ProviderDiagnostics {
  try {
    const parsedBody: unknown = JSON.parse(providerBody);

    if (!isRecord(parsedBody)) {
      return {
        providerCode: null,
        providerRequestId: null,
      };
    }

    let errorRecord: Record<string, unknown> = parsedBody;

    if (isRecord(parsedBody["error"])) {
      errorRecord = parsedBody["error"];
    }

    const providerCode: string | null =
      readString(errorRecord["error_code"]) ??
      readString(errorRecord["code"]);

    const providerRequestId: string | null =
      readString(errorRecord["requestId"]) ??
      readString(errorRecord["request_id"]) ??
      readString(parsedBody["requestId"]) ??
      readString(parsedBody["request_id"]);

    return {
      providerCode: getSafeProviderIdentifier(providerCode),
      providerRequestId: getSafeProviderIdentifier(providerRequestId),
    };
  } catch {
    return {
      providerCode: null,
      providerRequestId: null,
    };
  }
}

function redactProviderResponse(
  providerBody: string,
  sensitiveValues: string[],
): string {
  let safeProviderBody: string = providerBody;

  for (const sensitiveValue of sensitiveValues) {
    if (sensitiveValue.length > 0) {
      safeProviderBody = safeProviderBody.replaceAll(
        sensitiveValue,
        "[REDACTED]",
      );
    }
  }

  safeProviderBody = safeProviderBody.replace(
    /[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}/gi,
    "[REDACTED_EMAIL]",
  );

  return safeProviderBody.slice(0, 400);
}

function getEmailJsFailure(
  providerHttpStatus: number,
  providerBody: string,
): EmailJsFailure {
  const normalizedBody: string = providerBody.toLowerCase();

  if (
    normalizedBody.includes("template id not found") ||
    normalizedBody.includes("template_id_not_found") ||
    (normalizedBody.includes("template") &&
      normalizedBody.includes("not found"))
  ) {
    return {
      httpCode: 502,
      code: "EMAILJS_TEMPLATE_NOT_FOUND",
      message:
        "EmailJS could not find the template configured for this email action. Check the matching template ID secret in Supabase.",
      shouldRetry: false,
    };
  }

  if (
    normalizedBody.includes("service id not found") ||
    normalizedBody.includes("service_id_not_found")
  ) {
    return {
      httpCode: 502,
      code: "EMAILJS_SERVICE_NOT_FOUND",
      message:
        "EmailJS could not find the configured email service. Check EMAILJS_SERVICE_ID in Supabase.",
      shouldRetry: false,
    };
  }

  if (providerHttpStatus === 401 || providerHttpStatus === 403) {
    return {
      httpCode: 502,
      code: "EMAILJS_CREDENTIALS_REJECTED",
      message:
        "EmailJS rejected the request credentials or service permissions. Check the EmailJS keys and service access in Supabase and EmailJS.",
      shouldRetry: false,
    };
  }

  if (providerHttpStatus === 422 || normalizedBody.includes("recipient")) {
    return {
      httpCode: 502,
      code: "EMAILJS_RECIPIENT_OR_TEMPLATE_DATA_REJECTED",
      message:
        "EmailJS rejected the recipient or a required template value. Check the template recipient field and its email and passcode variables.",
      shouldRetry: false,
    };
  }

  if (providerHttpStatus === 429) {
    return {
      httpCode: 429,
      code: "EMAILJS_RATE_LIMITED",
      message:
        "EmailJS is temporarily limiting email requests. Wait briefly, then try again.",
      shouldRetry: true,
    };
  }

  if (providerHttpStatus >= 500) {
    return {
      httpCode: 503,
      code: "EMAILJS_TEMPORARILY_UNAVAILABLE",
      message:
        `EmailJS returned a server error (HTTP ${providerHttpStatus}). Try again shortly.`,
      shouldRetry: true,
    };
  }

  return {
    httpCode: 502,
    code: "EMAILJS_REQUEST_REJECTED",
    message:
      `EmailJS rejected the email request (HTTP ${providerHttpStatus}). Check the sanitized provider details in the Edge Function logs.`,
    shouldRetry: false,
  };
}

Deno.serve(async (request: Request): Promise<Response> => {
  const edgeRequestId: string = crypto.randomUUID();

  try {
    if (request.method !== "POST") {
      return createHookErrorResponse(
        405,
        "METHOD_NOT_ALLOWED",
        "The Send Email Hook only accepts POST requests.",
      );
    }

    const contentType: string = request.headers
      .get("content-type")
      ?.toLowerCase() ?? "";

    if (!contentType.includes("application/json")) {
      return createHookErrorResponse(
        415,
        "INVALID_CONTENT_TYPE",
        "Supabase must send the hook payload as application/json.",
      );
    }

    const hookSecretValue: string | null =
      readSecret("SEND_EMAIL_HOOK_SECRET");

    if (hookSecretValue === null) {
      console.error(JSON.stringify({
        event: "email_hook_configuration_error",
        code: "HOOK_SECRET_MISSING",
        edgeRequestId,
        missingSecret: "SEND_EMAIL_HOOK_SECRET",
      }));

      return createHookErrorResponse(
        500,
        "HOOK_SECRET_MISSING",
        "The authentication email hook is not configured. Check the Edge Function secrets.",
      );
    }

    const hookSecretPrefix: string = "v1,whsec_";
    const hookSigningSecret: string = hookSecretValue.startsWith(
      hookSecretPrefix,
    )
      ? hookSecretValue.slice(hookSecretPrefix.length)
      : hookSecretValue;

    if (hookSigningSecret.length === 0) {
      return createHookErrorResponse(
        500,
        "HOOK_SECRET_INVALID",
        "The authentication email hook secret is empty or incorrectly formatted.",
      );
    }

    const requiredHookHeaders: string[] = [
      "webhook-id",
      "webhook-timestamp",
      "webhook-signature",
    ];

    const missingHookHeaders: string[] = requiredHookHeaders.filter(
      (headerName: string) => !request.headers.has(headerName),
    );

    if (missingHookHeaders.length > 0) {
      return createHookErrorResponse(
        400,
        "HOOK_SIGNATURE_HEADERS_MISSING",
        "The signed Supabase hook headers are missing. Confirm this request is coming from the configured Supabase Auth Hook.",
      );
    }

    let rawPayload: string;

    try {
      rawPayload = await request.text();
    } catch {
      return createHookErrorResponse(
        400,
        "HOOK_BODY_UNREADABLE",
        "The Supabase Auth Hook request body could not be read.",
      );
    }

    const payloadSizeBytes: number = new TextEncoder().encode(rawPayload)
      .byteLength;

    if (payloadSizeBytes > maximumPayloadSizeBytes) {
      return createHookErrorResponse(
        413,
        "HOOK_PAYLOAD_TOO_LARGE",
        "The Supabase Auth Hook payload exceeded the 20 KB limit.",
      );
    }

    let verifiedPayload: unknown;

    try {
      const webhook: Webhook = new Webhook(hookSigningSecret);
      verifiedPayload = webhook.verify(
        rawPayload,
        Object.fromEntries(request.headers.entries()),
      );
    } catch (error: unknown) {
      const errorName: string = error instanceof Error
        ? error.name
        : "UnknownError";

      console.error(JSON.stringify({
        event: "email_hook_verification_failed",
        code: "HOOK_SIGNATURE_INVALID",
        edgeRequestId,
        errorName,
      }));

      return createHookErrorResponse(
        401,
        "HOOK_SIGNATURE_INVALID",
        "Supabase Auth Hook signature verification failed. Check that SEND_EMAIL_HOOK_SECRET matches the secret configured for this Auth Hook.",
      );
    }

    if (!isRecord(verifiedPayload)) {
      return createHookErrorResponse(
        400,
        "HOOK_PAYLOAD_INVALID",
        "Supabase Auth returned an invalid hook payload.",
      );
    }

    const user: unknown = verifiedPayload["user"];
    const emailData: unknown = verifiedPayload["email_data"];

    if (!isRecord(user) || !isRecord(emailData)) {
      return createHookErrorResponse(
        400,
        "HOOK_PAYLOAD_FIELDS_MISSING",
        "The signed hook payload is missing its user or email_data object.",
      );
    }

    const recipientEmail: string | null = readString(user["email"]);
    const emailActionType: string | null = readString(
      emailData["email_action_type"],
    );
    const verificationCode: string | null = readString(emailData["token"]);

    if (
      recipientEmail === null ||
      !recipientEmail.includes("@") ||
      /\s/.test(recipientEmail)
    ) {
      return createHookErrorResponse(
        400,
        "RECIPIENT_EMAIL_INVALID",
        "Supabase did not provide a valid recipient email address for this authentication email.",
      );
    }

    if (emailActionType === null) {
      return createHookErrorResponse(
        400,
        "EMAIL_ACTION_TYPE_MISSING",
        "Supabase did not identify whether this email is for signup or recovery.",
      );
    }

    if (verificationCode === null) {
      return createHookErrorResponse(
        400,
        "OTP_MISSING",
        "Supabase did not provide an OTP in email_data.token, so no email was sent.",
      );
    }

    let templateSecretName: string;

    if (emailActionType === "signup") {
      templateSecretName = "EMAILJS_TEMPLATE_ID";
    } else if (emailActionType === "recovery") {
      templateSecretName = "EMAILJS_RECOVERY_TEMPLATE_ID";
    } else {
      console.error(JSON.stringify({
        event: "email_hook_action_not_supported",
        code: "EMAIL_ACTION_NOT_SUPPORTED",
        edgeRequestId,
        emailActionType,
      }));

      return createHookErrorResponse(
        400,
        "EMAIL_ACTION_NOT_SUPPORTED",
        `This function currently sends OTP emails only for signup and password recovery. Received action: ${emailActionType}.`,
      );
    }

    const emailJsServiceId: string | null = readSecret("EMAILJS_SERVICE_ID");
    const emailJsPublicKey: string | null = readSecret("EMAILJS_PUBLIC_KEY");
    const emailJsPrivateKey: string | null = readSecret("EMAILJS_PRIVATE_KEY");
    const emailJsTemplateId: string | null = readSecret(templateSecretName);

    const missingSecrets: string[] = [];

    if (emailJsServiceId === null) {
      missingSecrets.push("EMAILJS_SERVICE_ID");
    }

    if (emailJsPublicKey === null) {
      missingSecrets.push("EMAILJS_PUBLIC_KEY");
    }

    if (emailJsPrivateKey === null) {
      missingSecrets.push("EMAILJS_PRIVATE_KEY");
    }

    if (emailJsTemplateId === null) {
      missingSecrets.push(templateSecretName);
    }

    if (missingSecrets.length > 0) {
      console.error(JSON.stringify({
        event: "email_hook_configuration_error",
        code: "EMAILJS_SECRET_MISSING",
        edgeRequestId,
        emailActionType,
        missingSecrets,
      }));

      return createHookErrorResponse(
        500,
        "EMAILJS_SECRET_MISSING",
        `Email delivery is not configured for ${emailActionType}. Check the required EmailJS secrets in Supabase.`,
      );
    }

    const selectedTemplateId: string = emailJsTemplateId;
    const emailJsAbortController: AbortController = new AbortController();
    const emailJsTimeoutId: number = setTimeout(
      () => emailJsAbortController.abort(),
      emailJsTimeoutMilliseconds,
    );

    let emailJsResponse: Response;

    try {
      emailJsResponse = await fetch(emailJsSendUrl, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          service_id: emailJsServiceId,
          template_id: selectedTemplateId,
          user_id: emailJsPublicKey,
          accessToken: emailJsPrivateKey,
          template_params: {
            email: recipientEmail,
            passcode: verificationCode,
            app_name: appName,
            email_action_type: emailActionType,
          },
        }),
        signal: emailJsAbortController.signal,
      });
    } catch (error: unknown) {
      const errorName: string = error instanceof Error
        ? error.name
        : "UnknownError";
      const timedOut: boolean = emailJsAbortController.signal.aborted;

      console.error(JSON.stringify({
        event: "emailjs_connection_failed",
        code: timedOut ? "EMAILJS_TIMEOUT" : "EMAILJS_CONNECTION_FAILED",
        edgeRequestId,
        emailActionType,
        errorName,
      }));

      return createHookErrorResponse(
        503,
        timedOut ? "EMAILJS_TIMEOUT" : "EMAILJS_CONNECTION_FAILED",
        timedOut
          ? "The request to EmailJS timed out. The delivery result could not be confirmed; try again shortly."
          : "The connection to EmailJS failed. The delivery result could not be confirmed; try again shortly.",
        true,
      );
    } finally {
      clearTimeout(emailJsTimeoutId);
    }

    if (!emailJsResponse.ok) {
      let providerBody: string = "";

      try {
        providerBody = await emailJsResponse.text();
      } catch {
        providerBody = "";
      }

      const emailJsFailure: EmailJsFailure = getEmailJsFailure(
        emailJsResponse.status,
        providerBody,
      );

      const providerDiagnostics: ProviderDiagnostics =
        getProviderDiagnostics(providerBody);

      const sensitiveValues: string[] = [
        recipientEmail,
        verificationCode,
        emailJsServiceId,
        selectedTemplateId,
        emailJsPublicKey,
        emailJsPrivateKey,
        hookSecretValue,
      ];

      const safeProviderResponse: string = redactProviderResponse(
        providerBody,
        sensitiveValues,
      );

      console.error(JSON.stringify({
        event: "emailjs_send_rejected",
        code: emailJsFailure.code,
        edgeRequestId,
        emailActionType,
        providerHttpStatus: emailJsResponse.status,
        providerCode: providerDiagnostics.providerCode,
        providerRequestId: providerDiagnostics.providerRequestId,
        providerResponse: safeProviderResponse,
      }));

      return createHookErrorResponse(
        emailJsFailure.httpCode,
        emailJsFailure.code,
        emailJsFailure.message,
        emailJsFailure.shouldRetry,
      );
    }

    console.info(JSON.stringify({
      event: "emailjs_send_succeeded",
      edgeRequestId,
      emailActionType,
      providerHttpStatus: emailJsResponse.status,
    }));

    return new Response("{}", {
      status: 200,
      headers: {
        "Content-Type": "application/json; charset=utf-8",
      },
    });
  } catch (error: unknown) {
    const errorName: string = error instanceof Error
      ? error.name
      : "UnknownError";

    console.error(JSON.stringify({
      event: "email_hook_unexpected_error",
      code: "UNEXPECTED_HOOK_ERROR",
      edgeRequestId,
      errorName,
    }));

    return createHookErrorResponse(
      500,
      "UNEXPECTED_HOOK_ERROR",
      `An unexpected server error occurred while preparing the authentication email. Reference: ${edgeRequestId}. Check the Edge Function logs.`,
    );
  }
});