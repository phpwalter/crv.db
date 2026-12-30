-- V0133: Vitamin Flintheart and Flattop on Dick Tracy (Walter, 2026-12-28: load the new character portraits)
--
-- John Dunning, On the Air (1998), p. 215, names both among the serial's characters. Safe to run more than once.
-- Already on the live database, applied there as V0114 before other files in main took that number.
-- The notes it stores still say V0114, to match the live rows.

begin;

create temp table _n (name text, about text) on commit drop;
insert into _n values
('Vitamin Flintheart', null),
('Flattop', 'Villain');

insert into crv.show_character (show_id, character_name, description)
select s.show_id, n.name, n.about
  from _n n join crv.show s on s.slug = 'dick-tracy'
 where not exists (select 1 from crv.show_character c where c.show_id = s.show_id and lower(c.character_name) = lower(n.name) and c.is_active);

insert into crv.citation (source_id, table_name, record_id, column_name, locator, confidence, notes)
select r.source_id, 'show_character', c.character_id::text, 'character_name', 'p. 215', 'probable', 'V0114'
  from _n n join crv.show s on s.slug = 'dick-tracy'
  join crv.show_character c on c.show_id = s.show_id and c.character_name = n.name and c.is_active
  join lateral (select min(source_id) source_id from crv.reference_source where is_active and title like '%On the Air%' and title like '%Encyclopedia%') r on true
on conflict do nothing;

do $$ begin
  if (select count(*) from _n n join crv.show_character c on c.character_name = n.name and c.is_active
        join crv.show s on s.show_id = c.show_id and s.slug = 'dick-tracy'
        join crv.citation t on t.table_name = 'show_character' and t.record_id = c.character_id::text and t.column_name = 'character_name' and t.is_active) <> 2
  then raise exception 'Dick Tracy characters not loaded'; end if;
end $$;

commit;
