-- V0004: public API access by key
--
--   crv_api                 login role for the API server (member of crv_app: EXECUTE on api.* only).
--                           Created WITHOUT a password; set one outside version control:
--                             ALTER ROLE crv_api PASSWORD '...';
--   crv.api_key             keys (only a SHA-256 hash is stored), scopes, origins, limits
--   crv.api_key_usage       one row per key: current minute/day counters (updated in place)
--   crv.api_key_daily       requests per key per day (history)
--   crv.api_signup          self-service requests waiting for e-mail verification
--
--   api.use_key()           check a key for a scope and count the request (rate limits)
--   api.request_key()       self-service: record a sign-up, token sent by e-mail
--   api.verify_signup()     self-service: confirm the e-mail, issue a read key
--   api.issue_key() / api.revoke_key() / api.list_keys()   key administration
--   api.list_genres(), api.list_shows() (now with genre), api.show_detail_by_slug()
--
-- Errors meant for API callers use SQLSTATE CV400 / CV404 / CV409 / CV429; the API
-- server turns them into the matching HTTP status with the message.
--
-- Safe to run more than once.

begin;

-- ---------------------------------------------------------------------------
-- Roles and users
-- ---------------------------------------------------------------------------
do $$
begin
    if not exists (select 1 from pg_roles where rolname = 'crv_api') then
        create role crv_api login;
    end if;
end
$$;
grant crv_app to crv_api;
comment on role crv_api is 'Login for the crv.api server. Inherits crv_app: EXECUTE on api.* functions only.';

-- Anonymous API actions (sign-ups) are recorded as this user.
insert into crv.app_user (username, display_name, notes)
select 'api', 'API (anonymous requests)', 'Records self-service sign-ups and other actions with no logged-in user.'
 where not exists (select 1 from crv.app_user where username = 'api');

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------
create table if not exists crv.api_key (
    key_id           bigint generated always as identity primary key,
    key_prefix       text not null unique check (key_prefix ~ '^crv_[0-9a-zA-Z]{8}$'),
    key_hash         text not null unique check (key_hash ~ '^[0-9a-f]{64}$'),
    name             text not null check (btrim(name) <> ''),
    contact_email    text,
    user_id          integer references crv.app_user (user_id),
    scopes           text[] not null default '{read}'
                     check (cardinality(scopes) > 0 and scopes <@ array['read', 'audio', 'write', 'build']),
    allowed_origins  text[],
    per_minute       integer not null default 60   check (per_minute > 0),
    per_day          integer not null default 5000 check (per_day > 0),
    expires_at       timestamptz,
    notes            text,
    constraint api_key_write_needs_user check (not ('write' = any (scopes)) or user_id is not null)
);
comment on table crv.api_key is 'API keys. Only the SHA-256 of the key is stored; key_prefix identifies it in lists and logs.';
alter table crv.api_key owner to crv_owner;
call crv.standardize_table('api_key');

create table if not exists crv.api_key_usage (
    key_id          bigint primary key references crv.api_key (key_id),
    minute_start    timestamptz not null,
    minute_count    integer not null default 0,
    day_start       date not null,
    day_count       integer not null default 0,
    total_requests  bigint not null default 0,
    last_used_at    timestamptz
);
comment on table crv.api_key_usage is 'Current rate-limit counters, one row per key, updated in place by api.use_key.';
alter table crv.api_key_usage owner to crv_owner;
call crv.standardize_table('api_key_usage');

create table if not exists crv.api_key_daily (
    key_id    bigint not null references crv.api_key (key_id),
    day       date not null,
    requests  integer not null,
    primary key (key_id, day)
);
comment on table crv.api_key_daily is 'Requests per key per day (UTC), written when a key''s day rolls over.';
alter table crv.api_key_daily owner to crv_owner;
call crv.standardize_table('api_key_daily');

create table if not exists crv.api_signup (
    signup_id     bigint generated always as identity primary key,
    email         text not null check (email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
    name          text not null check (btrim(name) <> ''),
    purpose       text,
    token_hash    text not null unique check (token_hash ~ '^[0-9a-f]{64}$'),
    requested_ip  text,
    expires_at    timestamptz not null,
    verified_at   timestamptz,
    key_id        bigint references crv.api_key (key_id),
    notes         text
);
comment on table crv.api_signup is 'Self-service key requests. The e-mailed token is stored only as SHA-256.';
alter table crv.api_signup owner to crv_owner;
call crv.standardize_table('api_signup');
create index if not exists api_signup_email on crv.api_signup (lower(email), created_at);

-- ---------------------------------------------------------------------------
-- Internal: act as the "api" user when no one is logged in
-- ---------------------------------------------------------------------------
create or replace function crv.act_as_api_user()
returns integer
language plpgsql
as $$
declare v integer;
begin
    if crv.current_user_id() <> 1 then
        return crv.current_user_id();
    end if;
    select user_id into v from crv.app_user where username = 'api' and is_active;
    perform set_config('crv.user_id', v::text, true);
    return v;
end
$$;
alter function crv.act_as_api_user() owner to crv_owner;
comment on function crv.act_as_api_user() is
  'Sets crv.user_id to the "api" app user for this transaction unless a user is already set; returns the user id.';

-- ---------------------------------------------------------------------------
-- api.use_key: every keyed request
-- ---------------------------------------------------------------------------
create or replace function api.use_key(p_key_hash text, p_scope text, p_origin text default null)
returns table (allowed boolean, status integer, reason text, key_id bigint, key_prefix text,
               user_id integer, scopes text[], limit_minute integer, remaining_minute integer,
               limit_day integer, remaining_day integer, reset_at timestamptz)
language plpgsql
security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
declare
    k      crv.api_key%rowtype;
    u      crv.api_key_usage%rowtype;
    v_min  timestamptz := date_trunc('minute', now());
    v_day  date := (now() at time zone 'UTC')::date;
begin
    select * into k from crv.api_key a where a.key_hash = lower(p_key_hash);
    if not found or not k.is_active then
        return query select false, 401, 'invalid API key', null::bigint, null::text, null::integer, null::text[],
                            null::integer, null::integer, null::integer, null::integer, null::timestamptz;
        return;
    end if;
    if k.expires_at is not null and k.expires_at <= now() then
        return query select false, 401, 'API key expired', k.key_id, k.key_prefix, k.user_id, k.scopes,
                            null::integer, null::integer, null::integer, null::integer, null::timestamptz;
        return;
    end if;
    if not (p_scope = any (k.scopes)) then
        return query select false, 403, format('API key does not allow "%s"', p_scope), k.key_id, k.key_prefix,
                            k.user_id, k.scopes, null::integer, null::integer, null::integer, null::integer, null::timestamptz;
        return;
    end if;
    if k.allowed_origins is not null and p_origin is not null and not (p_origin = any (k.allowed_origins)) then
        return query select false, 403, format('API key is not allowed from %s', p_origin), k.key_id, k.key_prefix,
                            k.user_id, k.scopes, null::integer, null::integer, null::integer, null::integer, null::timestamptz;
        return;
    end if;

    insert into crv.api_key_usage (key_id, minute_start, minute_count, day_start, day_count)
    values (k.key_id, v_min, 0, v_day, 0)
    on conflict on constraint api_key_usage_pkey do nothing;
    select * into u from crv.api_key_usage x where x.key_id = k.key_id for update;

    if u.day_start <> v_day then
        if u.day_count > 0 then
            insert into crv.api_key_daily (key_id, day, requests) values (k.key_id, u.day_start, u.day_count)
            on conflict on constraint api_key_daily_pkey do update set requests = excluded.requests;
        end if;
        u.day_start := v_day; u.day_count := 0;
    end if;
    if u.minute_start <> v_min then
        u.minute_start := v_min; u.minute_count := 0;
    end if;

    if u.minute_count >= k.per_minute or u.day_count >= k.per_day then
        update crv.api_key_usage x set minute_start = u.minute_start, minute_count = u.minute_count,
               day_start = u.day_start, day_count = u.day_count
         where x.key_id = k.key_id;
        return query select false, 429,
               case when u.minute_count >= k.per_minute then 'rate limit reached (per minute)'
                    else 'rate limit reached (per day)' end,
               k.key_id, k.key_prefix, k.user_id, k.scopes,
               k.per_minute, greatest(k.per_minute - u.minute_count, 0),
               k.per_day, greatest(k.per_day - u.day_count, 0),
               case when u.minute_count >= k.per_minute then v_min + interval '1 minute'
                    else ((v_day + 1)::timestamp at time zone 'UTC') end;
        return;
    end if;

    update crv.api_key_usage x
       set minute_start = u.minute_start, minute_count = u.minute_count + 1,
           day_start = u.day_start, day_count = u.day_count + 1,
           total_requests = x.total_requests + 1, last_used_at = now()
     where x.key_id = k.key_id;

    return query select true, 200, 'ok', k.key_id, k.key_prefix, k.user_id, k.scopes,
                        k.per_minute, k.per_minute - u.minute_count - 1,
                        k.per_day, k.per_day - u.day_count - 1,
                        v_min + interval '1 minute';
end
$$;
alter function api.use_key(text, text, text) owner to crv_owner;

-- ---------------------------------------------------------------------------
-- Self-service sign-up
-- ---------------------------------------------------------------------------
create or replace function api.request_key(p_email text, p_name text, p_purpose text, p_token_hash text,
                                           p_ip text default null, p_valid_hours integer default 24)
returns table (signup_id bigint, expires_at timestamptz)
language plpgsql
security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
declare
    v_email text := lower(btrim(p_email));
begin
    if v_email is null or v_email !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' then
        raise exception 'a valid e-mail address is required' using errcode = 'CV400';
    end if;
    if nullif(btrim(p_name), '') is null then
        raise exception 'name is required' using errcode = 'CV400';
    end if;
    if (select count(*) from crv.api_signup s
         where lower(s.email) = v_email and s.created_at > now() - interval '24 hours') >= 3 then
        raise exception 'too many key requests for this e-mail address; try again tomorrow' using errcode = 'CV429';
    end if;
    if p_ip is not null and (select count(*) from crv.api_signup s
         where s.requested_ip = p_ip and s.created_at > now() - interval '24 hours') >= 10 then
        raise exception 'too many key requests from this address; try again tomorrow' using errcode = 'CV429';
    end if;

    perform crv.act_as_api_user();
    return query
    insert into crv.api_signup (email, name, purpose, token_hash, requested_ip, expires_at)
    values (v_email, btrim(p_name), nullif(btrim(p_purpose), ''), lower(p_token_hash), p_ip,
            now() + make_interval(hours => p_valid_hours))
    returning api_signup.signup_id, api_signup.expires_at;
end
$$;
alter function api.request_key(text, text, text, text, text, integer) owner to crv_owner;

create or replace function api.verify_signup(p_token_hash text, p_key_prefix text, p_key_hash text)
returns table (key_id bigint, key_prefix text, name text, email text, scopes text[], per_minute integer, per_day integer)
language plpgsql
security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
declare
    s     crv.api_signup%rowtype;
    v_id  bigint;
begin
    select * into s from crv.api_signup x where x.token_hash = lower(p_token_hash) for update;
    if not found or not s.is_active or s.verified_at is not null or s.expires_at <= now() then
        raise exception 'this link is invalid, already used or expired; request a new key' using errcode = 'CV404';
    end if;
    if (select count(*) from crv.api_key k where lower(k.contact_email) = lower(s.email) and k.is_active
          and k.user_id is null) >= 3 then
        raise exception 'this e-mail address already has 3 active keys' using errcode = 'CV409';
    end if;

    perform crv.act_as_api_user();
    insert into crv.api_key (key_prefix, key_hash, name, contact_email, scopes, notes)
    values (p_key_prefix, lower(p_key_hash), s.name, s.email, '{read}',
            concat_ws(' ', 'Self-service key.', 'Purpose: ' || s.purpose))
    returning api_key.key_id into v_id;
    update crv.api_signup x set verified_at = now(), key_id = v_id where x.signup_id = s.signup_id;

    return query select k.key_id, k.key_prefix, k.name, k.contact_email, k.scopes, k.per_minute, k.per_day
                   from crv.api_key k where k.key_id = v_id;
end
$$;
alter function api.verify_signup(text, text, text) owner to crv_owner;

-- ---------------------------------------------------------------------------
-- Key administration (needs a logged-in user)
-- ---------------------------------------------------------------------------
create or replace function api.issue_key(p_name text, p_key_prefix text, p_key_hash text,
                                         p_scopes text[] default '{read}', p_contact_email text default null,
                                         p_user_id integer default null, p_allowed_origins text[] default null,
                                         p_per_minute integer default 60, p_per_day integer default 5000,
                                         p_expires_at timestamptz default null, p_notes text default null)
returns bigint
language plpgsql
security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
declare v_id bigint;
begin
    perform crv.require_user();
    insert into crv.api_key (key_prefix, key_hash, name, contact_email, user_id, scopes, allowed_origins,
                             per_minute, per_day, expires_at, notes)
    values (p_key_prefix, lower(p_key_hash), btrim(p_name), nullif(btrim(p_contact_email), ''), p_user_id,
            p_scopes, p_allowed_origins, p_per_minute, p_per_day, p_expires_at, nullif(btrim(p_notes), ''))
    returning key_id into v_id;
    return v_id;
end
$$;
alter function api.issue_key(text, text, text, text[], text, integer, text[], integer, integer, timestamptz, text)
    owner to crv_owner;

create or replace function api.revoke_key(p_key_prefix text)
returns boolean
language plpgsql
security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
declare v_n integer;
begin
    perform crv.require_user();
    update crv.api_key set is_active = false where key_prefix = p_key_prefix and is_active;
    get diagnostics v_n = row_count;
    return v_n > 0;
end
$$;
alter function api.revoke_key(text) owner to crv_owner;

create or replace function api.list_keys()
returns table (key_id bigint, key_prefix text, name text, contact_email text, username text, scopes text[],
               allowed_origins text[], per_minute integer, per_day integer, expires_at timestamptz,
               is_active boolean, created_at timestamptz, last_used_at timestamptz,
               requests_today integer, requests_total bigint)
language sql
stable
security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
    select k.key_id, k.key_prefix, k.name, k.contact_email, u.username, k.scopes, k.allowed_origins,
           k.per_minute, k.per_day, k.expires_at, k.is_active, k.created_at, g.last_used_at,
           case when g.day_start = (now() at time zone 'UTC')::date then g.day_count else 0 end,
           coalesce(g.total_requests, 0)
      from crv.api_key k
      left join crv.app_user u on u.user_id = k.user_id
      left join crv.api_key_usage g on g.key_id = k.key_id
     order by k.is_active desc, k.created_at;
$$;
alter function api.list_keys() owner to crv_owner;

-- ---------------------------------------------------------------------------
-- Reads the generator needs
-- ---------------------------------------------------------------------------
create or replace function api.list_genres()
returns table (genre_id bigint, name text, slug text, show_count bigint)
language sql
stable
security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
    select g.genre_id, g.genre_name, crv.slugify(g.genre_name),
           count(s.show_id) filter (where s.is_active)
      from crv.genre g
      left join crv.show_genre sg on sg.genre_id = g.genre_id and sg.is_active
      left join crv.show s on s.show_id = sg.show_id
     where g.is_active
     group by g.genre_id, g.genre_name
     order by g.genre_name;
$$;
alter function api.list_genres() owner to crv_owner;

drop function if exists api.list_shows();
create function api.list_shows()
returns table (show_id bigint, title text, sort_title text, slug text, format text,
               genre_name text, genre_slug text, description text,
               first_aired date, first_aired_precision text, last_aired date, last_aired_precision text,
               episodes_produced integer, episodes_logged bigint, episodes_on_hand bigint)
language sql
stable
security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
    select s.show_id, s.title, s.sort_title, s.slug, f.format_name,
           g.genre_name, nullif(crv.slugify(g.genre_name), ''), s.description,
           s.first_aired, s.first_aired_precision, s.last_aired, s.last_aired_precision,
           s.episodes_produced, c.episodes_logged, c.episodes_on_hand
      from crv.show s
      join crv.show_format f on f.format_id = s.format_id
      left join lateral (select g.genre_name
                           from crv.show_genre sg join crv.genre g on g.genre_id = sg.genre_id and g.is_active
                          where sg.show_id = s.show_id and sg.is_active
                          order by g.genre_name limit 1) g on true
      left join crv.show_completeness_v c on c.show_id = s.show_id
     where s.is_active
     order by s.sort_title;
$$;
alter function api.list_shows() owner to crv_owner;

create or replace function api.show_detail_by_slug(p_slug text)
returns jsonb
language sql
stable
security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
    select crv.show_detail_by_id((select s.show_id from crv.show s where s.slug = p_slug and s.is_active));
$$;
alter function api.show_detail_by_slug(text) owner to crv_owner;

-- ---------------------------------------------------------------------------
-- Comments
-- ---------------------------------------------------------------------------
comment on function api.use_key(text, text, text) is
  'Checks an API key (by SHA-256) for a scope and origin and counts the request against its per-minute and per-day limits. Returns allowed, HTTP status, reason, limits and remaining.';
comment on function api.request_key(text, text, text, text, text, integer) is
  'Self-service: records a key request with the hash of the e-mailed token (24h). Limits: 3 per e-mail, 10 per IP per day.';
comment on function api.verify_signup(text, text, text) is
  'Self-service: confirms an e-mailed token and issues a read-only key (at most 3 active per e-mail). Returns the key details.';
comment on function api.issue_key(text, text, text, text[], text, integer, text[], integer, integer, timestamptz, text) is
  'Admin: issues a key with scopes (read, audio, write, build), origins, limits and expiry. Write keys need a user. Requires a user.';
comment on function api.revoke_key(text) is
  'Admin: deactivates a key by its prefix. Requires a user.';
comment on function api.list_keys() is
  'Admin: every key with owner, scopes, limits and usage (today, total, last used).';
comment on function api.list_genres() is
  'Active genres with URL slug and number of active shows.';
comment on function api.list_shows() is
  'Every active show, by sort title: format, genre (name and slug), description, first/last aired, episodes produced, logged and on hand.';
comment on function api.show_detail_by_slug(text) is
  'Full show record as JSON by exact slug (null if none). Wraps crv.show_detail_by_id.';

-- ---------------------------------------------------------------------------
-- Grants
-- ---------------------------------------------------------------------------
revoke all on function api.use_key(text, text, text) from public;
revoke all on function api.request_key(text, text, text, text, text, integer) from public;
revoke all on function api.verify_signup(text, text, text) from public;
revoke all on function api.issue_key(text, text, text, text[], text, integer, text[], integer, integer, timestamptz, text) from public;
revoke all on function api.revoke_key(text) from public;
revoke all on function api.list_keys() from public;
revoke all on function api.list_genres() from public;
revoke all on function api.list_shows() from public;
revoke all on function api.show_detail_by_slug(text) from public;
revoke all on function crv.act_as_api_user() from public;

grant execute on function api.use_key(text, text, text) to crv_app, crv_owner;
grant execute on function api.request_key(text, text, text, text, text, integer) to crv_app, crv_owner;
grant execute on function api.verify_signup(text, text, text) to crv_app, crv_owner;
grant execute on function api.issue_key(text, text, text, text[], text, integer, text[], integer, integer, timestamptz, text) to crv_app, crv_owner;
grant execute on function api.revoke_key(text) to crv_app, crv_owner;
grant execute on function api.list_keys() to crv_app, crv_owner;
grant execute on function api.list_genres() to crv_app, crv_owner;
grant execute on function api.list_shows() to crv_app, crv_owner;
grant execute on function api.show_detail_by_slug(text) to crv_app, crv_owner;

commit;
