create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null check (char_length(display_name) between 2 and 40),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.media_entries (
  id bigint generated always as identity primary key,
  owner_id uuid not null references public.profiles (id) on delete cascade,
  title text not null check (char_length(trim(title)) between 1 and 120),
  media_type text not null check (media_type in ('anime', 'manga')),
  created_at timestamptz not null default now()
);

create table if not exists public.user_media_status (
  media_entry_id bigint not null references public.media_entries (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  in_list boolean not null default false,
  is_favorite boolean not null default false,
  tier text check (tier in ('S', 'A', 'B', 'C', 'D')),
  updated_at timestamptz not null default now(),
  primary key (media_entry_id, user_id)
);

create table if not exists public.media_comments (
  id bigint generated always as identity primary key,
  media_entry_id bigint not null references public.media_entries (id) on delete cascade,
  author_id uuid not null references public.profiles (id) on delete cascade,
  body text not null check (char_length(trim(body)) between 1 and 1000),
  created_at timestamptz not null default now()
);

create table if not exists public.comment_likes (
  comment_id bigint not null references public.media_comments (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (comment_id, user_id)
);

create index if not exists media_entries_created_at_idx
  on public.media_entries (created_at desc);
create index if not exists media_entries_owner_id_idx
  on public.media_entries (owner_id);
create unique index if not exists media_entries_owner_title_uidx
  on public.media_entries (owner_id, media_type, lower(trim(title)));
create index if not exists user_media_status_user_id_idx
  on public.user_media_status (user_id);
create index if not exists media_comments_entry_created_at_idx
  on public.media_comments (media_entry_id, created_at desc);

grant usage on schema public to authenticated;
grant select, insert on public.profiles to authenticated;
grant update (display_name, updated_at) on public.profiles to authenticated;
grant select, insert, delete on public.media_entries to authenticated;
grant select, insert, update, delete on public.user_media_status to authenticated;
grant select, insert, update, delete on public.media_comments to authenticated;
grant select, insert, delete on public.comment_likes to authenticated;

alter table public.profiles enable row level security;
alter table public.media_entries enable row level security;
alter table public.user_media_status enable row level security;
alter table public.media_comments enable row level security;
alter table public.comment_likes enable row level security;

drop policy if exists "Authenticated users can view profiles"
  on public.profiles;
create policy "Authenticated users can view profiles"
  on public.profiles for select to authenticated
  using (true);

drop policy if exists "Users can create their own profile"
  on public.profiles;
create policy "Users can create their own profile"
  on public.profiles for insert to authenticated
  with check (id = (select auth.uid()));

drop policy if exists "Users can update their own profile"
  on public.profiles;
create policy "Users can update their own profile"
  on public.profiles for update to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

drop policy if exists "Authenticated users can view media entries"
  on public.media_entries;
create policy "Authenticated users can view media entries"
  on public.media_entries for select to authenticated
  using (true);

drop policy if exists "Users can add their own media entries"
  on public.media_entries;
create policy "Users can add their own media entries"
  on public.media_entries for insert to authenticated
  with check (owner_id = (select auth.uid()));

drop policy if exists "Users can delete their own media entries"
  on public.media_entries;
create policy "Users can delete their own media entries"
  on public.media_entries for delete to authenticated
  using (owner_id = (select auth.uid()));

drop policy if exists "Users can view their own media status"
  on public.user_media_status;
create policy "Users can view their own media status"
  on public.user_media_status for select to authenticated
  using (user_id = (select auth.uid()));

drop policy if exists "Users can create their own media status"
  on public.user_media_status;
create policy "Users can create their own media status"
  on public.user_media_status for insert to authenticated
  with check (user_id = (select auth.uid()));

drop policy if exists "Users can update their own media status"
  on public.user_media_status;
create policy "Users can update their own media status"
  on public.user_media_status for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

drop policy if exists "Users can delete their own media status"
  on public.user_media_status;
create policy "Users can delete their own media status"
  on public.user_media_status for delete to authenticated
  using (user_id = (select auth.uid()));

drop policy if exists "Authenticated users can view comments"
  on public.media_comments;
create policy "Authenticated users can view comments"
  on public.media_comments for select to authenticated
  using (true);

drop policy if exists "Users can add comments as themselves"
  on public.media_comments;
create policy "Users can add comments as themselves"
  on public.media_comments for insert to authenticated
  with check (author_id = (select auth.uid()));

drop policy if exists "Users can edit their own comments"
  on public.media_comments;
create policy "Users can edit their own comments"
  on public.media_comments for update to authenticated
  using (author_id = (select auth.uid()))
  with check (author_id = (select auth.uid()));

drop policy if exists "Users can delete their own comments"
  on public.media_comments;
create policy "Users can delete their own comments"
  on public.media_comments for delete to authenticated
  using (author_id = (select auth.uid()));

drop policy if exists "Authenticated users can view comment likes"
  on public.comment_likes;
create policy "Authenticated users can view comment likes"
  on public.comment_likes for select to authenticated
  using (true);

drop policy if exists "Users can like comments as themselves"
  on public.comment_likes;
create policy "Users can like comments as themselves"
  on public.comment_likes for insert to authenticated
  with check (user_id = (select auth.uid()));

drop policy if exists "Users can remove their own comment likes"
  on public.comment_likes;
create policy "Users can remove their own comment likes"
  on public.comment_likes for delete to authenticated
  using (user_id = (select auth.uid()));

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, display_name)
  values (
    new.id,
    coalesce(
      nullif(trim(new.raw_user_meta_data ->> 'display_name'), ''),
      nullif(split_part(coalesce(new.email, ''), '@', 1), ''),
      'Anime Generation'
    )
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();
