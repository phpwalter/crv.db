-- V0025: Counterspy's two leads, David Harding and Harry Peters
--
-- The show had no characters. Descriptions written from published sources: Wikipedia
-- (Counterspy (radio series), citing Dunning's On the Air and Reinehr & Swartz's A to Z of
-- Old-Time Radio), Down These Mean Streets (episode 170) and Tangent Online. Played on radio by
-- Don MacLaughlin and Mandel Kramer. Peters is often just "Peters"; the series named him Harry.
-- A name the show already has is left alone. Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

insert into crv.show_character (show_id, character_name, description)
select s.show_id, v.name, v.description
  from crv.show s
 cross join (values
     ('David Harding', $d$Chief of the United States Counterspies, a fictional government agency, David Harding led the fight against enemy agents operating inside the country. In wartime he faced Germany's Gestapo and Japan's Black Dragon; after the war his cases turned to Cold War espionage and home-grown crime.$d$),
     ('Harry Peters',  $d$Harding's right-hand man and fellow counterspy, Harry Peters worked the cases alongside his chief, from wartime Nazi and Japanese spy rings to postwar smugglers, thieves and saboteurs.$d$)
 ) as v(name, description)
 where s.slug = 'counterspy'
   and not exists (select 1 from crv.show_character c
                    where c.show_id = s.show_id and lower(c.character_name) = lower(v.name));

select crv.queue_rebuild('show', 'counterspy', 'characters added');

commit;
