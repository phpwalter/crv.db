-- V0008: genre descriptions and five show slugs
--
--   genre.description     the paragraph under each genre banner (was sample text in crv.gen);
--                         api.list_genres() now returns it
--   show slugs            the-shadow, the-whistler, x-minus-one, imagination-theatre
--                         (were shadow, whistler, xminus1, imagination-theater)
--
-- Drama has no genre in the database, so its intro isn't added. Historical gets the
-- site's "History" intro. Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

-- ---------------------------------------------------------------------------
-- Genre descriptions
-- ---------------------------------------------------------------------------
alter table crv.genre add column if not exists description text;
comment on column crv.genre.description is 'Introductory paragraph shown under the genre banner and used as the page description.';

update crv.genre g set description = v.description
  from (values
    ('adventure', 'Jungle treks, sea voyages and narrow escapes. Adventure radio sent listeners to places they would never see, carried along by music, sound effects and fast-talking heroes.'),
    ('anthology', 'A new story, a new cast and often a famous guest star every week. Anthology series adapted novels, films and original plays, and gave radio some of its most ambitious drama.'),
    ('children', 'Fairy tales, serials and sing-alongs made for young listeners. These programs filled the after-school hours and Saturday mornings of generations of children.'),
    ('comedy', 'Sitcoms, comedians and the running gags the whole country quoted the next day. Radio comedy built many of the stars who later carried their shows to television.'),
    ('detective', 'Private eyes, police procedurals and gentleman sleuths. Detective radio mixed hard-boiled narration with clues the audience could follow along at home.'),
    ('historical', 'News bulletins, wartime coverage and broadcasts that captured history as it happened. These recordings let you hear events the way listeners first heard them.'),
    ('horror', 'Creaking doors, chilling hosts and stories told in the dark. Horror radio relied on the listener''s imagination, which made every sound more frightening.'),
    ('mystery', 'Strange tales, sinister narrators and twists you never saw coming. Mystery radio kept audiences guessing with stories of crime, fate and the unexplained, told by voices that became legends.'),
    ('science fiction', 'Rockets, robots and worlds of tomorrow. Science fiction radio adapted the best writers of its day and imagined futures that still feel close at hand.'),
    ('soaps', 'Daily serials of love, family and trouble, sponsored by the soap makers that gave the genre its name. Listeners followed these stories for years, and some ran for decades.'),
    ('variety', 'Music, comedy sketches and big-name guests in one show. Variety programs were radio''s biggest stage, often broadcast live before a studio audience.'),
    ('westerns', 'Trail rides, lawmen and the open range. Western radio grew from Saturday serials for children into serious drama for adults.')
  ) as v (canonical_key, description)
 where g.canonical_key = v.canonical_key and g.description is null;

drop function if exists api.list_genres();
create function api.list_genres()
returns table (genre_id bigint, name text, slug text, description text, show_count bigint)
language sql
stable
security definer
set search_path to 'crv', 'public', 'pg_temp'
as $$
    select g.genre_id, g.genre_name, crv.slugify(g.genre_name), g.description,
           count(s.show_id) filter (where s.is_active)
      from crv.genre g
      left join crv.show_genre sg on sg.genre_id = g.genre_id and sg.is_active
      left join crv.show s on s.show_id = sg.show_id
     where g.is_active
     group by g.genre_id, g.genre_name, g.description
     order by g.genre_name;
$$;
alter function api.list_genres() owner to crv_owner;
comment on function api.list_genres() is 'Active genres with URL slug, description and number of active shows.';
revoke all on function api.list_genres() from public;
grant execute on function api.list_genres() to crv_app, crv_owner;

-- ---------------------------------------------------------------------------
-- Show slugs (URLs) to match the art folders
-- ---------------------------------------------------------------------------
update crv.show s set slug = v.new_slug
  from (values
    ('shadow',              'the-shadow'),
    ('whistler',            'the-whistler'),
    ('xminus1',             'x-minus-one'),
    ('imagination-theater', 'imagination-theatre')
  ) as v (old_slug, new_slug)
 where s.slug = v.old_slug
   and not exists (select 1 from crv.show x where x.slug = v.new_slug);

commit;
