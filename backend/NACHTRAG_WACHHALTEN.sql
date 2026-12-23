-- ============================================================================
-- KEILHOF — Supabase wachhalten (kostenloser Tarif)
-- Supabase pausiert kostenlose Projekte nach etwa einer Woche ohne Nutzung.
-- Der GitHub-Auftrag "Supabase wachhalten" ruft deshalb täglich diese Funktion auf:
-- sie schreibt nur einen Zeitstempel in eine eigene, kleine Tabelle (eine Zeile).
-- Sonst kann die Funktion nichts: keine Eingaben, kein Zugriff auf andere Daten.
-- Einmal im Supabase SQL Editor ausführen; darf auch mehrfach laufen.
-- ============================================================================
create table if not exists public.wachhalten (
  id int primary key default 1 check (id = 1),
  zuletzt timestamptz not null default now(),
  anzahl bigint not null default 0
);
-- Kein direkter Zugriff von außen (keine Regeln = niemand darf direkt lesen/schreiben)
alter table public.wachhalten enable row level security;

create or replace function public.wachhalten()
returns timestamptz
language sql
security definer
set search_path = public
as $$
  insert into public.wachhalten (id, zuletzt, anzahl) values (1, now(), 1)
  on conflict (id) do update set zuletzt = now(), anzahl = public.wachhalten.anzahl + 1
  returning zuletzt;
$$;

revoke all on function public.wachhalten() from public;
grant execute on function public.wachhalten() to anon, authenticated;

notify pgrst, 'reload schema';

select 'Wachhalten eingerichtet, letzter Aufruf: ' || public.wachhalten() as ergebnis;
