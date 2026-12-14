-- V0006: genres for the 23 shows that had none
--
-- 21 follow the genre folder their art is filed under in crv.assets;
-- CBS Radio Mystery Theater and Family Theater are Anthology.
-- Each show has one genre. A previously deactivated link is reactivated
-- rather than duplicated. Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

create temp table v0006 (slug text primary key, genre_key text not null) on commit drop;
insert into v0006 (slug, genre_key) values
    -- Anthology
    ('academy-award-theater',               'anthology'),
    ('arch-obolers-plays',                  'anthology'),
    ('big-story',                           'anthology'),
    ('campbell-playhouse',                  'anthology'),
    ('cavalcade-of-america',                'anthology'),
    ('cbs-radio-mystery-theater',           'anthology'),
    ('cbs-radio-workshop',                  'anthology'),
    ('columbia',                            'anthology'),
    ('dr-christian',                        'anthology'),
    ('family-theater',                      'anthology'),
    ('first-nighter',                       'anthology'),
    ('imagination-theater',                 'anthology'),
    ('lux',                                 'anthology'),
    ('mercury-theatre',                     'anthology'),
    ('screen-directors-playhouse',          'anthology'),
    ('dr-kildare',                          'anthology'),
    ('theater-five',                        'anthology'),
    -- Adventure
    ('adventures-by-morse',                 'adventure'),
    ('escape',                              'adventure'),
    ('general-mills-radio-adventure-theater', 'adventure'),
    ('i-love-adventure',                    'adventure'),
    -- Mystery
    ('five-minute-mysteries',               'mystery'),
    -- Variety
    ('philco-radio-time',                   'variety');

-- Every slug and genre must exist, or nothing changes.
do $$
declare v_missing text;
begin
    select string_agg(v.slug, ', ') into v_missing
      from v0006 v
     where not exists (select 1 from crv.show s where s.slug = v.slug and s.is_active)
        or not exists (select 1 from crv.genre g where g.canonical_key = v.genre_key and g.is_active);
    if v_missing is not null then
        raise exception 'V0006: unknown show or genre for %', v_missing;
    end if;
end
$$;

update crv.show_genre sg set is_active = true
  from v0006 v
  join crv.show s on s.slug = v.slug
  join crv.genre g on g.canonical_key = v.genre_key
 where sg.show_id = s.show_id and sg.genre_id = g.genre_id and not sg.is_active
   and not exists (select 1 from crv.show_genre x where x.show_id = s.show_id and x.is_active);

insert into crv.show_genre (show_id, genre_id)
select s.show_id, g.genre_id
  from v0006 v
  join crv.show s on s.slug = v.slug
  join crv.genre g on g.canonical_key = v.genre_key
 where not exists (select 1 from crv.show_genre x where x.show_id = s.show_id and x.is_active)
   and not exists (select 1 from crv.show_genre x where x.show_id = s.show_id and x.genre_id = g.genre_id);

commit;
