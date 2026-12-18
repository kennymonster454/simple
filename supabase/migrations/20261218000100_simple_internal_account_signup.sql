-- Internal Simple Accounts use verified Supabase identities; Smail remains an in-app address.
create table if not exists public.simple_account_signup_limits (
  ip_hash text primary key,
  window_started_at timestamptz not null default now(),
  attempt_count integer not null default 0,
  updated_at timestamptz not null default now()
);

alter table public.simple_account_signup_limits enable row level security;
revoke all on table public.simple_account_signup_limits from public, anon, authenticated;
grant all on table public.simple_account_signup_limits to service_role;

create or replace function public.consume_simple_account_signup_limit(p_ip_hash text)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_attempt_count integer;
begin
  insert into public.simple_account_signup_limits as limits
    (ip_hash, window_started_at, attempt_count, updated_at)
  values
    (p_ip_hash, now(), 1, now())
  on conflict (ip_hash) do update
  set
    window_started_at = case
      when limits.window_started_at <= now() - interval '1 hour' then now()
      else limits.window_started_at
    end,
    attempt_count = case
      when limits.window_started_at <= now() - interval '1 hour' then 1
      else limits.attempt_count + 1
    end,
    updated_at = now()
  returning attempt_count into v_attempt_count;

  return v_attempt_count <= 5;
end;
$$;

revoke all on function public.consume_simple_account_signup_limit(text) from public, anon, authenticated;
grant execute on function public.consume_simple_account_signup_limit(text) to service_role;

create or replace function public.create_profile_for_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
declare
  requested_username text;
begin
  requested_username := coalesce(
    new.raw_user_meta_data ->> 'username',
    'user_' || substr(replace(new.id::text, '-', ''), 1, 12)
  );

  if requested_username !~ '^[A-Za-z0-9_]{3,24}$' then
    requested_username := 'user_' || substr(replace(new.id::text, '-', ''), 1, 12);
  end if;

  insert into public.profiles (id, username, smail_address, display_name)
  values (
    new.id,
    lower(requested_username),
    lower(requested_username) || '@smail.simple',
    coalesce(new.raw_user_meta_data ->> 'display_name', lower(requested_username))
  )
  on conflict (id) do nothing;

  return new;
end;
$function$;

revoke all on function public.create_profile_for_new_user() from public, anon, authenticated;
