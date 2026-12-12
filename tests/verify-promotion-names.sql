-- Exercise the same UPDATE issued by the captain promotion RPC.
begin;
do $$
declare
  player uuid := gen_random_uuid();
  saved public.team_roster%rowtype;
begin
  insert into public.team_roster(id,player_key,full_name,preferred_name,is_guest)
  values(player,'fixture-promoted-name','[TEMP] Anne-Marie Guest · Guest / TEMP','Annie - TEMP (Guest)',true);
  update public.team_roster set is_guest=false where id=player returning * into strict saved;
  if saved.full_name is distinct from 'Anne-Marie Guest' or saved.preferred_name is distinct from 'Annie' then raise exception 'promotion did not clean both names'; end if;
  if saved.player_key <> 'fixture-promoted-name' then raise exception 'identity changed'; end if;
  update public.team_roster set is_guest=false where id=player;
  if skor_private.regular_roster_name('Temple Guest') is distinct from 'Temple Guest' or skor_private.regular_roster_name('Casey Guest/TEMP') is distinct from 'Casey' or skor_private.regular_roster_name('TEMP') is not null then raise exception 'name boundary or fallback regression'; end if;
  update public.team_roster set is_guest=true,full_name='(TEMP)' where id=player;
  begin
    update public.team_roster set is_guest=false where id=player;
    raise exception 'empty name allowed' using errcode='23514';
  exception when raise_exception then
    if sqlerrm not like 'Edit the guest profile%' then raise; end if;
  end;
  if not (select is_guest from public.team_roster where id=player) then raise exception 'invalid promotion persisted'; end if;
end $$;
rollback;
