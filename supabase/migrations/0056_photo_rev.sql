-- 0056: A small counter that goes up whenever someone's photo changes. The app uses it to download a photo only when it has really
-- changed, instead of every photo again each time the staff list refreshes (this was most of the data the app sent out). Run after 0055.

alter table public.employees add column if not exists photo_rev integer not null default 0;
update public.employees set photo_rev = 1 where photo <> '' and photo_rev = 0;

create or replace function public.employees_photo_rev()
returns trigger language plpgsql as $$
begin
  if tg_op = 'INSERT' then
    new.photo_rev := case when coalesce(new.photo, '') <> '' then 1 else 0 end;
  elsif new.photo is distinct from old.photo then
    new.photo_rev := old.photo_rev + 1;
  else
    new.photo_rev := old.photo_rev;
  end if;
  return new;
end;
$$;
drop trigger if exists employees_photo_rev on public.employees;
create trigger employees_photo_rev before insert or update on public.employees for each row execute function public.employees_photo_rev();
