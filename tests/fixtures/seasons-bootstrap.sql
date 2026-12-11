-- Disposable fixtures only. Load after tiebreaks-bootstrap.sql and MATCH-TIEBREAKS.sql.
create table public.team_roster(id uuid primary key,player_key text unique,full_name text,preferred_name text,jersey_number integer,position text,bio text,photo_url text,sort_order integer default 0,is_new boolean default false,is_guest boolean default false,active boolean default true,portal_enabled boolean default true,created_at timestamptz default now()-interval '1 year');
create table public.player_access(roster_player_id uuid primary key,auth_user_id uuid,active boolean default true);
create table public.announcements(id uuid primary key default gen_random_uuid(),type text,publish_date date,title text,body text,active boolean default true,created_at timestamptz default now());
alter table public.announcements enable row level security;
create policy fixture_public_announcements on public.announcements for select to public using(active and publish_date<=current_date);
grant select on public.announcements to anon,authenticated;
create table public.player_match_availability(player_id uuid,match_id uuid,status text,note text,created_at timestamptz,updated_at timestamptz,primary key(player_id,match_id));
create table public.player_match_comments(id uuid primary key default gen_random_uuid(),player_id uuid,match_id uuid,visibility text,comment text,created_at timestamptz default now());
create table public.player_match_reactions(player_id uuid,match_id uuid,self_reaction text,team_reaction text,created_at timestamptz,updated_at timestamptz,primary key(player_id,match_id));
create table public.player_match_attendance(player_id uuid,match_id uuid,status text,updated_at timestamptz);
create table public.captain_allowlist(email text,active boolean,role text);
create table public.player_captain_comment_replies(id uuid,comment_id uuid,message text,created_at timestamptz,created_by uuid);
create table public.player_captain_messages(id uuid,player_id uuid,match_id uuid,message text,created_at timestamptz,created_by uuid);
create table skor_private.dues_groups(id uuid primary key default gen_random_uuid(),name text,tag text unique,kind text,description text default '',due_on date,instructions text,is_current boolean default false,opening_paid boolean default false,revision integer default 0,created_by uuid,created_at timestamptz default now());
create unique index fixture_current_season on skor_private.dues_groups(is_current) where is_current;
create table skor_private.dues_members(group_id uuid references skor_private.dues_groups(id),player_id uuid references public.team_roster(id),active boolean default true,opening_paid boolean default false,allocation_mode text default 'shared',primary key(group_id,player_id));
create table skor_private.dues_matches(group_id uuid references skor_private.dues_groups(id),match_id uuid references public.matches(id),primary key(group_id,match_id));
create table skor_private.dues_audit(actor uuid,action text,group_id uuid,detail jsonb);
create table skor_private.guest_profiles(player_id uuid,joined_on date,enabled boolean default false);
create table skor_private.guest_match_links(player_id uuid,match_id uuid);
create function public.is_approved_captain() returns boolean language sql stable as $$select public.is_skor_captain() or coalesce(nullif(current_setting('request.jwt.claims',true),'')::jsonb->>'email','')='viewer@fixture.invalid'$$;
create function public.current_player_id() returns uuid language sql stable security definer set search_path='' as $$select r.id from public.team_roster r join public.player_access a on a.roster_player_id=r.id where a.auth_user_id=auth.uid() and a.active and r.active and r.portal_enabled limit 1$$;
create function skor_private.portal_participant_id() returns uuid language sql stable as $$select public.current_player_id()$$;
create function skor_private.canonical_participant_key(uuid,text) returns text language sql stable as $$select $2$$;
create function skor_private.participant_keys(uuid,uuid) returns text[] language sql stable as $$select array[player_key] from public.team_roster where id=$1$$;
create function skor_private.guest_match_access(uuid,uuid) returns boolean language sql stable as $$select false$$;
create function skor_private.match_has_participant_record(uuid,text[],uuid) returns boolean language sql stable as $$select exists(select 1 from public.match_events e where e.match_id=$1 and (e.roster_player_key=any($2) or e.assist_roster_player_key=any($2))) or exists(select 1 from public.player_match_attendance a where a.match_id=$1 and a.player_id=$3 and a.status='present')$$;
insert into public.team_roster(id,player_key,full_name,preferred_name,jersey_number,position,bio,sort_order) values
('10000000-0000-4000-8000-000000000001','fixture-a','First Private Fullname','First',7,'Midfielder','Public bio',1),
('10000000-0000-4000-8000-000000000002','fixture-b','Second Private Fullname','Second',null,'Forward','Public bio',2);
insert into public.player_access(roster_player_id,auth_user_id) select id,id from public.team_roster;
insert into skor_private.dues_groups(id,name,tag,kind,is_current,opening_paid) values('20000000-0000-4000-8000-000000000001','Fall 2026','Fall 2026','season',true,true);
insert into skor_private.dues_members(group_id,player_id,opening_paid) select '20000000-0000-4000-8000-000000000001',id,true from public.team_roster;
insert into public.matches(id,slug,kickoff,home_team,away_team,status) values('30000000-0000-4000-8000-000000000001','fixture-fall',now()-interval '2 days','SKOR FC','Fixture','final');
insert into public.match_events(match_id,event_type,half,roster_player_key) values('30000000-0000-4000-8000-000000000001','skor_goal','first','fixture-a');

CREATE OR REPLACE FUNCTION public.get_my_match_record()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_player_id uuid;
begin
  if auth.uid() is null then raise exception 'Player portal authorization required.'; end if;
  v_player_id:=skor_private.portal_participant_id();
  if v_player_id is null then raise exception 'Player portal authorization required.'; end if;
  return (
    with records as materialized (
      select * from skor_private.player_completed_matches(v_player_id)
    ), totals as (
      select count(*)::integer as recorded_matches,
        count(*) filter(where attendance_status='present')::integer as present_count,
        count(*) filter(where attendance_status='absent')::integer as absent_count,
        count(*) filter(where attendance_status='excused')::integer as excused_count,
        count(*) filter(where attendance_status='unmarked')::integer as unmarked_count,
        coalesce(sum(my_goals),0)::integer as goals,
        coalesce(sum(my_assists),0)::integer as assists,
        coalesce(sum(my_yellow_cards),0)::integer as yellow_cards,
        coalesce(sum(my_red_cards),0)::integer as red_cards,
        count(*) filter(where my_motm)::integer as motm,
        min(kickoff) as coverage_start,max(record_updated_at) as last_changed_at
      from records
    )
    select jsonb_build_object('summary',to_jsonb(t)||jsonb_build_object(
      'eligible_count',t.present_count+t.absent_count,
      'attendance_rate',round(100.0*t.present_count/nullif(t.present_count+t.absent_count,0),1)),
      'matches',coalesce((select jsonb_agg(to_jsonb(r) order by r.kickoff desc,r.match_id) from records r),'[]'::jsonb),
      'as_of',now()) from totals t
  );
end;
$function$
;
grant execute on function public.get_my_match_record() to authenticated;
