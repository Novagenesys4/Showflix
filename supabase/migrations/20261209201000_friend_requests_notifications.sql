-- Fiabilise la réception des demandes d'ami et active les notifications
-- temps réel.
--
-- 1. Les participants à une demande d'ami en attente peuvent lire le profil de
--    l'autre (l'acceptation est couverte par `are_friends`).
-- 2. `list_my_friendships` renvoie en une seule requête les amitiés de
--    l'utilisateur connecté et le profil de l'autre participant. Cela évite
--    qu'une politique RLS trop stricte sur `profiles` fasse disparaître les
--    demandes reçues.
-- 3. La table `friendships` est ajoutée à la publication Realtime pour que
--    l'application reçoive les demandes instantanément.

drop policy if exists "Profiles are visible to owners friends and request participants"
on public.profiles;

create policy "Profiles are visible to owners friends and request participants"
on public.profiles for select to authenticated
using (
  id = (select auth.uid())
  or is_public
  or public.are_friends(id, (select auth.uid()))
  or exists (
    select 1
    from public.friendships f
    where f.status = 'pending'
      and (
        (f.requester_id = id and f.recipient_id = (select auth.uid()))
        or (f.recipient_id = id and f.requester_id = (select auth.uid()))
      )
  )
);

create or replace function public.list_my_friendships()
returns table (
  id uuid,
  requester_id uuid,
  recipient_id uuid,
  status text,
  created_at timestamptz,
  updated_at timestamptz,
  other_id uuid,
  other_pseudo text,
  other_avatar text,
  other_bio text,
  other_is_public boolean,
  other_created_at timestamptz
)
language sql
stable
security definer
set search_path = ''
as $$
  select
    f.id,
    f.requester_id,
    f.recipient_id,
    f.status,
    f.created_at,
    f.updated_at,
    p.id,
    p.pseudo,
    p.avatar,
    case
      when p.is_public or public.are_friends(p.id, auth.uid()) then p.bio
      else ''
    end,
    p.is_public,
    p.created_at
  from public.friendships f
  join public.profiles p
    on p.id = case
      when f.requester_id = auth.uid() then f.recipient_id
      else f.requester_id
    end
  where auth.uid() is not null
    and (f.requester_id = auth.uid() or f.recipient_id = auth.uid());
$$;

revoke all on function public.list_my_friendships() from public;
grant execute on function public.list_my_friendships() to authenticated;

do $$
begin
  if exists (
    select 1 from pg_publication where pubname = 'supabase_realtime'
  ) and not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'friendships'
  ) then
    execute 'alter publication supabase_realtime add table public.friendships';
  end if;
end
$$;
