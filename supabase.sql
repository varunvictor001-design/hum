-- Run the whole file in Supabase → SQL Editor (safe to run again on an existing project)
create extension if not exists pgcrypto;
create table if not exists rooms(
  name text primary key check (name ~ '^[a-z0-9-]{3,24}$'),
  host uuid not null, key uuid not null default gen_random_uuid(),
  pw text, created timestamptz default now());
create table if not exists room_members(
  room text not null references rooms(name) on delete cascade,
  uid uuid not null, seen timestamptz not null default now(),
  primary key (room, uid));
alter table rooms enable row level security;          -- no policies: only the functions below can touch these tables
alter table room_members enable row level security;

-- A room is "alive" while at least one member has checked in during the last 5 minutes.
create or replace function create_room(n text, p text) returns table(host uuid, key uuid)
language plpgsql security definer set search_path=public,extensions as $$
begin
  if auth.uid() is null then raise exception 'login required'; end if;
  delete from rooms r where r.name=lower(n)
    and not exists (select 1 from room_members m where m.room=r.name and m.seen > now() - interval '5 minutes');
  insert into rooms(name,host,pw) values(lower(n),auth.uid(),case when coalesce(p,'')<>'' then crypt(p,gen_salt('bf')) end);
  insert into room_members(room,uid) values(lower(n),auth.uid());
  return query select r.host,r.key from rooms r where r.name=lower(n);
exception when unique_violation then raise exception 'That room name is taken';
end $$;

create or replace function join_room(n text, p text) returns table(host uuid, key uuid)
language plpgsql security definer set search_path=public,extensions as $$
declare r rooms;
begin
  if auth.uid() is null then raise exception 'login required'; end if;
  delete from rooms x where x.name=lower(n)
    and not exists (select 1 from room_members m where m.room=x.name and m.seen > now() - interval '5 minutes');
  select * into r from rooms where name=lower(n);
  if not found then raise exception 'Room not found'; end if;
  -- someone already in the room (a page refresh) is not asked for the password again
  if r.pw is not null and not exists (select 1 from room_members m where m.room=r.name and m.uid=auth.uid())
     and crypt(coalesce(p,''),r.pw)<>r.pw then raise exception 'Wrong password'; end if;
  insert into room_members(room,uid) values(r.name,auth.uid()) on conflict (room,uid) do update set seen=now();
  return query select r.host,r.key;
end $$;

create or replace function touch_room(n text) returns void
language sql security definer set search_path=public as $$
  update room_members set seen=now() where room=lower(n) and uid=auth.uid(); $$;

create or replace function leave_room(n text) returns void
language plpgsql security definer set search_path=public as $$
begin
  delete from room_members where room=lower(n) and uid=auth.uid();
  delete from rooms r where r.name=lower(n)
    and not exists (select 1 from room_members m where m.room=r.name and m.seen > now() - interval '5 minutes');
end $$;

grant execute on function create_room(text,text), join_room(text,text), touch_room(text), leave_room(text) to authenticated;
