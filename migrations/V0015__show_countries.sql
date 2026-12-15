-- V0015: country of origin for British shows
--
-- Every show was imported as 'US'. These eight were made in Britain:
--   BBC:  The Goon Show, Hancock's Half Hour, I'm Sorry, I'll Read That Again,
--         Journey into Space, Fear on Four, The Price of Fear
--   Agatha Christie: BBC radio plays and dramatizations
--   The Black Museum: produced by Harry Alan Towers' London company, Towers of
--         London (the dramas were recorded in Sydney, Welles's introductions in
--         London; first heard on Mutual in the US, 1952)
-- Only rows still marked 'US' are changed. Safe to run more than once.

begin;

select set_config('crv.user_id', (select user_id::text from crv.app_user where username = 'walter'), true);

update crv.show
   set country_code = 'GB'
 where country_code = 'US'
   and slug in ('goon-show', 'hancocks-half-hour', 'im-sorry-ill-read-that-again', 'journey-into-space',
                'fear-on-four', 'price-of-fear', 'agatha-christie', 'black-museum');

commit;
