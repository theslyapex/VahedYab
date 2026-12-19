import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

async function requireMfaIfEnrolled(authClient: any, token: string) {
  const [{ data: claimsData, error: claimsError }, { data: factorsData, error: factorsError }] = await Promise.all([
    authClient.auth.getClaims(token),
    authClient.auth.mfa.listFactors(),
  ]);
  if (claimsError || factorsError) {
    return { ok: false, status: 503, message: "بررسی امنیت نشست انجام نشد؛ دوباره تلاش کنید." };
  }
  const factors = [...(factorsData?.totp || []), ...(factorsData?.phone || [])];
  const enrolled = factors.some((factor: any) => factor.status === "verified");
  const aal = (claimsData?.claims as Record<string, unknown> | undefined)?.aal;
  if (enrolled && aal !== "aal2") {
    return { ok: false, status: 403, message: "برای ادامه، ابتدا کد تأیید دومرحله‌ای را وارد کنید." };
  }
  return { ok: true, status: 200, message: "" };
}

const response = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json; charset=utf-8", "Cache-Control": "no-store" },
  });

Deno.serve(async (req: Request) => {
  if (req.method !== "POST") return response({ error: "Method not allowed" }, 405);
  try {
    const authorization = req.headers.get("Authorization") || "";
    const token = authorization.toLowerCase().startsWith("bearer ") ? authorization.slice(7).trim() : "";
    if (!token) return response({ error: "Authentication required" }, 401);

    const url = Deno.env.get("SUPABASE_URL") || "";
    const anon = Deno.env.get("SUPABASE_ANON_KEY") || "";
    const service = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") || "";
    if (!url || !anon || !service) return response({ error: "Service unavailable" }, 503);

    const auth = createClient(url, anon, { auth: { persistSession: false, autoRefreshToken: false }, global: { headers: { Authorization: `Bearer ${token}` } } });
    const { data, error } = await auth.auth.getUser(token);
    const user = data?.user;
    if (error || !user?.id || !user.email_confirmed_at) return response({ error: "Invalid or unverified session" }, 401);

    const mfa = await requireMfaIfEnrolled(auth, token);
    if (!mfa.ok) return response({ error: mfa.message }, mfa.status);

    const body = await req.json().catch(() => ({}));
    const action = String(body?.action || "");
    const db = createClient(url, service, { auth: { persistSession: false, autoRefreshToken: false } });

    if (action === "list") {
      const { data: devices, error: listError } = await db.from("mobile_push_devices")
        .select("id, platform, device_label, is_active, created_at, updated_at, last_seen_at")
        .eq("user_id", user.id).eq("is_active", true)
        .order("last_seen_at", { ascending: false });
      if (listError) throw listError;
      return response({ ok: true, devices: devices || [] });
    }

    if (action === "deactivate") {
      const deviceId = String(body?.device_id || "").trim();
      if (!/^[0-9a-f-]{36}$/i.test(deviceId)) return response({ error: "Invalid device id" }, 400);
      const { data: changed, error: updateError } = await db.from("mobile_push_devices")
        .update({ is_active: false, updated_at: new Date().toISOString() })
        .eq("id", deviceId).eq("user_id", user.id).select("id").maybeSingle();
      if (updateError) throw updateError;
      if (!changed) return response({ error: "Device not found" }, 404);
      return response({ ok: true, deactivated: true });
    }

    const fcmToken = String(body?.fcm_token || "").trim();
    if (!fcmToken || fcmToken.length > 4096) return response({ error: "Invalid device token" }, 400);
    if (action === "register") {
      const platform = String(body?.platform || "");
      if (platform !== "android") return response({ error: "Unsupported platform" }, 400);
      const { error: upsertError } = await db.from("mobile_push_devices").upsert({
        user_id: user.id,
        fcm_token: fcmToken,
        platform,
        device_label: String(body?.device_label || "Android").slice(0, 120) || "Android",
        is_active: true,
        updated_at: new Date().toISOString(),
        last_seen_at: new Date().toISOString(),
      }, { onConflict: "fcm_token" });
      if (upsertError) throw upsertError;
      return response({ ok: true, registered: true });
    }
    if (action === "unregister") {
      const { error: deleteError } = await db.from("mobile_push_devices")
        .delete().eq("user_id", user.id).eq("fcm_token", fcmToken);
      if (deleteError) throw deleteError;
      return response({ ok: true, unregistered: true });
    }
    return response({ error: "Unknown action" }, 400);
  } catch (error) {
    console.error("mobile-push-devices", error);
    return response({ error: "Could not update push subscription" }, 500);
  }
});