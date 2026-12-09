create or replace function public.search_profiles_by_pseudo(p_query text)
returns table (
  id uuid,
  pseudo text,
  avatar text,
  bio text,
  is_public boolean,
  created_at timestamptz
)
language sql
stable
security definer
set search_path = ''
as $$
  select
    p.id,
    p.pseudo,
    p.avatar,
    case
      when p.is_public or public.are_friends(p.id, auth.uid()) then p.bio
      else ''
    end,
    p.is_public,
    p.created_at
  from public.profiles p
  where auth.uid() is not null
    and char_length(trim(coalesce(p_query, ''))) between 2 and 24
    and p.id <> auth.uid()
    and left(lower(p.pseudo), char_length(trim(p_query))) =
        lower(trim(p_query))
  order by lower(p.pseudo)
  limit 20;
$$;

revoke all on function public.search_profiles_by_pseudo(text) from public;
grant execute on function public.search_profiles_by_pseudo(text) to authenticated;
