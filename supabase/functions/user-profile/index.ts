import { withSupabase } from 'npm:@supabase/server@1';

type JsonObject = Record<string, unknown>;

function jsonResponse(status: number, data: JsonObject): Response {
  return Response.json(data, {
    status,
    headers: { 'Cache-Control': 'no-store' },
  });
}

function isRecord(value: unknown): value is JsonObject {
  return typeof value === 'object' && value !== null && !Array.isArray(value);
}

function isValidText(value: unknown, maximumLength: number): value is string {
  return typeof value === 'string' &&
    value.trim().length > 0 &&
    value.trim().length <= maximumLength;
}

function getRpcFailureResponse(
  action: string,
  errorCode: string | undefined,
): Response {
  console.error(JSON.stringify({
    event: 'user_profile_rpc_failed',
    action,
    errorCode: errorCode ?? 'UNKNOWN',
  }));

  if (errorCode === '42501') {
    return jsonResponse(403, {
      success: false,
      message: 'A full user account is required.',
    });
  }

  if (errorCode === '23514') {
    return jsonResponse(409, {
      success: false,
      message: 'Save your basic information before continuing.',
    });
  }

  if (errorCode === '22023') {
    return jsonResponse(400, {
      success: false,
      message: 'The submitted information is invalid.',
    });
  }

  return jsonResponse(500, {
    success: false,
    message: 'The profile request could not be completed.',
  });
}

Deno.serve(
  withSupabase(
    { auth: 'user' },
    async (request, context): Promise<Response> => {
      if (request.method !== 'POST') {
        return jsonResponse(405, {
          success: false,
          message: 'Method not allowed.',
        });
      }

      let body: unknown;

      try {
        body = await request.json();
      } catch {
        return jsonResponse(400, {
          success: false,
          message: 'The request body is invalid.',
        });
      }

      if (!isRecord(body) || typeof body.action !== 'string') {
        return jsonResponse(400, {
          success: false,
          message: 'The request body is invalid.',
        });
      }

      const userId: string | undefined = context.userClaims?.id;

      if (typeof userId !== 'string' || userId.trim().length === 0) {
        return jsonResponse(401, {
          success: false,
          message: 'Authentication is required.',
        });
      }

      if (context.jwtClaims?.is_anonymous !== false) {
        return jsonResponse(403, {
          success: false,
          message: 'A full user account is required.',
        });
      }

      try {
        switch (body.action) {
          case 'save_basic_info': {
            if (
              !isValidText(body.firstname, 80) ||
              !isValidText(body.lastname, 80) ||
              typeof body.age !== 'number' ||
              !Number.isInteger(body.age) ||
              body.age < 1 ||
              body.age > 120 ||
              typeof body.gender !== 'string' ||
              !['male', 'female', 'other'].includes(body.gender)
            ) {
              return jsonResponse(400, {
                success: false,
                message: 'Basic information is invalid.',
              });
            }

            const { data, error } = await context.supabaseAdmin.rpc(
              'save_user_basic_info',
              {
                p_user_id: userId,
                p_firstname: body.firstname.trim(),
                p_lastname: body.lastname.trim(),
                p_age: body.age,
                p_gender: body.gender,
              },
            );

            if (error) {
              return getRpcFailureResponse('save_basic_info', error.code);
            }

            if (!isRecord(data) || data.success !== true) {
              return jsonResponse(500, {
                success: false,
                message: 'Basic information could not be saved.',
              });
            }

            return jsonResponse(200, data);
          }

          case 'save_location': {
            const latitude: unknown = body.latitude;
            const longitude: unknown = body.longitude;

            if (
              typeof latitude !== 'number' ||
              !Number.isFinite(latitude) ||
              latitude < -90 ||
              latitude > 90 ||
              typeof longitude !== 'number' ||
              !Number.isFinite(longitude) ||
              longitude < -180 ||
              longitude > 180 ||
              !isValidText(body.name, 80) ||
              !isValidText(body.written, 1000)
            ) {
              return jsonResponse(400, {
                success: false,
                message: 'The location is invalid.',
              });
            }

            const { data, error } = await context.supabaseAdmin.rpc(
              'save_user_location',
              {
                p_user_id: userId,
                p_latitude: latitude,
                p_longitude: longitude,
                p_name: body.name.trim(),
                p_written: body.written.trim(),
              },
            );

            if (error) {
              return getRpcFailureResponse('save_location', error.code);
            }

            if (
              !isRecord(data) ||
              data.success !== true ||
              !isRecord(data.location)
            ) {
              return jsonResponse(500, {
                success: false,
                message: 'The location could not be saved.',
              });
            }

            return jsonResponse(200, data);
          }

          case 'skip_location': {
            const { data, error } = await context.supabaseAdmin.rpc(
              'skip_user_location',
              { p_user_id: userId },
            );

            if (error) {
              return getRpcFailureResponse('skip_location', error.code);
            }

            if (!isRecord(data) || data.success !== true) {
              return jsonResponse(500, {
                success: false,
                message: 'This step could not be skipped.',
              });
            }

            return jsonResponse(200, data);
          }

          case 'get_profile': {
            const authorization: string | null =
              request.headers.get('authorization');
            const accessToken: string | undefined =
              authorization?.match(/^Bearer\s+(.+)$/i)?.[1];

            if (!accessToken) {
              return jsonResponse(401, {
                success: false,
                message: 'Authentication is required.',
              });
            }

            const [
              authenticationUserResult,
              profileResult,
              locationsResult,
              likesResult,
            ] = await Promise.all([
              context.supabase.auth.getUser(accessToken),
              context.supabase
                .from('user_profiles')
                .select('firstname, lastname, age, gender')
                .eq('id', userId)
                .maybeSingle(),
              context.supabase
                .from('user_locations')
                .select('id, latitude, longitude, name, written')
                .eq('user_id', userId)
                .order('created_at'),
              context.supabase
                .from('user_liked_products')
                .select('product_id')
                .eq('user_id', userId),
            ]);

            if (authenticationUserResult.error) {
              return jsonResponse(401, {
                success: false,
                message: 'Authentication is required.',
              });
            }

            if (
              authenticationUserResult.data.user.id !== userId ||
              authenticationUserResult.data.user.is_anonymous
            ) {
              return jsonResponse(403, {
                success: false,
                message: 'A full user account is required.',
              });
            }

            if (
              profileResult.error ||
              locationsResult.error ||
              likesResult.error
            ) {
              console.error(JSON.stringify({
                event: 'user_profile_read_failed',
                action: 'get_profile',
              }));
              return jsonResponse(500, {
                success: false,
                message: 'The profile could not be loaded.',
              });
            }

            const profile = profileResult.data;
            const locations = locationsResult.data ?? [];
            const likes = likesResult.data ?? [];

            return jsonResponse(200, {
              success: true,
              profile: {
                id: userId,
                firstname: profile?.firstname ?? null,
                lastname: profile?.lastname ?? null,
                age: profile?.age ?? null,
                gender: profile?.gender ?? null,
                email: authenticationUserResult.data.user.email ?? null,
                likedProductsIds: likes.map(
                  (item: { product_id: string }) => item.product_id,
                ),
                locations,
                authenticationUser: authenticationUserResult.data.user,
              },
            });
          }

          default:
            return jsonResponse(400, {
              success: false,
              message: 'The requested action is not supported.',
            });
        }
      } catch {
        console.error(JSON.stringify({
          event: 'user_profile_unexpected_failure',
          action: body.action,
        }));

        return jsonResponse(503, {
          success: false,
          message: 'The profile service is temporarily unavailable.',
        });
      }
    },
  ),
);
