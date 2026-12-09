alter table public.titles
  add column if not exists client_updated_at timestamptz not null default now();

alter table public.shared_lists
  add column if not exists client_updated_at timestamptz not null default now();

alter table public.shared_list_items
  add column if not exists client_updated_at timestamptz not null default now();

drop policy "Owners and allowed friends read titles" on public.titles;
create policy "Owners and allowed friends read titles"
on public.titles for select to authenticated
using (
  owner_id = (select auth.uid())
  or (
    deleted_at is null
    and exists (
      select 1 from public.profiles p
      where p.id = owner_id
        and p.is_public
    )
    and public.are_friends(owner_id, (select auth.uid()))
  )
);

drop policy "Owners and allowed friends read shared lists"
on public.shared_lists;
create policy "Owners and allowed friends read shared lists"
on public.shared_lists for select to authenticated
using (
  owner_id = (select auth.uid())
  or (
    deleted_at is null
    and is_public
    and public.are_friends(owner_id, (select auth.uid()))
  )
);

drop policy "Owners and allowed viewers read shared list items"
on public.shared_list_items;
create policy "Owners and allowed viewers read shared list items"
on public.shared_list_items for select to authenticated
using (
  exists (
    select 1 from public.shared_lists l
    where l.id = list_id
      and (
        l.owner_id = (select auth.uid())
        or (
          public.shared_list_items.deleted_at is null
          and l.deleted_at is null
          and l.is_public
          and public.are_friends(l.owner_id, (select auth.uid()))
        )
      )
  )
);
