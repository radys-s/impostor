// Daily quota in KV. KV is eventually consistent, so counts are approximate
// (a burst from many devices can overshoot a little). That is acceptable for
// a free party game; the app cannot hold a secret anyway.

export interface QuotaStore {
  get(key: string): Promise<string | null>;
  put(
    key: string,
    value: string,
    options?: { expirationTtl?: number },
  ): Promise<void>;
}

export interface Limits {
  perInstall: number;
  /** Per network client (IP). Omitted means no limit. */
  perClient?: number;
  global: number;
}

/** UTC day, e.g. "2026-10-17". */
export const dayOf = (now: Date) => now.toISOString().slice(0, 10);

const TTL = 2 * 24 * 3600;

/** Model calls reserved per accepted request (first try + one retry). */
export const CALLS_PER_REQUEST = 2;

async function read(store: QuotaStore, key: string): Promise<number> {
  const n = Number(await store.get(key));
  return Number.isFinite(n) && n > 0 ? n : 0;
}

export type QuotaResult = "ok" | "install" | "client" | "global";

/**
 * KV key for one network client on one day. The raw IP is not stored, only a
 * SHA-256 of the address and the UTC day. That is pseudonymous, not anonymous
 * (the IPv4 space can be brute-forced), and the key expires with the TTL.
 */
async function clientKey(ip: string, day: string): Promise<string> {
  const bytes = new TextEncoder().encode(`${ip}:${day}`);
  const digest = await crypto.subtle.digest("SHA-256", bytes);
  const hex = Array.from(new Uint8Array(digest), (b) =>
    b.toString(16).padStart(2, "0"),
  ).join("");
  return `c:${day}:${hex}`;
}

/**
 * Checks and reserves one request for [installId] and for the network client
 * [clientIp]. Also reserves both possible model calls in the global counter
 * upfront: KV permits only one write per key per second. Unused retries stay
 * reserved. A refused request writes nothing, so it does not consume the
 * global budget.
 */
export async function reserve(
  store: QuotaStore,
  limits: Limits,
  installId: string,
  now: Date,
  clientIp = "unknown",
): Promise<QuotaResult> {
  const day = dayOf(now);
  const installKey = `i:${day}:${installId.toLowerCase()}`;
  const client = await clientKey(clientIp, day);
  const globalKey = `g:${day}`;
  const perClient = limits.perClient ?? Infinity;
  const [mine, fromClient, all] = await Promise.all([
    read(store, installKey),
    read(store, client),
    read(store, globalKey),
  ]);
  if (mine >= limits.perInstall) return "install";
  if (fromClient >= perClient) return "client";
  if (all + CALLS_PER_REQUEST > limits.global) return "global";
  await Promise.all([
    store.put(installKey, String(mine + 1), { expirationTtl: TTL }),
    store.put(client, String(fromClient + 1), { expirationTtl: TTL }),
    store.put(globalKey, String(all + CALLS_PER_REQUEST), {
      expirationTtl: TTL,
    }),
  ]);
  return "ok";
}

/** The free Workers AI allocation ran out today (set after error 4006). */
export async function markExhausted(
  store: QuotaStore,
  now: Date,
): Promise<void> {
  await store.put(`x:${dayOf(now)}`, "1", { expirationTtl: TTL });
}

export async function isExhausted(
  store: QuotaStore,
  now: Date,
): Promise<boolean> {
  return (await store.get(`x:${dayOf(now)}`)) === "1";
}
