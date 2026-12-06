-- Run once in Supabase → SQL Editor
create extension if not exists pgcrypto;
create table if not exists rooms(
  name text primary key check (name ~ '^[a-z0-9-]{3,24}$'),
  host uuid not null, key uuid not null default gen_random_uuid(),
  pw text, created timestamptz default now());
alter table rooms enable row level security;      -- no policies: table is only reachable via the functions below
create or replace function create_room(n text, p text) returns table(host uuid, key uuid)
language plpgsql security definer set search_path=public,extensions as $$
begin
  if auth.uid() is null then raise exception 'login required'; end if;
  delete from rooms where created < now() - interval '2 days';
  insert into rooms(name,host,pw) values(lower(n),auth.uid(),case when coalesce(p,'')<>'' then crypt(p,gen_salt('bf')) end);
  return query select r.host,r.key from rooms r where r.name=lower(n);
exception when unique_violation then raise exception 'That room name is taken';
end $$;
create or replace function join_room(n text, p text) returns table(host uuid, key uuid)
language plpgsql security definer set search_path=public,extensions as $$
declare r rooms;
begin
  if auth.uid() is null then raise exception 'login required'; end if;
  select * into r from rooms where name=lower(n);
  if not found then raise exception 'Room not found'; end if;
  if r.pw is not null and crypt(coalesce(p,''),r.pw)<>r.pw then raise exception 'Wrong password'; end if;
  return query select r.host,r.key;
end $$;
grant execute on function create_room(text,text), join_room(text,text) to authenticated;
