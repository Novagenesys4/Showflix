alter table public.shared_list_items
  add column if not exists added_at timestamptz not null default now();
