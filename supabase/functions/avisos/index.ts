// Avisos do S3DEX no Discord: camp novo, 24h antes e 1h antes.
// Chamada pelo pg_cron (private.avisos_ping) só quando tem algo pra avisar.
// O webhook fica no secret DISCORD_WEBHOOK_URL; sem ele a função não faz nada.
import { createClient } from "npm:@supabase/supabase-js@2.119.1";

const SITE = "https://mxrlind.github.io/s3dex-g4ming/";
const H = 36e5;
const json = (o: unknown, status = 200) =>
  new Response(JSON.stringify(o), { status, headers: { "Content-Type": "application/json" } });
const cut = (s: unknown, n: number) => {
  const t = String(s ?? "").trim();
  return t.length > n ? t.slice(0, n - 1) + "…" : t;
};

type Camp = { id: string; created_at: string; data: Record<string, unknown> };

async function send(hook: string, c: Camp, kind: string, confirmados: number) {
  const d = c.data;
  const w = Math.floor(Number(d.when) / 1000);
  const head = kind === "novo" ? "🏆 Campeonato novo marcado!" : kind === "24h" ? "⏰ É amanhã!" : "🔥 Começa em 1 hora!";
  const vagas = Number(d.vagas) > 0 ? `${confirmados}/${Number(d.vagas)}` : String(confirmados);
  const fields = [
    { name: "Quando", value: `<t:${w}:F> (<t:${w}:R>)` },
    d.game ? { name: "Jogo", value: cut(d.game, 100), inline: true } : null,
    d.format ? { name: "Formato", value: cut(d.format, 200), inline: true } : null,
    d.place ? { name: "Onde", value: cut(d.place, 200), inline: true } : null,
    d.prize ? { name: "Prêmio", value: cut(d.prize, 200), inline: true } : null,
    { name: "Confirmados", value: vagas, inline: true },
  ].filter(Boolean);
  const url = `${SITE}#c-${encodeURIComponent(c.id)}`;
  const res = await fetch(hook + (hook.includes("?") ? "&" : "?") + "wait=true", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      username: "S3DEX G4MING",
      avatar_url: SITE + "logo.png",
      content: `${head} Confirma presença no site: ${url}`,
      allowed_mentions: { parse: [] },
      embeds: [{
        title: cut(d.name, 250),
        url,
        color: 0xffd400,
        description: d.desc ? cut(d.desc, 600) : undefined,
        fields,
        footer: { text: "S3DEX G4MING · toca em Vou jogar no site" },
      }],
    }),
  });
  return res.ok;
}

Deno.serve(async () => {
  const hook = Deno.env.get("DISCORD_WEBHOOK_URL") ?? "";
  if (!/^https:\/\/(?:canary\.|ptb\.)?discord(?:app)?\.com\/api\/webhooks\/\d+\/[\w-]+/.test(hook)) {
    return json({ skip: "sem_webhook" });
  }
  const db = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const now = Date.now();
  const [{ data: camps }, { data: sent }] = await Promise.all([
    db.from("docs").select("id,created_at,data").eq("collection", "camps"),
    db.from("avisos_enviados").select("camp_id,kind"),
  ]);
  const has = new Set((sent ?? []).map((r) => `${r.camp_id}|${r.kind}`));
  const out: unknown[] = [];

  for (const c of (camps ?? []) as Camp[]) {
    const d = c.data ?? {};
    const w = Number(d.when);
    if (!Number.isFinite(w) || w <= now || String(d.champ ?? "").trim()) continue;
    const left = w - now;
    const created = new Date(c.created_at).getTime();
    let kind = "";
    if (!has.has(`${c.id}|novo`) && now - created < 24 * H) kind = "novo";
    else if (left <= H && !has.has(`${c.id}|1h`)) kind = "1h";
    else if (left <= 24 * H && left > 23 * H && !has.has(`${c.id}|24h`)) kind = "24h";
    if (!kind) continue;

    // Marca antes de mandar: se duas execuções se cruzarem, só uma consegue a linha.
    const marks = [kind];
    if (kind === "novo") { if (left <= 24 * H) marks.push("24h"); if (left <= H) marks.push("1h"); }
    if (kind === "1h") marks.push("24h");
    const rows = marks.filter((k) => !has.has(`${c.id}|${k}`)).map((k) => ({ camp_id: c.id, kind: k }));
    const { data: ins, error } = await db.from("avisos_enviados")
      .upsert(rows, { onConflict: "camp_id,kind", ignoreDuplicates: true }).select("kind");
    if (error || !(ins ?? []).some((r) => r.kind === kind)) continue;

    const { count } = await db.from("docs").select("id", { count: "exact", head: true })
      .eq("collection", "rsvp").eq("data->>camp", c.id);
    let ok = false;
    try { ok = await send(hook, c, kind, count ?? 0); } catch { ok = false; }
    if (!ok) {
      await db.from("avisos_enviados").delete().eq("camp_id", c.id).in("kind", (ins ?? []).map((r) => r.kind));
    }
    out.push({ camp: c.id, kind, ok });
  }
  return json({ out });
});
