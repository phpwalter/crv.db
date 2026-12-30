-- V0131: Walter's last three episode counts (2026-12-28)
--
-- The Mel Blanc Show 43 (Digital Deli, OTRR), The Goon Show 250 (238 plus 12 specials, Wikipedia),
-- Command Performance 433 (419 programs plus 14 specials, Haendiges), which corrects the 423 loaded by V0130.
-- Safe to run more than once.
-- Already on the live database, applied there as V0112 before other files in main took that number.
-- The notes it stores still say V0112, to match the live rows.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

create temp table _e (slug text, was int, now int) on commit drop;
insert into _e values ('mel-blanc-show', null, 43), ('goon-show', null, 250), ('command-performance', 423, 433);

update crv.show s set episodes_produced = e.now from _e e where s.slug = e.slug and s.episodes_produced is not distinct from e.was;

create temp table _c (slug text, title text, url text, locator text, confidence text) on commit drop;
insert into _c values
('mel-blanc-show', 'Digital Deli Too: The Mel Blanc Show', 'http://web.archive.org/web/20120714075152id_/http://www.digitaldeliftp.com/DigitalDeliToo/dd2jb-Mel-Blanc-Show.html', null, 'confirmed'),
('mel-blanc-show', 'otrr.org: The Mel Blanc Show', 'https://www.otrr.org/FILES/Synopsis_txt/M_Series/Mel_Blanc_Show_The.txt', null, 'confirmed'),
('goon-show', 'en.wikipedia.org: The Goon Show', 'https://en.wikipedia.org/wiki/The_Goon_Show', null, 'probable'),
('command-performance', 'Haendiges', null, 'otrsite.com/logs/logc1022.htm', 'probable');

insert into crv.reference_source (source_type_id, title, url, accessed_on)
select (select source_type_id from crv.reference_source_type where type_name = 'Website'), c.title, c.url, date '2026-12-27'
  from _c c where c.url is not null and not exists (select 1 from crv.reference_source r where r.url = c.url and r.is_active);

insert into crv.citation (source_id, table_name, record_id, column_name, locator, confidence, notes)
select r.source_id, 'show', s.show_id::text, 'episodes_produced', c.locator, c.confidence, 'Chosen by Walter, V0112'
  from _c c join crv.show s on s.slug = c.slug
  join lateral (select min(source_id) source_id from crv.reference_source r
                 where r.is_active and (r.url = c.url or (c.url is null and r.title = c.title))) r on true
on conflict do nothing;

do $$ begin
  if (select count(*) from _e e join crv.show s on s.slug = e.slug and s.episodes_produced = e.now) <> 3
     or exists (select 1 from _c c join crv.show s on s.slug = c.slug where not exists
         (select 1 from crv.citation t where t.table_name = 'show' and t.record_id = s.show_id::text and t.column_name = 'episodes_produced' and t.is_active))
  then raise exception 'episode counts not loaded'; end if;
end $$;

commit;
