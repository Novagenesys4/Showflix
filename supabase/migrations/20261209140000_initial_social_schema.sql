create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  pseudo text not null,
  avatar text,
  bio text not null default '',
  is_public boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint profiles_pseudo_length check (char_length(trim(pseudo)) between 2 and 24)
);

create unique index profiles_pseudo_lower_unique
  on public.profiles (lower(pseudo));

create table public.friendships (
  id uuid primary key default gen_random_uuid(),
  requester_id uuid not null references public.profiles (id) on delete cascade,
  recipient_id uuid not null references public.profiles (id) on delete cascade,
  status text not null default 'pending'
    check (status in ('pending', 'accepted')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint friendships_not_self check (requester_id <> recipient_id),
  constraint friendships_pair_unique unique (requester_id, recipient_id)
);

create index friendships_recipient_status_idx
  on public.friendships (recipient_id, status);

create table public.titles (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles (id) on delete cascade,
  data jsonb not null,
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create index titles_owner_updated_idx on public.titles (owner_id, updated_at);

create table public.shared_lists (
  id uuid primary key default extensions.gen_random_uuid(),
  owner_id uuid not null references public.profiles (id) on delete cascade,
  name text not null,
  description text not null default '',
  is_public boolean not null default true,
  share_token uuid not null default gen_random_uuid() unique,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  constraint shared_lists_name_length check (char_length(trim(name)) between 1 and 120)
);

create index shared_lists_owner_updated_idx
  on public.shared_lists (owner_id, updated_at);

create table public.shared_list_items (
  id uuid primary key default gen_random_uuid(),
  list_id uuid not null references public.shared_lists (id) on delete cascade,
  data jsonb not null,
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create index shared_list_items_list_updated_idx
  on public.shared_list_items (list_id, updated_at);

create function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger profiles_set_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

create trigger friendships_set_updated_at
before update on public.friendships
for each row execute function public.set_updated_at();

create trigger titles_set_updated_at
before update on public.titles
for each row execute function public.set_updated_at();

create trigger shared_lists_set_updated_at
before update on public.shared_lists
for each row execute function public.set_updated_at();

create trigger shared_list_items_set_updated_at
before update on public.shared_list_items
for each row execute function public.set_updated_at();

create function public.are_friends(first_user uuid, second_user uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.friendships f
    where f.status = 'accepted'
      and (
        (f.requester_id = first_user and f.recipient_id = second_user)
        or (f.requester_id = second_user and f.recipient_id = first_user)
      )
  );
$$;

revoke all on function public.are_friends(uuid, uuid) from public;
grant execute on function public.are_friends(uuid, uuid) to authenticated;

alter table public.profiles enable row level security;
alter table public.friendships enable row level security;
alter table public.titles enable row level security;
alter table public.shared_lists enable row level security;
alter table public.shared_list_items enable row level security;

create policy "Profiles are visible to their owner or public viewers"
on public.profiles for select to authenticated
using (
  id = (select auth.uid())
  or is_public
  or public.are_friends(id, (select auth.uid()))
);

create policy "Users create their own profile"
on public.profiles for insert to authenticated
with check (id = (select auth.uid()));

create policy "Users update their own profile"
on public.profiles for update to authenticated
using (id = (select auth.uid()))
with check (id = (select auth.uid()));

create policy "Participants can read friendship requests"
on public.friendships for select to authenticated
using (
  requester_id = (select auth.uid())
  or recipient_id = (select auth.uid())
);

create policy "Users send friendship requests"
on public.friendships for insert to authenticated
with check (
  requester_id = (select auth.uid())
  and status = 'pending'
);

create policy "Recipients accept friendship requests"
on public.friendships for update to authenticated
using (
  recipient_id = (select auth.uid())
  and status = 'pending'
)
with check (
  recipient_id = (select auth.uid())
  and status = 'accepted'
);

create policy "Participants remove friendship requests"
on public.friendships for delete to authenticated
using (
  requester_id = (select auth.uid())
  or recipient_id = (select auth.uid())
);

create policy "Owners and allowed friends read titles"
on public.titles for select to authenticated
using (
  deleted_at is null
  and (
    owner_id = (select auth.uid())
    or (
      exists (
        select 1 from public.profiles p
        where p.id = owner_id
          and p.is_public
      )
      and public.are_friends(owner_id, (select auth.uid()))
    )
  )
);

create policy "Users create their own titles"
on public.titles for insert to authenticated
with check (owner_id = (select auth.uid()));

create policy "Users update their own titles"
on public.titles for update to authenticated
using (owner_id = (select auth.uid()))
with check (owner_id = (select auth.uid()));

create policy "Users delete their own titles"
on public.titles for delete to authenticated
using (owner_id = (select auth.uid()));

create policy "Owners and allowed friends read shared lists"
on public.shared_lists for select to authenticated
using (
  deleted_at is null
  and (
    owner_id = (select auth.uid())
    or (is_public and public.are_friends(owner_id, (select auth.uid())))
  )
);

create policy "Users create their own shared lists"
on public.shared_lists for insert to authenticated
with check (owner_id = (select auth.uid()));

create policy "Users update their own shared lists"
on public.shared_lists for update to authenticated
using (owner_id = (select auth.uid()))
with check (owner_id = (select auth.uid()));

create policy "Users delete their own shared lists"
on public.shared_lists for delete to authenticated
using (owner_id = (select auth.uid()));

create policy "Owners and allowed viewers read shared list items"
on public.shared_list_items for select to authenticated
using (
  deleted_at is null
  and exists (
    select 1
    from public.shared_lists l
    where l.id = list_id
      and l.deleted_at is null
      and (
        l.owner_id = (select auth.uid())
        or (l.is_public and public.are_friends(l.owner_id, (select auth.uid())))
      )
  )
);

create policy "Owners create shared list items"
on public.shared_list_items for insert to authenticated
with check (
  exists (
    select 1 from public.shared_lists l
    where l.id = list_id and l.owner_id = (select auth.uid())
  )
);

create policy "Owners update shared list items"
on public.shared_list_items for update to authenticated
using (
  exists (
    select 1 from public.shared_lists l
    where l.id = list_id and l.owner_id = (select auth.uid())
  )
)
with check (
  exists (
    select 1 from public.shared_lists l
    where l.id = list_id and l.owner_id = (select auth.uid())
  )
);

create policy "Owners delete shared list items"
on public.shared_list_items for delete to authenticated
using (
  exists (
    select 1 from public.shared_lists l
    where l.id = list_id and l.owner_id = (select auth.uid())
  )
);

create function public.get_shared_list(p_share_token uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'list', to_jsonb(l) - 'share_token',
    'owner', jsonb_build_object('id', p.id, 'pseudo', p.pseudo, 'avatar', p.avatar),
    'items', coalesce(
      jsonb_agg(to_jsonb(i) - 'list_id') filter (where i.id is not null and i.deleted_at is null),
      '[]'::jsonb
    )
  )
  from public.shared_lists l
  join public.profiles p on p.id = l.owner_id
  left join public.shared_list_items i on i.list_id = l.id
  where l.share_token = p_share_token
    and l.deleted_at is null
  group by l.id, p.id;
$$;

revoke all on function public.get_shared_list(uuid) from public;
grant execute on function public.get_shared_list(uuid) to anon, authenticated;

grant select, insert, update, delete on
  public.profiles,
  public.friendships,
  public.titles,
  public.shared_lists,
  public.shared_list_items
to authenticated;

grant usage on schema public to anon, authenticated;
