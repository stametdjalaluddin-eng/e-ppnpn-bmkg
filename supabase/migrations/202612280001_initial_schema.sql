-- E-ABSENSI PPNPN BMKG Djalaluddin Gorontalo
create extension if not exists pgcrypto;

create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 employee_number text unique,
 full_name text not null,
 unit_name text,
 role text not null default 'pegawai' check (role in ('pegawai','admin')),
 is_active boolean not null default true,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);

create table if not exists public.work_shifts (
 id uuid primary key default gen_random_uuid(),
 code text not null unique,
 name text not null,
 start_time time not null,
 end_time time not null,
 crosses_midnight boolean not null default false,
 is_active boolean not null default true,
 constraint shift_time_valid check (start_time <> end_time)
);
insert into public.work_shifts(code,name,start_time,end_time,crosses_midnight) values
 ('PAGI','Shift Pagi','07:00','16:00',false),
 ('MALAM','Shift Malam','19:00','07:00',true)
on conflict(code) do update set name=excluded.name,start_time=excluded.start_time,end_time=excluded.end_time,crosses_midnight=excluded.crosses_midnight;

create table if not exists public.attendance_records (
 id uuid primary key default gen_random_uuid(),
 employee_id uuid not null references public.profiles(id) on delete restrict,
 shift_id uuid references public.work_shifts(id) on delete set null,
 work_date date not null,
 check_in_at timestamptz, check_out_at timestamptz,
 check_in_latitude double precision, check_in_longitude double precision,
 check_in_accuracy_m double precision, check_in_distance_m double precision,
 check_out_latitude double precision, check_out_longitude double precision,
 check_out_accuracy_m double precision, check_out_distance_m double precision,
 check_in_photo_path text, check_out_photo_path text,
 status text not null default 'tercatat' check(status in ('tercatat','terlambat','izin','dinas_luar','perlu_verifikasi')),
 verification_status text not null default 'pending' check(verification_status in ('pending','verified','rejected')),
 verification_note text,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
 constraint attendance_employee_workdate_unique unique(employee_id,work_date,shift_id),
 constraint checkin_coordinates_pair check ((check_in_latitude is null and check_in_longitude is null) or (check_in_latitude between -90 and 90 and check_in_longitude between -180 and 180)),
 constraint checkout_coordinates_pair check ((check_out_latitude is null and check_out_longitude is null) or (check_out_latitude between -90 and 90 and check_out_longitude between -180 and 180)),
 constraint checkout_after_checkin check(check_out_at is null or check_in_at is null or check_out_at >= check_in_at)
);
create index if not exists attendance_employee_date_idx on public.attendance_records(employee_id,work_date desc);
create index if not exists attendance_work_date_idx on public.attendance_records(work_date desc);
create index if not exists attendance_verification_idx on public.attendance_records(verification_status,work_date desc);

create table if not exists public.leave_requests (
 id uuid primary key default gen_random_uuid(),
 employee_id uuid not null references public.profiles(id) on delete restrict,
 request_type text not null check(request_type in ('izin','cuti','sakit','dinas_luar')),
 start_date date not null, end_date date not null, reason text not null, attachment_path text,
 status text not null default 'pending' check(status in ('pending','approved','rejected')),
 reviewed_by uuid references public.profiles(id) on delete set null, reviewed_at timestamptz, review_note text,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
 constraint leave_dates_valid check(end_date >= start_date)
);
create index if not exists leave_employee_dates_idx on public.leave_requests(employee_id,start_date desc);

create table if not exists public.employee_tasks (
 id uuid primary key default gen_random_uuid(),
 employee_id uuid references public.profiles(id) on delete cascade,
 title text not null, description text, due_at timestamptz,
 status text not null default 'belum_mulai' check(status in ('belum_mulai','dikerjakan','selesai')),
 created_by uuid references public.profiles(id) on delete set null,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index if not exists employee_tasks_employee_idx on public.employee_tasks(employee_id,due_at);

create table if not exists public.app_settings (
 key text primary key, value jsonb not null, description text,
 updated_by uuid references public.profiles(id) on delete set null, updated_at timestamptz not null default now()
);
insert into public.app_settings(key,value,description) values
 ('office_location','{"latitude":0.6390117,"longitude":122.8523441,"radius_m":50}'::jsonb,'Titik referensi dan radius geofence kantor'),
 ('timezone','"Asia/Makassar"'::jsonb,'Zona waktu operasional WITA'),
 ('attendance_policy','{"selfie_required":true,"gps_required":true,"qr_enabled":true}'::jsonb,'Kebijakan metode absensi')
on conflict(key) do nothing;

create or replace function public.is_admin() returns boolean language sql stable security definer set search_path=public as $$
 select exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin' and p.is_active=true);
$$;
create or replace function public.set_updated_at() returns trigger language plpgsql as $$
begin new.updated_at=now(); return new; end; $$;

do $$ declare t text; begin
 foreach t in array array['profiles','attendance_records','leave_requests','employee_tasks','app_settings'] loop
  execute format('drop trigger if exists set_updated_at on public.%I',t);
  execute format('create trigger set_updated_at before update on public.%I for each row execute function public.set_updated_at()',t);
 end loop;
end $$;

alter table public.profiles enable row level security;
alter table public.work_shifts enable row level security;
alter table public.attendance_records enable row level security;
alter table public.leave_requests enable row level security;
alter table public.employee_tasks enable row level security;
alter table public.app_settings enable row level security;

create policy "profiles_read_self_or_admin" on public.profiles for select to authenticated using(id=auth.uid() or public.is_admin());
create policy "profiles_admin_manage" on public.profiles for all to authenticated using(public.is_admin()) with check(public.is_admin());
create policy "shifts_read_authenticated" on public.work_shifts for select to authenticated using(is_active=true or public.is_admin());
create policy "shifts_admin_manage" on public.work_shifts for all to authenticated using(public.is_admin()) with check(public.is_admin());
create policy "attendance_read_self_or_admin" on public.attendance_records for select to authenticated using(employee_id=auth.uid() or public.is_admin());
-- No client-side attendance write policy: implement trusted Edge Functions to validate server time, shift, GPS and selfie.
create policy "leave_read_self_or_admin" on public.leave_requests for select to authenticated using(employee_id=auth.uid() or public.is_admin());
create policy "leave_employee_create" on public.leave_requests for insert to authenticated with check(employee_id=auth.uid());
create policy "leave_admin_review" on public.leave_requests for update to authenticated using(public.is_admin()) with check(public.is_admin());
create policy "tasks_read_assigned_or_admin" on public.employee_tasks for select to authenticated using(employee_id=auth.uid() or public.is_admin());
create policy "tasks_admin_manage" on public.employee_tasks for all to authenticated using(public.is_admin()) with check(public.is_admin());
create policy "settings_read_authenticated" on public.app_settings for select to authenticated using(true);
create policy "settings_admin_manage" on public.app_settings for all to authenticated using(public.is_admin()) with check(public.is_admin());

insert into storage.buckets(id,name,public) values('attendance-private','attendance-private',false)
on conflict(id) do update set public=false;
create policy "attendance_photos_read_owner_or_admin" on storage.objects for select to authenticated
using(bucket_id='attendance-private' and ((storage.foldername(name))[1]=auth.uid()::text or public.is_admin()));
create policy "attendance_photos_upload_owner" on storage.objects for insert to authenticated
with check(bucket_id='attendance-private' and (storage.foldername(name))[1]=auth.uid()::text);

comment on table public.attendance_records is 'Attendance evidence; production writes must use a trusted server-side function.';
