import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), {
  status,
  headers: { "Content-Type": "application/json; charset=utf-8", "Cache-Control": "no-store" },
});

Deno.serve(async (req: Request) => {
  if (req.method !== "POST") return json({ error: "Method not allowed" }, 405);
  try {
    const url = Deno.env.get("SUPABASE_URL") || "";
    const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") || "";
    const dispatchToken = req.headers.get("x-vahedyab-push-token") || "";
    if (!url || !serviceKey || !dispatchToken) return json({ error: "Unauthorized" }, 401);

    const db = createClient(url, serviceKey, { auth: { persistSession: false, autoRefreshToken: false } });
    const { data: valid, error: validationError } = await db.rpc(
      "validate_vahedyab_push_dispatch_token",
      { p_token: dispatchToken },
    );
    if (validationError || valid !== true) return json({ error: "Unauthorized" }, 401);

    const { data: jobs, error: jobsError } = await db.from("vahedyab_push_outbox")
      .select("id,notification_id,user_id,attempts")
      .eq("status", "pending")
      .order("created_at", { ascending: true })
      .limit(40);
    if (jobsError) throw jobsError;

    let sent = 0;
    let failed = 0;
    let skipped = 0;
    for (const job of jobs || []) {
      const { data: notification, error: notificationError } = await db.from("account_notifications")
        .select("id,user_id,title,body,source,source_id,event_key")
        .eq("id", job.notification_id)
        .maybeSingle();
      if (notificationError || !notification) {
        await db.from("vahedyab_push_outbox").update({
          status: "failed",
          attempts: Number(job.attempts || 0) + 1,
          last_error: "notification_not_found",
          processed_at: new Date().toISOString(),
        }).eq("id", job.id);
        failed++;
        continue;
      }

      const response = await fetch(`${url}/functions/v1/firebase-push-send`, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "Authorization": `Bearer ${serviceKey}`,
        },
        body: JSON.stringify({
          user_id: notification.user_id,
          title: notification.title,
          body: notification.body,
          data: {
            notification_id: notification.id,
            source: notification.source || "",
            source_id: notification.source_id || "",
            event_key: notification.event_key || "",
          },
        }),
      });

      const result = await response.json().catch(() => ({}));
      const attempts = Number(job.attempts || 0) + 1;
      if (response.ok && result?.ok === true &&
          (Number(result?.sent || 0) > 0 || Number(result?.failed || 0) === 0)) {
        await db.from("vahedyab_push_outbox").update({
          status: "sent",
          attempts,
          last_error: "",
          processed_at: new Date().toISOString(),
        }).eq("id", job.id);
        if (Number(result?.sent || 0) > 0) sent++;
        else skipped++;
      } else {
        const terminal = attempts >= 5;
        await db.from("vahedyab_push_outbox").update({
          status: terminal ? "failed" : "pending",
          attempts,
          last_error: `dispatch_http_${response.status}`,
          processed_at: terminal ? new Date().toISOString() : null,
        }).eq("id", job.id);
        failed++;
      }
    }

    return json({ ok: true, processed: (jobs || []).length, sent, skipped, failed });
  } catch (error) {
    console.error("vahedyab-push-dispatch", error);
    return json({ error: "Push dispatch failed" }, 500);
  }
});
