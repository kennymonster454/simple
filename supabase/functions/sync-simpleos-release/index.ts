// Public sync endpoint: imports only the latest official Simple OS GitHub release.
// It accepts no caller-supplied URLs or file bytes. The service-role key stays server-side.
const PROJECT_URL = Deno.env.get("SUPABASE_URL")!;
const SERVICE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
const REPO = "kennymonster454/simple";
const BUCKET = "simple-os-releases";
const MAX_BYTES = 100 * 1024 * 1024;

const json = (value: unknown, status = 200) => new Response(JSON.stringify(value), {
  status,
  headers: { "Content-Type": "application/json", "Cache-Control": "no-store" },
});

async function githubJson(path: string) {
  const response = await fetch("https://api.github.com" + path, {
    headers: { "Accept": "application/vnd.github+json", "User-Agent": "SimpleOS-Release-Sync" },
  });
  if (!response.ok) throw new Error("GitHub release lookup failed: HTTP " + response.status);
  return await response.json();
}

async function readAsset(url: string): Promise<Uint8Array> {
  const response = await fetch(url, { headers: { "User-Agent": "SimpleOS-Release-Sync" } });
  if (!response.ok) throw new Error("Could not download the official OS release asset: HTTP " + response.status);
  const bytes = new Uint8Array(await response.arrayBuffer());
  if (bytes.byteLength === 0 || bytes.byteLength > MAX_BYTES) throw new Error("OS release asset size is invalid.");
  return bytes;
}

async function supabaseRequest(path: string, method: string, body?: unknown, contentType = "application/json") {
  const headers: Record<string, string> = {
    "apikey": SERVICE_KEY,
    "Authorization": "Bearer " + SERVICE_KEY,
    "Content-Type": contentType,
    "Prefer": "resolution=merge-duplicates,return=representation",
  };
  if (contentType === "application/zip") headers["x-upsert"] = "true";
  const response = await fetch(PROJECT_URL + path, {
    method,
    headers,
    body: body === undefined ? undefined : contentType === "application/zip" ? body as BodyInit : JSON.stringify(body),
  });
  const text = await response.text();
  if (!response.ok) throw new Error("Supabase publish failed: HTTP " + response.status + " " + text.slice(0, 500));
  return text ? JSON.parse(text) : null;
}

Deno.serve(async (request: Request) => {
  if (request.method !== "GET" && request.method !== "POST") return json({ error: "Method not allowed" }, 405);
  try {
    if (!PROJECT_URL || !SERVICE_KEY) throw new Error("Supabase server environment is not configured.");

    const releases = await githubJson("/repos/" + REPO + "/releases?per_page=30");
    const release = (releases as any[]).find((item) =>
      !item.draft && !item.prerelease && typeof item.tag_name === "string" && item.tag_name.startsWith("simple-os-v")
    );
    if (!release) return json({ published: false, message: "No official Simple OS ZIP release exists yet." });

    const assets = release.assets as any[];
    const manifestAsset = assets.find((asset) => asset.name === "manifest.json");
    const checksumAsset = assets.find((asset) => asset.name.endsWith(".sha256") && asset.name.startsWith("SimpleOS-"));
    const zipAsset = assets.find((asset) => asset.name.endsWith(".zip") && asset.name.startsWith("SimpleOS-"));
    if (!manifestAsset || !checksumAsset || !zipAsset) throw new Error("Official OS release is missing its manifest, checksum, or ZIP.");

    const manifest = JSON.parse(new TextDecoder().decode(await readAsset(manifestAsset.browser_download_url)));
    if (manifest.format !== "SIMPLE_OS_PACKAGE" || !manifest.version || !Number.isInteger(manifest.version_code) || manifest.version_code < 1) {
      throw new Error("Official OS package manifest is invalid.");
    }
    if (release.tag_name !== "simple-os-v" + manifest.version) throw new Error("OS release tag does not match the manifest version.");
    const expectedFile = "SimpleOS-" + manifest.version + ".zip";
    if (zipAsset.name !== expectedFile) throw new Error("OS ZIP filename does not match the manifest version.");

    const checksumText = new TextDecoder().decode(await readAsset(checksumAsset.browser_download_url)).trim();
    const expectedHash = checksumText.split(/\s+/)[0].toLowerCase();
    if (!/^[a-f0-9]{64}$/.test(expectedHash)) throw new Error("OS ZIP checksum file is invalid.");

    const zipBytes = await readAsset(zipAsset.browser_download_url);
    const digest = await crypto.subtle.digest("SHA-256", zipBytes);
    const actualHash = Array.from(new Uint8Array(digest)).map((b) => b.toString(16).padStart(2, "0")).join("");
    if (actualHash !== expectedHash) throw new Error("Official OS ZIP checksum did not match.");

    const existing = await fetch(PROJECT_URL + "/rest/v1/simple_os_releases?select=version,sha256&version=eq." +
      encodeURIComponent(manifest.version) + "&limit=1", {
        headers: { "apikey": SERVICE_KEY, "Authorization": "Bearer " + SERVICE_KEY },
      });
    if (!existing.ok) throw new Error("Could not check existing OS release records.");
    const oldRows = await existing.json();
    if (oldRows.length && oldRows[0].sha256 === actualHash) {
      return json({ published: true, unchanged: true, version: manifest.version, version_code: manifest.version_code });
    }

    const packagePath = "releases/" + manifest.version + "/" + expectedFile;
    await supabaseRequest("/storage/v1/object/" + BUCKET + "/" + packagePath.split("/").map(encodeURIComponent).join("/"),
      "POST", zipBytes, "application/zip");

    const row = {
      version: manifest.version,
      version_code: manifest.version_code,
      package_path: packagePath,
      sha256: actualHash,
      package_size: zipBytes.byteLength,
      min_app_version_code: Number(manifest.min_app_version_code || 221),
      release_notes: String(release.body || manifest.description || "Simple OS update"),
      published: true,
    };
    await supabaseRequest("/rest/v1/simple_os_releases?on_conflict=version", "POST", row);
    return json({ published: true, version: manifest.version, version_code: manifest.version_code, package_path: packagePath, sha256: actualHash });
  } catch (error) {
    return json({ error: error instanceof Error ? error.message : "Simple OS release sync failed." }, 500);
  }
});
