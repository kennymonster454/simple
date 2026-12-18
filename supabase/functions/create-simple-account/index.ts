// Creates username-based Simple Accounts without sending email to a fake Smail address.
// Smail addresses are internal messaging identities, not external mailboxes.
const PROJECT_URL = Deno.env.get("SUPABASE_URL")!;
const SERVICE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
const PROJECT_EMAIL_DOMAIN = "pyleeeggsntzkgqzvrxi.supabase.co";

const json = (value: unknown, status = 200) => new Response(JSON.stringify(value), {
  status,
  headers: {
    "Content-Type": "application/json",
    "Cache-Control": "no-store",
    "Access-Control-Allow-Origin": "*",
    "Access-Control-Allow-Headers": "authorization, apikey, content-type",
    "Access-Control-Allow-Methods": "POST, OPTIONS",
  },
});

async function sha256(value: string): Promise<string> {
  const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(value));
  return Array.from(new Uint8Array(digest)).map((b) => b.toString(16).padStart(2, "0")).join("");
}

async function consumeRateLimit(ipHash: string): Promise<boolean> {
  const response = await fetch(PROJECT_URL + "/rest/v1/rpc/consume_simple_account_signup_limit", {
    method: "POST",
    headers: {
      "apikey": SERVICE_KEY,
      "Authorization": "Bearer " + SERVICE_KEY,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({ p_ip_hash: ipHash }),
  });
  if (!response.ok) throw new Error("Account creation is temporarily unavailable.");
  return await response.json() === true;
}

Deno.serve(async (request: Request) => {
  if (request.method === "OPTIONS") return json({ ok: true });
  if (request.method !== "POST") return json({ error: "Method not allowed." }, 405);

  try {
    if (!PROJECT_URL || !SERVICE_KEY) throw new Error("Account service is not configured.");

    const body = await request.json();
    const username = String(body.username || "").trim().toLowerCase();
    const password = String(body.password || "");
    if (!/^[a-z0-9_]{3,24}$/.test(username)) {
      return json({ error: "Choose a username with 3–24 letters, numbers, or underscores." }, 400);
    }
    if (password.length < 8 || password.length > 128) {
      return json({ error: "Password must be between 8 and 128 characters." }, 400);
    }

    const ip = request.headers.get("cf-connecting-ip")
      || request.headers.get("x-forwarded-for")?.split(",")[0].trim()
      || "unknown";
    if (!await consumeRateLimit(await sha256(ip))) {
      return json({ error: "Too many account attempts from this connection. Try again in an hour." }, 429);
    }

    const email = username + "@" + PROJECT_EMAIL_DOMAIN;
    const created = await fetch(PROJECT_URL + "/auth/v1/admin/users", {
      method: "POST",
      headers: {
        "apikey": SERVICE_KEY,
        "Authorization": "Bearer " + SERVICE_KEY,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        email,
        password,
        email_confirm: true,
        user_metadata: { username, display_name: username },
      }),
    });

    if (!created.ok) {
      const errorText = await created.text();
      let message = "Could not create that Simple Account.";
      try {
        const parsed = JSON.parse(errorText);
        const detail = String(parsed.msg || parsed.message || parsed.error || "");
        if (/already|exists|duplicate/i.test(detail)) message = "That username is already taken.";
      } catch { /* Keep the safe generic message. */ }
      return json({ error: message }, created.status === 422 || created.status === 409 ? 409 : 400);
    }

    return json({ created: true, username, smail_address: username + "@smail.simple" });
  } catch (error) {
    return json({ error: error instanceof Error ? error.message : "Account creation failed." }, 500);
  }
});
