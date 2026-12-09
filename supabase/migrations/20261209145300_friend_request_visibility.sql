drop policy "Profiles are visible to their owner or public viewers"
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
