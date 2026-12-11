-- v58.44 proposed. Do not apply without explicit database deployment approval.
-- Existing season dues groups/members are the single season membership source.
begin;
create table skor_private.team_seasons (
 group_id uuid primary key references skor_private.dues_groups(id),
 starts_on date,ends_on date,public_roster boolean not null default false,
 archived boolean not null default false,
 check(starts_on is null or ends_on is null or ends_on>=starts_on)
);
create table skor_private.season_roster_snapshots (
 group_id uuid not null references skor_private.team_seasons(group_id),
 player_id uuid not null references public.team_roster(id),player_key text not null,
 display_name text not null,jersey_number integer,position text,bio text,photo_url text,sort_order integer,
 primary key(group_id,player_id)
);
create index season_snapshot_player on skor_private.season_roster_snapshots(player_id,group_id);
create table skor_private.season_requests (
 request_id uuid primary key,actor uuid not null,action text not null,payload jsonb not null,result jsonb not null,created_at timestamptz not null default now()
);
alter table skor_private.team_seasons enable row level security;
alter table skor_private.season_roster_snapshots enable row level security;
alter table skor_private.season_requests enable row level security;
revoke all on skor_private.team_seasons,skor_private.season_roster_snapshots,skor_private.season_requests from public,anon,authenticated;
alter table public.matches add column season_id uuid references skor_private.team_seasons(group_id);
create index matches_season on public.matches(season_id,kickoff);
alter table public.announcements add column season_id uuid references skor_private.team_seasons(group_id);
create index announcements_season on public.announcements(season_id,publish_date);

create function skor_private.capture_season_roster(sid uuid) returns void language sql set search_path='' as $$
 insert into skor_private.season_roster_snapshots(group_id,player_id,player_key,display_name,jersey_number,position,bio,photo_url,sort_order)
 select sid,r.id,r.player_key,coalesce(nullif(trim(r.preferred_name),''),split_part(trim(r.full_name),' ',1)),r.jersey_number,r.position,r.bio,r.photo_url,r.sort_order
 from public.team_roster r join skor_private.dues_members m on m.player_id=r.id and m.group_id=sid and m.active
 on conflict(group_id,player_id) do update set player_key=excluded.player_key,display_name=excluded.display_name,jersey_number=excluded.jersey_number,
 position=excluded.position,bio=excluded.bio,photo_url=excluded.photo_url,sort_order=excluded.sort_order;
$$;
create function skor_private.season_group_sync() returns trigger language plpgsql security definer set search_path='' as $$
begin
 if new.kind='season' then
  insert into skor_private.team_seasons(group_id) values(new.id) on conflict do nothing;
  if tg_op='UPDATE' and old.is_current and not new.is_current then
   perform skor_private.capture_season_roster(new.id);
   delete from skor_private.season_roster_snapshots s where s.group_id=new.id and not exists(select 1 from skor_private.dues_members m where m.group_id=s.group_id and m.player_id=s.player_id and m.active);
   update skor_private.team_seasons set archived=true where group_id=new.id;
  elsif new.is_current then update skor_private.team_seasons set archived=false where group_id=new.id;
  end if;
 end if;return new;
end $$;
create trigger season_group_sync after insert or update of is_current on skor_private.dues_groups for each row execute function skor_private.season_group_sync();
insert into skor_private.team_seasons(group_id,public_roster,archived)
 select id,is_current,not is_current from skor_private.dues_groups where kind='season';
select skor_private.capture_season_roster(group_id) from skor_private.team_seasons;
-- Preserve the current Fall membership and paid opening history; no player/fee transfer.
update public.matches m set season_id=g.id from skor_private.dues_groups g
 where g.kind='season' and g.is_current and m.season_id is null
 and not exists(select 1 from skor_private.dues_matches dm join skor_private.dues_groups e on e.id=dm.group_id and e.kind='event' where dm.match_id=m.id);
insert into skor_private.dues_matches(group_id,match_id) select season_id,id from public.matches where season_id is not null on conflict do nothing;

create function skor_private.season_match_sync() returns trigger language plpgsql security definer set search_path='' as $$
begin
 if new.season_id is not null and not exists(select 1 from skor_private.dues_groups g where g.id=new.season_id and g.kind='season') then raise exception 'Choose a season.';end if;
 if tg_op='UPDATE' and old.season_id is distinct from new.season_id then
  delete from skor_private.dues_matches where match_id=new.id and group_id=old.season_id;
 end if;
 if new.season_id is not null then insert into skor_private.dues_matches(group_id,match_id) values(new.season_id,new.id) on conflict do nothing;end if;
 return new;
end $$;
create trigger season_match_sync after insert or update of season_id on public.matches for each row execute function skor_private.season_match_sync();
create function skor_private.season_link_sync() returns trigger language plpgsql security definer set search_path='' as $$
declare gid uuid;mid uuid;
begin
 gid:=case when tg_op='DELETE' then old.group_id else new.group_id end;mid:=case when tg_op='DELETE' then old.match_id else new.match_id end;
 if exists(select 1 from skor_private.team_seasons where group_id=gid) then
  if tg_op='DELETE' then update public.matches set season_id=null where id=mid and season_id=gid;
  else
   if exists(select 1 from public.matches where id=mid and season_id is not null and season_id<>gid) then raise exception 'This match already belongs to another season. Change its season in Schedule first.';end if;
   update public.matches set season_id=gid where id=mid and season_id is distinct from gid;
  end if;
 end if;return null;
end $$;
create trigger season_link_sync after insert or delete on skor_private.dues_matches for each row execute function skor_private.season_link_sync();

create function public.can_access_team_season(p_season_id uuid) returns boolean language sql stable security definer set search_path='' as $$
 select auth.uid() is not null and (coalesce(public.is_approved_captain(),false) or exists(
 select 1 from skor_private.dues_members m join skor_private.team_seasons s on s.group_id=m.group_id
 where m.group_id=p_season_id and m.player_id=skor_private.portal_participant_id() and (m.active or s.archived)));
$$;
create function public.can_access_match_season(p_match_id uuid) returns boolean language sql stable security definer set search_path='' as $$
 select auth.uid() is not null and (coalesce(public.is_approved_captain(),false) or (skor_private.portal_participant_id() is not null and exists(
 select 1 from public.matches m where m.id=p_match_id and (m.season_id is null or public.can_access_team_season(m.season_id)))));
$$;
revoke all on function public.can_access_team_season(uuid),public.can_access_match_season(uuid) from public,anon,authenticated;
grant execute on function public.can_access_team_season(uuid),public.can_access_match_season(uuid) to anon,authenticated;
create policy "Season announcement audience" on public.announcements as restrictive for select to public
 using(season_id is null or public.can_access_team_season(season_id));
-- Compose with the existing row policies; do not grant new personal data reads.
create policy "Season availability audience" on public.player_match_availability as restrictive for select to authenticated using(public.can_access_match_season(match_id));
create policy "Season comment audience" on public.player_match_comments as restrictive for select to authenticated using(public.can_access_match_season(match_id));
create policy "Season reaction audience" on public.player_match_reactions as restrictive for select to authenticated using(public.can_access_match_season(match_id));

create function skor_private.season_public_players(sid uuid)
 returns table(player_key text,display_name text,jersey_number integer,"position" text,bio text,photo_url text,sort_order integer,is_new boolean,created_at timestamptz)
 language sql stable set search_path='' as $$
 select s.player_key,s.display_name,s.jersey_number,s.position,s.bio,s.photo_url,s.sort_order,false,null::timestamptz
 from skor_private.season_roster_snapshots s join skor_private.team_seasons ts on ts.group_id=s.group_id and ts.archived where s.group_id=sid
 union all
 select r.player_key,coalesce(nullif(trim(r.preferred_name),''),split_part(trim(r.full_name),' ',1)),r.jersey_number,r.position,r.bio,r.photo_url,r.sort_order,r.is_new,r.created_at
 from public.team_roster r join skor_private.dues_members m on m.player_id=r.id and m.group_id=sid and m.active
 join skor_private.team_seasons ts on ts.group_id=m.group_id and not ts.archived;
$$;

create function public.get_captain_seasons() returns jsonb language plpgsql stable security definer set search_path='' as $$
begin
 if auth.uid() is null or not coalesce(public.is_approved_captain(),false) then raise exception 'Captain access required.' using errcode='42501';end if;
 return jsonb_build_object('seasons',(select coalesce(jsonb_agg(jsonb_build_object('id',g.id,'name',g.name,'tag',g.tag,'revision',g.revision,'is_current',g.is_current,'public_roster',s.public_roster,'archived',s.archived,'starts_on',s.starts_on,'ends_on',s.ends_on) order by g.is_current desc,s.archived,g.created_at desc),'[]') from skor_private.team_seasons s join skor_private.dues_groups g on g.id=s.group_id),
 'members',(select coalesce(jsonb_agg(jsonb_build_object('season_id',m.group_id,'player_id',m.player_id,'active',m.active)),'[]') from skor_private.dues_members m join skor_private.team_seasons s on s.group_id=m.group_id),
 'players',(select coalesce(jsonb_agg(jsonb_build_object('id',r.id,'player_key',r.player_key,'name',coalesce(nullif(trim(r.preferred_name),''),split_part(trim(r.full_name),' ',1)),'number',r.jersey_number,'active',r.active,'portal_enabled',case when r.is_guest then exists(select 1 from skor_private.guest_profiles gp where gp.player_id=r.id and gp.enabled) else r.portal_enabled end,'is_guest',r.is_guest) order by r.sort_order,r.full_name),'[]') from public.team_roster r),
 'matches',(select coalesce(jsonb_agg(jsonb_build_object('id',id,'season_id',season_id)),'[]') from public.matches));
end $$;
create function public.manage_team_season(p_action text,p_payload jsonb) returns jsonb language plpgsql security definer set search_path='' as $$
declare actor uuid:=auth.uid();rid uuid:=(p_payload->>'request_id')::uuid;sid uuid:=(p_payload->>'id')::uuid;
 g skor_private.dues_groups%rowtype;prior skor_private.season_requests%rowtype;ids uuid[];result jsonb;
begin
 if actor is null or not coalesce(public.is_skor_captain(),false) then raise exception 'Captain edit access required.' using errcode='42501';end if;
 if rid is null or sid is null or p_action is null or p_action not in ('create','save','members','activate') or jsonb_typeof(p_payload)<>'object' or octet_length(p_payload::text)>100000 then raise exception 'Check season and save request.';end if;
 perform pg_advisory_xact_lock(682401);
 select * into prior from skor_private.season_requests where request_id=rid;
 if found then
  if prior.actor=actor and prior.action=p_action and prior.payload=p_payload then return prior.result;end if;
  raise exception 'This save request belongs to another submission.';
 end if;
 if p_action='create' then
  if length(trim(coalesce(p_payload->>'name',''))) not between 1 and 100 or length(trim(coalesce(p_payload->>'tag',''))) not between 1 and 60 then raise exception 'Enter a season name and tag.';end if;
  insert into skor_private.dues_groups(id,name,tag,kind,created_by) values(sid,trim(p_payload->>'name'),trim(p_payload->>'tag'),'season',actor);
 else
  select * into g from skor_private.dues_groups where id=sid and kind='season' for update;
  if not found then raise exception 'Season not found.';end if;
  if g.revision is distinct from (p_payload->>'revision')::integer then raise exception 'Season changed. Reload and review.' using errcode='40001';end if;
  if p_action='members' then
   if exists(select 1 from skor_private.team_seasons where group_id=sid and archived) then raise exception 'Historical rosters are frozen.';end if;
   if jsonb_typeof(p_payload->'players') is distinct from 'array' then raise exception 'Select season players.';end if;
   select coalesce(array_agg(value::uuid),'{}') into ids from jsonb_array_elements_text(p_payload->'players');
   if cardinality(ids)>200 or cardinality(ids)<>(select count(distinct x) from unnest(ids)x) or exists(select 1 from unnest(ids)x where not exists(select 1 from public.team_roster r where r.id=x)) then raise exception 'Choose valid players once each.';end if;
   update skor_private.dues_members set active=player_id=any(ids) where group_id=sid;
   insert into skor_private.dues_members(group_id,player_id) select sid,x from unnest(ids)x on conflict(group_id,player_id) do update set active=true;
   perform skor_private.capture_season_roster(sid);
  elsif p_action='save' then
   if length(trim(coalesce(p_payload->>'name',''))) not between 1 and 100 then raise exception 'Enter a season name.';end if;
   update skor_private.dues_groups set name=trim(p_payload->>'name') where id=sid;
   update skor_private.team_seasons set starts_on=nullif(p_payload->>'starts_on','')::date,ends_on=nullif(p_payload->>'ends_on','')::date,public_roster=coalesce((p_payload->>'public_roster')::boolean,false) where group_id=sid;
  elsif p_action='activate' then
   if not exists(select 1 from skor_private.dues_members where group_id=sid and active) then raise exception 'Select season players before making it current.';end if;
   if exists(select 1 from skor_private.team_seasons where group_id=sid and archived) then raise exception 'Historical seasons cannot become current again.';end if;
   update skor_private.dues_groups set is_current=false,revision=revision+1 where is_current and id<>sid;
   update skor_private.dues_groups set is_current=true where id=sid;
   update skor_private.team_seasons set public_roster=true where group_id=sid;
  end if;
  update skor_private.dues_groups set revision=revision+1 where id=sid;
 end if;
 result:=jsonb_build_object('ok',true,'id',sid,'revision',(select revision from skor_private.dues_groups where id=sid));
 insert into skor_private.season_requests(request_id,actor,action,payload,result) values(rid,actor,p_action,p_payload,result);
 insert into skor_private.dues_audit(actor,action,group_id,detail) values(actor,'season_'||p_action,sid,p_payload-'request_id');
 return result;
end $$;
revoke all on function public.get_captain_seasons(),public.manage_team_season(text,jsonb) from public,anon,authenticated;
grant execute on function public.get_captain_seasons(),public.manage_team_season(text,jsonb) to authenticated;

CREATE OR REPLACE FUNCTION skor_private.season_public_stats(p_season_id uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  with event_source as (
    select e.*
    from public.match_events e
    join public.matches m on m.id = e.match_id
    where m.published = true and m.status <> 'scheduled' and m.season_id=p_season_id
  ), contributions as (
    select skor_private.canonical_participant_key(e.match_id,e.roster_player_key) as player_key,
           coalesce(nullif(trim(e.roster_player_number),''),nullif(trim(e.player_number),'')) as number,
           e.player_name as name,
           'goals'::text as metric
    from event_source e
    where e.event_type = 'skor_goal'
    union all
    select skor_private.canonical_participant_key(e.match_id,e.assist_roster_player_key),
           coalesce(nullif(trim(e.assist_roster_player_number),''),nullif(trim(e.assist_player_number),'')),
           e.assist_player_name, 'assists'
    from event_source e
    where e.event_type = 'skor_goal'
      and coalesce(nullif(trim(e.assist_player_name),''),nullif(trim(e.assist_player_number),''),nullif(trim(e.assist_roster_player_number),''),e.assist_roster_player_key) is not null
    union all
    select skor_private.canonical_participant_key(m.id,m.man_of_match_player_key),
           coalesce(nullif(trim(m.man_of_match_roster_player_number),''),nullif(trim(m.man_of_match_player_number),'')),
           m.man_of_match_player_name, 'motm'
    from public.matches m
    where m.published = true and m.season_id=p_season_id
      and coalesce(nullif(trim(m.man_of_match_player_name),''),nullif(trim(m.man_of_match_player_number),''),nullif(trim(m.man_of_match_roster_player_number),''),m.man_of_match_player_key) is not null
  ), resolved as (
    select p.player_key,
           case when p.player_key is not null then coalesce(p.jersey_number::text,'TBD') else coalesce(c.number,'') end as number,
           coalesce(p.display_name,nullif(split_part(trim(c.name),' ',1),''),'Unknown') as name,
           c.metric
    from contributions c
    left join lateral (
      select r.player_key,r.jersey_number,r.display_name
      from skor_private.season_public_players(p_season_id) r
      where (c.player_key is not null and r.player_key = c.player_key)
         or (c.player_key is null and r.jersey_number::text = c.number)
      limit 1
    ) p on true
  ), players as (
    select r.player_key,r.number,r.name,
           count(*) filter (where r.metric = 'goals') as goals,
           count(*) filter (where r.metric = 'assists') as assists,
           count(*) filter (where r.metric = 'motm') as motm
    from resolved r
    group by r.player_key,r.number,r.name
  )
  select jsonb_build_object(
    'players',coalesce((select jsonb_agg(to_jsonb(p) order by p.number,p.name) from players p),'[]'::jsonb),
    'totals',jsonb_build_object(
      'goals',(select count(*) from event_source e where e.event_type in ('skor_goal','opponent_own_goal')),
      'assists',(select count(*) from contributions c where c.metric = 'assists'),
      'motm',(select count(*) from contributions c where c.metric = 'motm')
    )
  );
$function$
;

create function public.get_public_team_seasons() returns jsonb language sql stable security definer set search_path='' as $$
 select jsonb_build_object('seasons',coalesce(jsonb_agg(jsonb_build_object('id',g.id,'name',g.name,'is_current',g.is_current,'archived',s.archived,
 'players',(select coalesce(jsonb_agg(to_jsonb(p) order by p.sort_order,p.display_name),'[]') from skor_private.season_public_players(g.id)p),
 'stats',skor_private.season_public_stats(g.id)) order by g.is_current desc,s.archived,g.created_at desc),'[]'))
 from skor_private.team_seasons s join skor_private.dues_groups g on g.id=s.group_id where s.public_roster;
$$;
revoke all on function public.get_public_team_seasons() from public,anon,authenticated;
grant execute on function public.get_public_team_seasons() to anon,authenticated;
create function public.get_my_team_seasons() returns jsonb language plpgsql stable security definer set search_path='' as $$
declare pid uuid:=skor_private.portal_participant_id();begin
 if auth.uid() is null or pid is null then raise exception 'Player portal authorization required.' using errcode='42501';end if;
 return jsonb_build_object('seasons',(select coalesce(jsonb_agg(jsonb_build_object('id',g.id,'name',g.name,'is_current',g.is_current,'archived',s.archived,
 'record',(select jsonb_build_object('goals',coalesce(sum(r.my_goals),0),'assists',coalesce(sum(r.my_assists),0),'yellow_cards',coalesce(sum(r.my_yellow_cards),0),'red_cards',coalesce(sum(r.my_red_cards),0),'attended',count(*) filter(where r.attendance_status='present'),'motm',count(*) filter(where r.my_motm)) from skor_private.player_completed_matches(pid) r join public.matches rm on rm.id=r.match_id and rm.season_id=g.id),
 'players',(select coalesce(jsonb_agg(to_jsonb(p) order by p.sort_order,p.display_name),'[]') from skor_private.season_public_players(g.id)p),
 'matches',(select coalesce(jsonb_agg(jsonb_build_object('id',m.id,'label',m.home_team||' vs '||m.away_team,'kickoff',m.kickoff,'status',m.status,'location',m.location) order by m.kickoff),'[]') from public.matches m where m.season_id=g.id and m.published),
 'announcements',(select coalesce(jsonb_agg(jsonb_build_object('id',a.id,'type',a.type,'title',a.title,'body',a.body,'publish_date',a.publish_date) order by a.publish_date desc,a.created_at desc),'[]') from public.announcements a where a.season_id=g.id and a.active and a.publish_date<=current_date)
 ) order by g.is_current desc,s.archived,g.created_at desc),'[]')
 from skor_private.team_seasons s join skor_private.dues_groups g on g.id=s.group_id join skor_private.dues_members dm on dm.group_id=g.id and dm.player_id=pid where dm.active or s.archived));
end $$;
revoke all on function public.get_my_team_seasons() from public,anon,authenticated;
grant execute on function public.get_my_team_seasons() to authenticated;

CREATE OR REPLACE FUNCTION public.save_my_match_availability(p_match_id uuid, p_status text, p_note text DEFAULT NULL::text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_player_id uuid;
  v_status text;
begin
  if not public.can_access_match_season(p_match_id) then raise exception 'This match belongs to another season.' using errcode='42501';end if;
  v_player_id:=public.current_player_id();
  if v_player_id is null then
    raise exception 'Player portal authorization required.';
  end if;

  v_status:=lower(trim(coalesce(p_status,'')));
  if v_status not in ('going','out') then
    raise exception 'Choose Going or Can''t Make It.';
  end if;

  if length(coalesce(p_note,''))>300 then
    raise exception 'RSVP note must be 300 characters or fewer.';
  end if;

  if not exists(
    select 1
    from public.matches
    where id=p_match_id
      and published=true
      and status<>'final'
      and kickoff>=now()-interval '3 hours'
  ) then
    raise exception 'This match is not open for RSVP.';
  end if;

  insert into public.player_match_availability(
    player_id,match_id,status,note,created_at,updated_at
  )
  values(
    v_player_id,p_match_id,v_status,nullif(trim(coalesce(p_note,'')),''),now(),now()
  )
  on conflict(player_id,match_id)
  do update set
    status=excluded.status,
    note=excluded.note,
    updated_at=now();
end $function$
;

CREATE OR REPLACE FUNCTION public.add_my_match_comment(p_match_id uuid, p_visibility text, p_comment text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_player_id uuid;
  v_id uuid;
  v_comment text;
begin
  if not public.can_access_match_season(p_match_id) then raise exception 'This match belongs to another season.' using errcode='42501';end if;
  v_player_id:=public.current_player_id();
  if v_player_id is null then raise exception 'Player portal authorization required.'; end if;
  if p_visibility not in ('team','captains') then raise exception 'Choose Team or Captains Only.'; end if;
  v_comment:=trim(coalesce(p_comment,''));
  if length(v_comment)<1 or length(v_comment)>1500 then raise exception 'Comment must be 1 to 1500 characters.'; end if;
  if not exists(select 1 from public.matches where id=p_match_id and published=true and kickoff<=now()) then raise exception 'Match feedback opens when the match starts.'; end if;

  insert into public.player_match_comments(player_id,match_id,visibility,comment)
  values(v_player_id,p_match_id,p_visibility,v_comment)
  returning id into v_id;
  return v_id;
end $function$
;

CREATE OR REPLACE FUNCTION public.get_player_portal_match_comments(p_match_id uuid)
 RETURNS TABLE(id uuid, player_id uuid, display_name text, jersey_number integer, visibility text, comment text, is_mine boolean, created_at timestamp with time zone)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_player_id uuid;
begin
  if not public.can_access_match_season(p_match_id) then raise exception 'This match belongs to another season.' using errcode='42501';end if;
  v_player_id:=public.current_player_id();

  if v_player_id is null then
    raise exception 'Player Portal authorization required.';
  end if;

  return query
  select
    c.id,
    c.player_id,
    coalesce(nullif(trim(r.preferred_name),''),split_part(trim(r.full_name),' ',1)),
    r.jersey_number,
    c.visibility,
    c.comment,
    (c.player_id=v_player_id),
    c.created_at
  from public.player_match_comments c
  join public.team_roster r on r.id=c.player_id
  where c.match_id=p_match_id
    and c.visibility='team'
  order by c.created_at desc;
end $function$
;

CREATE OR REPLACE FUNCTION public.get_my_captain_chat(p_match_id uuid)
 RETURNS TABLE(message_id uuid, source_comment_id uuid, sender_type text, sender_name text, message text, created_at timestamp with time zone)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_player_id uuid;
begin
  if not public.can_access_match_season(p_match_id) then raise exception 'This match belongs to another season.' using errcode='42501';end if;
  v_player_id:=public.current_player_id();

  if v_player_id is null then
    raise exception 'Player Portal authorization required.';
  end if;

  return query
  with thread as (
    select
      c.id as message_id,
      c.id as source_comment_id,
      'player'::text as sender_type,
      'You'::text as sender_name,
      c.comment as message,
      c.created_at
    from public.player_match_comments c
    where c.match_id=p_match_id
      and c.player_id=v_player_id
      and c.visibility='captains'

    union all

    select
      r.id,
      r.source_comment_id,
      'captain'::text,
      r.captain_name,
      r.message,
      r.created_at
    from public.player_captain_comment_replies r
    join public.player_match_comments c on c.id=r.source_comment_id
    where r.match_id=p_match_id
      and r.player_id=v_player_id
      and c.player_id=v_player_id
      and c.visibility='captains'
  )
  select
    t.message_id,
    t.source_comment_id,
    t.sender_type,
    t.sender_name,
    t.message,
    t.created_at
  from thread t
  order by t.created_at,t.message_id;
end
$function$
;

CREATE OR REPLACE FUNCTION public.get_my_match_reaction(p_match_id uuid)
 RETURNS TABLE(self_reaction text, team_reaction text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_player_id uuid;
begin
  if not public.can_access_match_season(p_match_id) then raise exception 'This match belongs to another season.' using errcode='42501';end if;
  v_player_id:=public.current_player_id();
  if v_player_id is null then raise exception 'Player portal authorization required.'; end if;
  return query
  select r.self_reaction,r.team_reaction
  from public.player_match_reactions r
  where r.player_id=v_player_id and r.match_id=p_match_id;
end $function$
;

CREATE OR REPLACE FUNCTION public.get_match_reaction_summary(p_match_id uuid)
 RETURNS TABLE(reaction_scope text, reaction text, votes bigint)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_player_id uuid;
  v_captain boolean;
begin
  if not public.can_access_match_season(p_match_id) then raise exception 'This match belongs to another season.' using errcode='42501';end if;
  v_player_id:=public.current_player_id();
  v_captain:=public.is_skor_captain();
  if v_player_id is null and not v_captain then raise exception 'Player or captain authorization required.'; end if;

  return query
  select 'self'::text,x.self_reaction,count(*)::bigint
  from public.player_match_reactions x
  where x.match_id=p_match_id and x.self_reaction is not null
  group by x.self_reaction
  union all
  select 'team'::text,x.team_reaction,count(*)::bigint
  from public.player_match_reactions x
  where x.match_id=p_match_id and x.team_reaction is not null
  group by x.team_reaction;
end $function$
;

CREATE OR REPLACE FUNCTION public.save_my_match_reaction(p_match_id uuid, p_self_reaction text, p_team_reaction text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_player_id uuid;
begin
  if not public.can_access_match_season(p_match_id) then raise exception 'This match belongs to another season.' using errcode='42501';end if;
  v_player_id:=public.current_player_id();
  if v_player_id is null then raise exception 'Player portal authorization required.'; end if;
  if p_self_reaction is not null and p_self_reaction not in ('great','good','average','rough') then raise exception 'Invalid personal reaction.'; end if;
  if p_team_reaction is not null and p_team_reaction not in ('great','good','average','rough') then raise exception 'Invalid team reaction.'; end if;
  if not exists(select 1 from public.matches where id=p_match_id and published=true and kickoff<=now()) then raise exception 'Match reactions open when the match starts.'; end if;

  insert into public.player_match_reactions(player_id,match_id,self_reaction,team_reaction,created_at,updated_at)
  values(v_player_id,p_match_id,p_self_reaction,p_team_reaction,now(),now())
  on conflict(player_id,match_id)
  do update set self_reaction=excluded.self_reaction,team_reaction=excluded.team_reaction,updated_at=now();
end $function$
;

CREATE OR REPLACE FUNCTION public.get_my_upcoming_matches(p_limit integer DEFAULT 5)
 RETURNS TABLE(match_id uuid, kickoff timestamp with time zone, arrival_at timestamp with time zone, home_team text, away_team text, location text, status text, availability_status text, availability_note text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_player_id uuid;
  v_limit integer;
begin
  v_player_id:=public.current_player_id();
  if v_player_id is null then raise exception 'Player portal authorization required.'; end if;
  v_limit:=least(12,greatest(1,coalesce(p_limit,5)));

  return query
  select m.id,m.kickoff,m.arrival_at,m.home_team,m.away_team,m.location,m.status,a.status,a.note
  from public.matches m
  left join public.player_match_availability a
    on a.match_id=m.id and a.player_id=v_player_id
  where m.published=true and public.can_access_match_season(m.id)
    and m.status<>'final'
    and m.kickoff>=now()-interval '3 hours'
  order by m.kickoff
  limit v_limit;
end $function$
;

CREATE OR REPLACE FUNCTION skor_private.player_completed_matches(p_player_id uuid)
 RETURNS TABLE(match_id uuid, kickoff timestamp with time zone, home_team text, away_team text, location text, status text, attendance_status text, skor_score integer, opponent_score integer, my_goals integer, my_assists integer, my_yellow_cards integer, my_red_cards integer, my_motm boolean, record_updated_at timestamp with time zone)
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select m.id,m.kickoff,m.home_team,m.away_team,m.location,m.status,
    coalesce(a.status,'unmarked'),e.skor_score,e.opponent_score,
    e.goals,e.assists,e.yellow_cards,e.red_cards,
    coalesce(m.man_of_match_player_key=any(skor_private.participant_keys(r.id,m.id)),false),
    greatest(m.updated_at,a.updated_at,e.updated_at)
  from public.team_roster r
  cross join public.matches m
  left join public.player_match_attendance a on a.player_id=r.id and a.match_id=m.id
  cross join lateral (
    select
      count(*) filter(where x.event_type in ('skor_goal','opponent_own_goal'))::integer as skor_score,
      count(*) filter(where x.event_type in ('opponent_goal','skor_own_goal'))::integer as opponent_score,
      count(*) filter(where x.event_type='skor_goal' and x.roster_player_key=any(skor_private.participant_keys(r.id,m.id)))::integer as goals,
      count(*) filter(where x.event_type='skor_goal' and x.assist_roster_player_key=any(skor_private.participant_keys(r.id,m.id)))::integer as assists,
      count(*) filter(where x.event_type='skor_yellow_card' and x.roster_player_key=any(skor_private.participant_keys(r.id,m.id)))::integer as yellow_cards,
      count(*) filter(where x.event_type='skor_red_card' and x.roster_player_key=any(skor_private.participant_keys(r.id,m.id)))::integer as red_cards,
      max(x.updated_at) as updated_at
    from public.match_events x where x.match_id=m.id
  ) e
  where r.id=p_player_id and m.published=true and (m.season_id is null or exists(select 1 from skor_private.dues_members sm where sm.group_id=m.season_id and sm.player_id=r.id and (sm.active or exists(select 1 from skor_private.team_seasons hs where hs.group_id=sm.group_id and hs.archived))) or skor_private.match_has_participant_record(m.id,skor_private.participant_keys(r.id,m.id),r.id)) and m.status='final' and m.kickoff<=now()
    and ((r.is_guest and skor_private.guest_match_access(r.id,m.id) and skor_private.match_has_participant_record(m.id,skor_private.participant_keys(r.id,m.id),r.id)) or (not r.is_guest and (
      not exists(select 1 from skor_private.guest_profiles g where g.player_id=r.id and g.joined_on is not null and (m.kickoff at time zone 'America/New_York')::date<g.joined_on)
      or exists(select 1 from skor_private.guest_match_links l where l.player_id=r.id and l.match_id=m.id and skor_private.match_has_participant_record(m.id,skor_private.participant_keys(r.id,m.id),r.id)))))
    -- Do not manufacture absences for matches before the roster record existed.
    -- Explicit historical attendance or personal events still include that match.
    and (m.kickoff>=r.created_at or a.player_id is not null
      or e.goals+e.assists+e.yellow_cards+e.red_cards>0
      or m.man_of_match_player_key=any(skor_private.participant_keys(r.id,m.id))
      or (exists(select 1 from skor_private.guest_profiles g where g.player_id=r.id)
        and skor_private.match_has_participant_record(m.id,skor_private.participant_keys(r.id,m.id),r.id)));
$function$
;

-- Prepare Spring with zero participants; no account, membership or fee transfer.
insert into skor_private.dues_groups(name,tag,kind) select 'Spring 2027','Spring 2027','season'
 where not exists(select 1 from skor_private.dues_groups where lower(tag)='spring 2027');
revoke all on function skor_private.capture_season_roster(uuid),skor_private.season_group_sync(),skor_private.season_match_sync(),skor_private.season_link_sync(),skor_private.season_public_players(uuid),skor_private.season_public_stats(uuid) from public,anon,authenticated;
commit;
