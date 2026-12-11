-- Disposable database only. No real people, private contacts or production IDs.
\set ON_ERROR_STOP on
begin;
do $$declare spring uuid;begin
 select id into strict spring from skor_private.dues_groups where tag='Spring 2027';
 if exists(select 1 from skor_private.dues_members where group_id=spring) then raise exception 'Spring copied players';end if;
 if (select count(*) from skor_private.dues_members where group_id='20000000-0000-4000-8000-000000000001' and opening_paid)<>2 then raise exception 'Fall paid history changed';end if;
 perform set_config('season_test.spring',spring::text,true);
end $$;
select set_config('request.jwt.claims','{"sub":"40000000-0000-4000-8000-000000000001","email":"captain@fixture.invalid"}',true);
set local role authenticated;
select public.manage_team_season('members',jsonb_build_object('id',current_setting('season_test.spring'),'revision',0,'players',jsonb_build_array('10000000-0000-4000-8000-000000000002'),'request_id','50000000-0000-4000-8000-000000000001'));
-- Same receipt must return original response after revision moved.
select public.manage_team_season('members',jsonb_build_object('id',current_setting('season_test.spring'),'revision',0,'players',jsonb_build_array('10000000-0000-4000-8000-000000000002'),'request_id','50000000-0000-4000-8000-000000000001'));
do $$begin
 begin perform public.manage_team_season('members',jsonb_build_object('id',current_setting('season_test.spring'),'revision',0,'players','[]'::jsonb,'request_id',gen_random_uuid()));raise exception 'Stale update accepted';exception when serialization_failure then null;end;
end $$;
reset role;
insert into public.matches(id,slug,kickoff,home_team,away_team,status,season_id) values('30000000-0000-4000-8000-000000000002','fixture-spring',now()+interval '2 days','SKOR FC','Spring Fixture','scheduled',current_setting('season_test.spring')::uuid);
insert into public.matches(id,slug,kickoff,home_team,away_team,status,season_id,man_of_match_player_key) values('30000000-0000-4000-8000-000000000003','fixture-spring-final',now()-interval '1 day','SKOR FC','Completed Spring Fixture','final',current_setting('season_test.spring')::uuid,'fixture-b');
insert into public.match_events(match_id,event_type,half,roster_player_key) values('30000000-0000-4000-8000-000000000003','skor_goal','first','fixture-b');
update public.matches set man_of_match_player_key='fixture-a' where id='30000000-0000-4000-8000-000000000001';
insert into public.announcements(title,body,publish_date,season_id) values('Private Spring','Spring members only',current_date,current_setting('season_test.spring')::uuid);
insert into public.announcements(title,body,publish_date) values('General public','General message',current_date);
select set_config('request.jwt.claims','{"sub":"10000000-0000-4000-8000-000000000001","email":"fall@fixture.invalid"}',true);
set local role authenticated;
do $$declare d jsonb;begin
 d:=public.get_my_team_seasons();if jsonb_array_length(d->'seasons')<>1 or d::text like '%Private Spring%' then raise exception 'Fall-only player sees Spring area';end if;
 if public.current_player_id() is null then raise exception 'Fall login disabled by season selection';end if;
 if exists(select 1 from public.announcements where title='Private Spring') then raise exception 'Spring direct announcement leak';end if;
 if exists(select 1 from public.get_my_upcoming_matches(12) where match_id='30000000-0000-4000-8000-000000000002') then raise exception 'Spring upcoming match leak';end if;
 begin perform public.save_my_match_availability('30000000-0000-4000-8000-000000000002','going','');raise exception 'Cross-season RSVP allowed';exception when insufficient_privilege then null;end;
 begin perform public.get_player_portal_match_comments('30000000-0000-4000-8000-000000000002');raise exception 'Cross-season feedback read allowed';exception when insufficient_privilege then null;end;
 if jsonb_array_length(public.get_my_match_record()->'matches')<>1 then raise exception 'Fall personal history lost';end if;
end $$;
reset role;
select set_config('request.jwt.claims','{"sub":"10000000-0000-4000-8000-000000000002","email":"spring@fixture.invalid"}',true);
set local role authenticated;
do $$declare d jsonb;begin
 d:=public.get_my_team_seasons();if jsonb_array_length(d->'seasons')<>2 or d::text not like '%Private Spring%' then raise exception 'Selected Spring player missing area';end if;
 if (select x->'record'->>'goals' from jsonb_array_elements(d->'seasons')x where x->>'id'=current_setting('season_test.spring'))<>'1' then raise exception 'Spring personal goals mixed with Fall';end if;
 if not exists(select 1 from public.announcements where title='Private Spring') then raise exception 'Spring announcement missing';end if;
 if not exists(select 1 from public.get_my_upcoming_matches(12) where match_id='30000000-0000-4000-8000-000000000002') then raise exception 'Spring upcoming match missing';end if;
 perform public.save_my_match_availability('30000000-0000-4000-8000-000000000002','going','fixture');
 begin perform public.manage_team_season('activate',jsonb_build_object('id',current_setting('season_test.spring'),'revision',1,'request_id',gen_random_uuid()));raise exception 'Player season write allowed';exception when insufficient_privilege then null;end;
end $$;
reset role;
select set_config('request.jwt.claims','{}',true);set local role anon;
do $$declare d jsonb;begin
 d:=public.get_public_team_seasons();if jsonb_array_length(d->'seasons')<>1 or d::text like '%Spring 2027%' or d::text like '%Private Fullname%' then raise exception 'Private roster or full name leaked';end if;
 if (d->'seasons'->0->'stats'->'totals'->>'goals')<>'1' or (d->'seasons'->0->'stats'->'totals'->>'motm')<>'1' then raise exception 'Public Fall stats mixed with Spring';end if;
 if exists(select 1 from public.announcements where title='Private Spring') then raise exception 'Anonymous season announcement leak';end if;
 begin perform public.get_my_team_seasons();raise exception 'Anonymous private portal allowed';exception when insufficient_privilege then null;end;
end $$;
reset role;
select set_config('request.jwt.claims','{"sub":"40000000-0000-4000-8000-000000000001","email":"captain@fixture.invalid"}',true);set local role authenticated;
select public.manage_team_season('activate',jsonb_build_object('id',current_setting('season_test.spring'),'revision',1,'request_id',gen_random_uuid()));
reset role;
update public.team_roster set jersey_number=88,preferred_name='Changed' where player_key='fixture-a';
select set_config('request.jwt.claims','{}',true);set local role anon;
do $$declare d jsonb;begin
 d:=public.get_public_team_seasons();if jsonb_array_length(d->'seasons')<>2 then raise exception 'Historical roster missing';end if;
 if (select x->>'display_name' from jsonb_array_elements(d->'seasons')s cross join lateral jsonb_array_elements(s->'players')x where s->>'name'='Fall 2026' and x->>'player_key'='fixture-a')<>'First' then raise exception 'Historical name overwritten';end if;
 if (select x->>'jersey_number' from jsonb_array_elements(d->'seasons')s cross join lateral jsonb_array_elements(s->'players')x where s->>'name'='Fall 2026' and x->>'player_key'='fixture-a')<>'7' then raise exception 'Historical number overwritten';end if;
 if d::text like '%yellow%' or d::text like '%red_cards%' then raise exception 'Public discipline exposed';end if;
end $$;
reset role;
do $$begin
 if (select count(*) from public.player_access where active)<>2 then raise exception 'Login access changed';end if;
 if exists(select 1 from skor_private.dues_members where group_id=current_setting('season_test.spring')::uuid and opening_paid) then raise exception 'Spring marked paid';end if;
end $$;
rollback;
select 'Seasons pass: empty Spring, selected-only portal/announcements/RSVP, old login/history, receipts/conflicts, activation, frozen Fall names/numbers, public/private rosters and no invented payments.';
