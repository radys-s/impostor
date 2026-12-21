# Progress log

## Časová osa

| Datum čas | Okno/branch | Krok |
|---|---|---|
| 2026-10-27 | bidnej / bidnej/black-october | Bezpečnostní update závislostí po „Black October“ |
| 2026-12-21 | tomas/ux-audit-6-10 | UX audit items 6–10 |

## 2026-10-27 — Bezpečnostní update závislostí (Black October)

**Co a proč:** V říjnu 2026 vyšla vlna kritických zranitelností („Black October“): RCE v PHP a Node.js,
otrávený LiteLLM 1.107.0 na PyPI, kompromitované mezilehlé CA eMudhra (řeší certifi 2026.10.19+),
RCE v Next.js. Projekt prošel `npm audit` / OSV auditem a zranitelné závislosti jsou povýšené.

**Změny:** worker: vitest 3 → 5 (kritické RCE v tinypool), wrangler → 4.152, override undici 7.30.1.

**Ověření:** 30/30 testů, typecheck, dry-run i `wrangler dev` OK, npm audit 0.

**Co zůstává:** lokální Node 24.18.0 a PHP 8.5.8 na PC jsou zranitelné — aktualizovat na Node 24.22.1+ a PHP 8.5.12+.

## 2026-12-21 — UX audit, items 6–10

**What and why:** the rest of the November audit's ranked fix list
(`docs/ux-audit-2026-11.md`), one commit per item.

- 6: the round timer runs on a wall-clock deadline, so it stays right while
  the phone sleeps; new opt-in setting "Nechat displej rozsvícený" holds a wake
  lock (wakelock_plus) only while the timer runs.
- 7: Enter in the word dialog saves the word and opens the next one
  (ten words: 20 taps before, 2 now).
- 8: builds without an AI server no longer offer "Přidat" for AI topics.
- 9: minimum text size 13 px, selected chips readable (1.00:1 → primary vs
  surface), event label at 4.5:1; a test fails on any smaller font or a
  contrast regression.
- 10: content capped at 600 px and centred on wide screens.

**Checks:** flutter analyze clean, 70/70 tests; screenshots at 390 px and
1280 px from the release web build in `docs/screenshots/*-after.png`.

**Open:** the wake lock is untested on a real phone (web and widget tests
only); white text on the light Kamarádi and Rodina gradients is still about
1.9:1, a brand decision; time-up is still vibration plus the "Čas!" label.
