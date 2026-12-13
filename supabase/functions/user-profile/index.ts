import { createClient } from 'npm:@supabase/supabase-js@2';

const corsHeaders: Record<string, string> = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, apikey, content-type, x-client-info',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};

type JsonObject = Record<string, unknown>;

function jsonResponse(status: number, data: JsonObject): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
  });
}

function isRecord(value: unknown): value is JsonObject {
  return typeof value === 'object' && value !== null && !Array.isArray(value);
}

function isValidText(value: unknown, maximumLength: number): value is string {
  return typeof value === 'string' && value.trim().length > 0 && value.trim().length <= maximumLength;
}

Deno.serve(async (request: Request): Promise<Response> => {
  if (request.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  if (request.method !== 'POST') {
    return jsonResponse(405, { success: false, message: 'Method not allowed.' });
  }

  const authorization = request.headers.get('authorization');
  const accessToken = authorization?.match(/^Bearer\s+(.+)$/i)?.[1];
  if (!accessToken) {
    return jsonResponse(401, { success: false, message: 'Authentication is required.' });
  }

  let body: unknown;
  try {
    body = await request.json();
  } catch {
    return jsonResponse(400, { success: false, message: 'The request body is invalid.' });
  }
  if (!isRecord(body) || typeof body.action !== 'string') {
    return jsonResponse(400, { success: false, message: 'The request body is invalid.' });
  }

  const supabaseUrl = Deno.env.get('SUPABASE_URL');
  const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
  if (!supabaseUrl || !serviceRoleKey) {
    return jsonResponse(500, { success: false, message: 'The profile service is not configured.' });
  }

  const supabase = createClient(supabaseUrl, serviceRoleKey, {
    auth: { autoRefreshToken: false, persistSession: false },
  });
  const { data: userData, error: userError } = await supabase.auth.getUser(accessToken);
  if (userError || !userData.user) {
    return jsonResponse(401, { success: false, message: 'Authentication is required.' });
  }
  if (userData.user.is_anonymous) {
    return jsonResponse(403, { success: false, message: 'A full account is required.' });
  }

  const userId = userData.user.id;
  try {
    switch (body.action) {
      case 'save_basic_info': {
        if (!isValidText(body.firstname, 80) || !isValidText(body.lastname, 80) ||
          !Number.isInteger(body.age) || (body.age as number) < 1 || (body.age as number) > 120 ||
          !['male', 'female', 'other'].includes(String(body.gender))) {
          return jsonResponse(400, { success: false, message: 'Basic information is invalid.' });
        }
        const { data, error } = await supabase.rpc('save_user_basic_info', {
          p_user_id: userId,
          p_firstname: body.firstname.trim(),
          p_lastname: body.lastname.trim(),
          p_age: body.age,
          p_gender: body.gender,
        });
        if (error || !isRecord(data) || data.success !== true) {
          return jsonResponse(500, { success: false, message: 'Basic information could not be saved.' });
        }
        return jsonResponse(200, data);
      }
      case 'skip_basic_info': {
        const { data, error } = await supabase.rpc('skip_user_basic_info', {
          p_user_id: userId,
        });
        if (error || !isRecord(data) || data.success !== true) {
          return jsonResponse(500, { success: false, message: 'This step could not be skipped.' });
        }
        return jsonResponse(200, data);
      }
      case 'save_location': {
        const latitude = body.latitude;
        const longitude = body.longitude;
        if (typeof latitude !== 'number' || !Number.isFinite(latitude) || latitude < -90 || latitude > 90 ||
          typeof longitude !== 'number' || !Number.isFinite(longitude) || longitude < -180 || longitude > 180 ||
          !isValidText(body.name, 80) || !isValidText(body.written, 1000)) {
          return jsonResponse(400, { success: false, message: 'The location is invalid.' });
        }
        const { data, error } = await supabase.rpc('save_user_location', {
          p_user_id: userId,
          p_latitude: latitude,
          p_longitude: longitude,
          p_name: body.name.trim(),
          p_written: body.written.trim(),
        });
        if (error || !isRecord(data) || data.success !== true || !isRecord(data.location)) {
          return jsonResponse(500, { success: false, message: 'The location could not be saved.' });
        }
        return jsonResponse(200, data);
      }
      case 'skip_location': {
        const { data, error } = await supabase.rpc('skip_user_location', {
          p_user_id: userId,
        });
        if (error || !isRecord(data) || data.success !== true) {
          return jsonResponse(500, { success: false, message: 'This step could not be skipped.' });
        }
        return jsonResponse(200, data);
      }
      case 'get_profile': {
        const [profileResult, locationsResult, likesResult] = await Promise.all([
          supabase.from('user_profiles').select('firstname, lastname, age, gender').eq('id', userId).maybeSingle(),
          supabase.from('user_locations').select('id, latitude, longitude, name, written').eq('user_id', userId).order('created_at'),
          supabase.from('user_liked_products').select('product_id').eq('user_id', userId),
        ]);
        if (profileResult.error || locationsResult.error || likesResult.error) {
          return jsonResponse(500, { success: false, message: 'The profile could not be loaded.' });
        }
        const profile = profileResult.data;
        return jsonResponse(200, {
          success: true,
          profile: {
            id: userId,
            firstname: profile?.firstname ?? null,
            lastname: profile?.lastname ?? null,
            age: profile?.age ?? null,
            gender: profile?.gender ?? null,
            email: userData.user.email ?? null,
            likedProductsIds: likesResult.data.map((item: { product_id: string }) => item.product_id),
            locations: locationsResult.data,
            authenticationUser: userData.user,
          },
        });
      }
      default:
        return jsonResponse(400, { success: false, message: 'The requested action is not supported.' });
    }
  } catch {
    return jsonResponse(500, { success: false, message: 'The profile request could not be completed.' });
  }
});
