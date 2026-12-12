begin;

-- Strip role annotations only at name boundaries. A bare surname such as Guest
-- and names containing these letters (Temple, Gueston) are kept.
create function skor_private.regular_roster_name(input_name text)
returns text language plpgsql immutable strict set search_path = '' as $$
declare
  candidate text := btrim(input_name);
  previous text;
  role_word constant text := '(?:guest|temp)(?:\s*/\s*(?:guest|temp))?';
  enclosed constant text := '(?:\(\s*' || role_word || '\s*\)|\[\s*' || role_word || '\s*\])';
  separator constant text := '\s*[-–—·:|]\s*';
begin
  loop
    previous := candidate;
    if candidate ~* ('^' || role_word || '$') then return null; end if;
    candidate := regexp_replace(candidate, '^(?:' || enclosed || '(?:' || separator || ')?|' || role_word || separator || ')\s*', '', 'i');
    candidate := regexp_replace(candidate, '\s*(?:(?:' || separator || ')?' || enclosed || '|' || separator || role_word || ')$', '', 'i');
    -- Unpunctuated TEMP is also a conventional staff-entered marker.
    candidate := regexp_replace(candidate, '^(?:temp|guest\s*/\s*temp|temp\s*/\s*guest)\s+|\s+(?:temp|guest\s*/\s*temp|temp\s*/\s*guest)
    candidate := btrim(candidate);
    exit when candidate = previous;
  end loop;
  return nullif(candidate, '');
end $$;

create function skor_private.clean_promoted_roster_names()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  new.full_name := skor_private.regular_roster_name(new.full_name);
  new.preferred_name := skor_private.regular_roster_name(new.preferred_name);
  if new.full_name is null then
    raise exception 'Edit the guest profile and enter the player’s full name before joining the regular roster.';
  end if;
  return new;
end $$;

revoke all on function skor_private.regular_roster_name(text), skor_private.clean_promoted_roster_names() from public, anon, authenticated;

create trigger clean_names_on_roster_promotion
before update of is_guest on public.team_roster
for each row when (old.is_guest and not new.is_guest)
execute function skor_private.clean_promoted_roster_names();

commit;
, '', 'gi');
    candidate := btrim(candidate);
    exit when candidate = previous;
  end loop;
  return nullif(candidate, '');
end $$;

create function skor_private.clean_promoted_roster_names()
returns trigger language plpgsql set search_path = '' as $$
begin
  new.full_name := skor_private.regular_roster_name(new.full_name);
  new.preferred_name := skor_private.regular_roster_name(new.preferred_name);
  if new.full_name is null then
    raise exception 'Edit the guest profile and enter the player’s full name before joining the regular roster.';
  end if;
  return new;
end $$;

revoke all on function skor_private.regular_roster_name(text), skor_private.clean_promoted_roster_names() from public, anon, authenticated;

create trigger clean_names_on_roster_promotion
before update of is_guest on public.team_roster
for each row when (old.is_guest and not new.is_guest)
execute function skor_private.clean_promoted_roster_names();

commit;
