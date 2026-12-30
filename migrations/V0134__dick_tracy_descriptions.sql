-- V0134: descriptions for Tania and Vitamin Flintheart on Dick Tracy (Walter, 2026-12-28: Tania has no background)
--
-- Tania: no source found says who the character was in the story. The Beatrice Pons biography on the Car 54
-- tribute site gives the voice; it and Wikipedia (citing Cox, Radio Crime Fighters, p. 98) give January 1938.
-- Vitamin Flintheart: Dunning, On the Air (1998), p. 215, lists him among the strip characters in the serial.
-- Only replaces the V0060 placeholder or an empty description. Safe to run more than once.
-- Already on the live database, applied there as V0115 before other files in main took that number.
-- The notes it stores still say V0115, to match the live rows.

begin;

create temp table _d (name text, was text, about text) on commit drop;
insert into _d values
('Tania', 'Character played by Beatrice Pons', 'Exotic-voiced character played by Beatrice Pons, who joined the cast in January 1938'),
('Vitamin Flintheart', null, 'One of the characters the serial took from Chester Gould''s comic strip');

update crv.show_character c set description = d.about
  from _d d, crv.show s
 where s.slug = 'dick-tracy' and c.show_id = s.show_id and c.character_name = d.name and c.is_active
   and c.description is not distinct from d.was;

create temp table _s (name text, title text, url text, locator text, confidence text) on commit drop;
insert into _s values
('Tania', 'A Tribute to Nat Hiken''s Car 54 Where Are You?: Beatrice Pons Biography', 'https://car54.homesteadcloud.com/beatrice-pons/', null, 'probable'),
('Tania', 'en.wikipedia.org: Beatrice Pons', 'https://en.wikipedia.org/wiki/Beatrice_Pons', null, 'probable'),
('Vitamin Flintheart', 'John Dunning, On the Air: The Encyclopedia of Old-Time Radio (1998)', null, 'p. 215', 'probable');

insert into crv.reference_source (source_type_id, title, url, accessed_on)
select (select source_type_id from crv.reference_source_type where type_name = 'Website'), x.title, x.url, date '2026-12-28'
  from _s x where x.url is not null and not exists (select 1 from crv.reference_source r where r.url = x.url and r.is_active);

insert into crv.citation (source_id, table_name, record_id, column_name, locator, confidence, notes)
select r.source_id, 'show_character', c.character_id::text, 'description', x.locator, x.confidence, 'V0115'
  from _s x join crv.show s on s.slug = 'dick-tracy'
  join crv.show_character c on c.show_id = s.show_id and c.character_name = x.name and c.is_active
  join lateral (select min(source_id) source_id from crv.reference_source r
                 where r.is_active and (r.url = x.url or (x.url is null and r.title = x.title))) r on true
on conflict do nothing;

do $$ begin
  if (select count(*) from _d d join crv.show s on s.slug = 'dick-tracy'
        join crv.show_character c on c.show_id = s.show_id and c.character_name = d.name and c.is_active and c.description = d.about) <> 2
     or (select count(*) from crv.citation where notes = 'V0115' and is_active) <> 3
  then raise exception 'Dick Tracy descriptions not loaded'; end if;
end $$;

commit;
