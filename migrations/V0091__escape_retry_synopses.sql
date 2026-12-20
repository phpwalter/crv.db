-- V0091: Escape synopses for 14 of the 15 1953 episodes whose source pages failed in the V0087 scrape
-- (retried 2026-12-20; matched by date and checked against titles). Same source and citation as V0087.
-- Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

insert into crv.reference_source (source_type_id, title, url, accessed_on)
select 4, 'oldtimeradiodownloads.com: Escape (RadioGOLDINdex notes)', 'https://www.oldtimeradiodownloads.com/adventure/escape', date '2026-12-20'
 where not exists (select 1 from crv.reference_source r where r.title = 'oldtimeradiodownloads.com: Escape (RadioGOLDINdex notes)' and r.is_active);

drop table if exists _sy;
create temp table _sy (episode_id bigint, synopsis text) on commit drop;
insert into _sy values
 (580, 'Spies ride a cross-country bus, and so do the counterspies watching them.'),
 (581, 'In a Mexican cantina, a man sings of his hatred, while the woman a poet loves is in danger far away, and the poet must decide whether he will fight for her.'),
 (585, 'Three astronauts land on a ruined, desolate planet, where something crawling and evil closes in on the man left waiting for rescue.'),
 (587, 'Two brothers go into the Philippine jungle to study a tribe of headhunters; only one returns, carrying a guilty secret.'),
 (588, 'Sinbad escapes the Cave of the Dead, only to fall prisoner to the Old Man of the Sea, in a land whose hosts mean to kill him by their own strange custom.'),
 (590, 'An embezzler hiding in French Polynesia is hunted by the man who has come to drag him back to the States: his own son.'),
 (592, 'In wartime, a British farmer who wants only to get back to his turnips is kidnapped by a Nazi pilot, because he looks just like a notorious French traitor.'),
 (593, 'An English gentleman at a remote station in the Borneo jungle must put up with a difficult new assistant, while the seemingly friendly natives wait to strike.'),
 (594, 'Four men in a small open boat fight the breakers to reach land only two hundred yards away.'),
 (595, 'A prospector riding west to stake his claim is trailed by a claim jumper waiting to kill him, and there are wolves on the trail.'),
 (597, 'Three keepers of a lonely lighthouse off the jungle coast of French Guiana are besieged by a horde of rats from a derelict ship.'),
 (599, 'A former fighter pilot is trained to sharpen his five senses beyond those of ordinary men, and perhaps to develop a sixth.'),
 (600, 'Two boys with one gun play a game of Russian roulette.'),
 (602, 'Climbers caught in a Himalayan blizzard find that the creature they were hunting is now hunting them.');

do $$ begin
  if exists (select 1 from _sy y left join crv.episode e on e.episode_id = y.episode_id and e.show_id = 8 and e.is_active where e.episode_id is null) then
    raise exception 'V0091: episode ids do not match';
  end if;
end $$;

update crv.episode e set synopsis = y.synopsis
  from _sy y where e.episode_id = y.episode_id and e.show_id = 8 and coalesce(btrim(e.synopsis), '') = '';

insert into crv.citation (source_id, table_name, record_id, column_name, confidence)
select r.source_id, 'episode', y.episode_id::text, 'synopsis', 'probable'
  from _sy y, crv.reference_source r
 where r.title = 'oldtimeradiodownloads.com: Escape (RadioGOLDINdex notes)' and r.is_active
   and not exists (select 1 from crv.citation c where c.source_id = r.source_id and c.table_name = 'episode' and c.record_id = y.episode_id::text and c.column_name = 'synopsis' and c.is_active);

do $$ begin
  if exists (select 1 from _sy y join crv.episode e using (episode_id) where coalesce(btrim(e.synopsis), '') = '') then
    raise exception 'V0091: synopses missing';
  end if;
end $$;

select crv.queue_rebuild('show', 'escape', 'synopses (V0091)');

commit;
