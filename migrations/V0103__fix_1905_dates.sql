-- V0103: six people imported from the old CBSRMT catalogue (2026-12-09) had impossible dates in spring 1905, some of them
-- "dying" two months after "birth", decades before their credits (Walter, 2026-12-21: clear those dates and use
-- Wikidata's where it has a match).
--
--   Elspeth Eric     born 1905-04-01 -> 1907-09-15 (Wikidata Q23688794; died 1993-06-15 already from V0099)
--   Henry Slesar     born 1905-04-10, died 1905-06-24 -> born 1927-06-12, died 2002-04-02 (Wikidata Q94280)
--   Jack Grimes      born 1905-04-09 -> 1926-04-01 (Wikidata Q2610744; died 2009-03-10 already from V0099)
--   Roberta Maxwell  born 1905-04-25 -> 1941-06-17 (Wikidata Q2159369)
--   Eileen Heckart   born 1905-04-02, died 1905-06-23 -> cleared (not in the Wikidata run: under 10 credits)
--   Arnold Stang     born 1905-04-08 -> cleared (likewise)
-- Each change applies only while the corrupt value is still there. Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

drop table if exists _fx;
create temp table _fx (slug text, field text, bad date, good date, qid text) on commit drop;
insert into _fx values
 ('elspeth-eric',   'born', '1905-04-01', '1907-09-15', 'Q23688794'),
 ('henry-slesar',   'born', '1905-04-10', '1927-06-12', 'Q94280'),
 ('henry-slesar',   'died', '1905-06-24', '2002-04-02', 'Q94280'),
 ('jack-grimes',    'born', '1905-04-09', '1926-04-01', 'Q2610744'),
 ('roberta-maxwell','born', '1905-04-25', '1941-06-17', 'Q2159369'),
 ('eileen-heckart', 'born', '1905-04-02', null, null),
 ('eileen-heckart', 'died', '1905-06-23', null, null),
 ('arnold-stang',   'born', '1905-04-08', null, null);

-- Birth and death change together: a death before the birth is refused even for a moment.
update crv.person p
   set born = case when b.slug is not null then b.good else p.born end,
       born_precision = case when b.slug is null then p.born_precision when b.good is null then null else 'day' end,
       died = case when d.slug is not null then d.good else p.died end,
       died_precision = case when d.slug is null then p.died_precision when d.good is null then null else 'day' end
  from (select distinct slug from _fx) x
  left join _fx b on b.slug = x.slug and b.field = 'born'
  left join _fx d on d.slug = x.slug and d.field = 'died'
 where p.slug = x.slug
   and ((b.slug is not null and p.born = b.bad) or (d.slug is not null and p.died = d.bad));

insert into crv.citation (source_id, table_name, record_id, column_name, confidence, notes)
select r.source_id, 'person', p.person_id::text, f.field, 'probable', 'Wikidata ' || f.qid || ' (replaces a corrupt 1905 date from the CBSRMT catalogue)'
  from _fx f join crv.person p on p.slug = f.slug join crv.reference_source r on r.title = 'Wikidata' and r.is_active
 where f.good is not null
   and ((f.field = 'born' and p.born = f.good) or (f.field = 'died' and p.died = f.good))
   and not exists (select 1 from crv.citation x where x.source_id = r.source_id and x.table_name = 'person'
                    and x.record_id = p.person_id::text and x.column_name = f.field and x.is_active);

update research.person_fact pf set status = 'loaded'
  from _fx f join crv.person p on p.slug = f.slug
 where pf.person_id = p.person_id and pf.field = f.field and pf.value = f.good::text and pf.status = 'candidate';

do $$ begin
  if exists (select 1 from crv.person where is_active and slug in ('elspeth-eric','eileen-heckart','arnold-stang','jack-grimes','henry-slesar','roberta-maxwell')
              and (born between '1905-04-01' and '1905-06-30' or died between '1905-04-01' and '1905-06-30')) then
    raise exception 'V0103: a 1905 date is still there';
  end if;
end $$;

select crv.queue_rebuild('person', s, 'dates (V0103)') from unnest(array['elspeth-eric','eileen-heckart','arnold-stang','jack-grimes','henry-slesar','roberta-maxwell']) s;

commit;
