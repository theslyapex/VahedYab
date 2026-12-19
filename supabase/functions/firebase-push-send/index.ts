import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { SignJWT, importPKCS8 } from "npm:jose@5.9.6";

const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), {
  status, headers: { "Content-Type": "application/json; charset=utf-8", "Cache-Control": "no-store" },
});

async function googleAccessToken(account: any): Promise<string> {
  const now = Math.floor(Date.now() / 1000);
  const key = await importPKCS8(String(account.private_key).replace(/\\n/g, "\n"), "RS256");
  const assertion = await new SignJWT({
    scope: "https://www.googleapis.com/auth/firebase.messaging",
  }).setProtectedHeader({ alg: "RS256", typ: "JWT" })
    .setIssuer(account.client_email)
    .setSubject(account.client_email)
    .setAudience("https://oauth2.googleapis.com/token")
    .setIssuedAt(now).setExpirationTime(now + 3600).sign(key);

  const tokenResponse = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion,
    }),
  });
  const tokenData = await tokenResponse.json();
  if (!tokenResponse.ok || !tokenData.access_token) {
    throw new Error("Firebase OAuth token exchange failed");
  }
  return tokenData.access_token;
}

Deno.serve(async (req: Request) => {
  if (req.method !== "POST") return json({ error: "Method not allowed" }, 405);
  try {
    const url = Deno.env.get("SUPABASE_URL") || "";
    const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") || "";
    const authorization = req.headers.get("Authorization") || "";
    if (!serviceKey || authorization !== "Bearer " + serviceKey) {
      return json({ error: "Forbidden" }, 403);
    }

    const rawAccount = Deno.env.get("FIREBASE_SERVICE_ACCOUNT") || "";
    if (!rawAccount) return json({ error: "Firebase service account is not configured" }, 503);
    let account: any;
    try { account = JSON.parse(rawAccount); } catch { return json({ error: "Firebase service account secret is not valid JSON" }, 503); }
    if (!account.project_id || !account.client_email || !account.private_key) {
      return json({ error: "Firebase service account secret is incomplete" }, 503);
    }

    const body = await req.json().catch(() => ({}));
    if (body?.action === "health") {
      return json({ ok: true, firebase_configured: true, project_id: account.project_id });
    }
    const userId = String(body?.user_id || "").trim();
    const title = String(body?.title || "").trim().slice(0, 120);
    const messageBody = String(body?.body || "").trim().slice(0, 1000);
    if (!/^[0-9a-f-]{36}$/i.test(userId) || !title || !messageBody) {
      return json({ error: "user_id, title and body are required" }, 400);
    }

    const db = createClient(url, serviceKey, { auth: { persistSession: false, autoRefreshToken: false } });
    const { data: devices, error } = await db.from("mobile_push_devices")
      .select("id,fcm_token,platform").eq("user_id", userId).eq("is_active", true);
    if (error) throw error;
    if (!devices?.length) return json({ ok: true, sent: 0, failed: 0, message: "No active devices" });

    const accessToken = await googleAccessToken(account);
    const data = Object.fromEntries(Object.entries(body?.data || {}).slice(0, 20)
      .map(([key, value]) => [String(key).slice(0, 40), String(value).slice(0, 500)]));
    let sent = 0, failed = 0;
    for (const device of devices) {
      const result = await fetch(
        `https://fcm.googleapis.com/v1/projects/${account.project_id}/messages:send`,
        {
          method: "POST",
          headers: { Authorization: "Bearer " + accessToken, "Content-Type": "application/json" },
          body: JSON.stringify({
            message: {
              token: device.fcm_token,
              notification: { title, body: messageBody },
              data,
              android: { priority: "high", notification: { channel_id: "vahedyab_updates", color: "#244B35", sound: "default", default_vibrate_timings: true } },
            },
          }),
        },
      );
      if (result.ok) sent++;
      else {
        failed++;
        const errorText = await result.text();
        if (result.status === 404 || (result.status === 400 && /UNREGISTERED|INVALID_ARGUMENT/.test(errorText))) {
          await db.from("mobile_push_devices").update({ is_active: false, updated_at: new Date().toISOString() }).eq("id", device.id);
        }
        console.error("FCM delivery failed", result.status);
      }
    }
    return json({ ok: true, sent, failed });
  } catch (error) {
    console.error("firebase-push-send", error);
    return json({ error: "Push dispatch failed" }, 500);
  }
});