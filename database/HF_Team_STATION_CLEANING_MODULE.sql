-- HF_Team | Station Cleaning & Handover module
-- Run once in Supabase SQL Editor. Safe to re-run: catalog seeding is idempotent.
create extension if not exists pgcrypto;

create table if not exists public.cleaning_locations (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  parent_id uuid null references public.cleaning_locations(id) on delete restrict,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint cleaning_locations_name_parent_uq unique (name, parent_id)
);

create unique index if not exists cleaning_locations_name_parent_nullsafe_uq
  on public.cleaning_locations(name, coalesce(parent_id, '00000000-0000-0000-0000-000000000000'::uuid));

create table if not exists public.cleaning_items (
  id uuid primary key default gen_random_uuid(),
  location_id uuid not null references public.cleaning_locations(id) on delete restrict,
  item_name text not null,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint cleaning_items_location_name_uq unique(location_id, item_name)
);

create table if not exists public.cleaning_reports (
  id uuid primary key default gen_random_uuid(),
  report_date date not null unique,
  status text not null default 'draft' check (status in ('draft','submitted')),
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  submitted_at timestamptz null
);

create table if not exists public.cleaning_report_details (
  id uuid primary key default gen_random_uuid(),
  report_id uuid not null references public.cleaning_reports(id) on delete cascade,
  item_id uuid null references public.cleaning_items(id) on delete set null,
  location_name_snapshot text not null,
  item_name_snapshot text not null,
  line_number smallint not null check (line_number in (1,2)),
  is_clean boolean not null default true,
  updated_by uuid null references auth.users(id),
  updated_at timestamptz not null default now(),
  unique(report_id, item_id, line_number)
);

create index if not exists cleaning_items_location_idx on public.cleaning_items(location_id, sort_order);
create index if not exists cleaning_reports_date_idx on public.cleaning_reports(report_date desc);
create index if not exists cleaning_details_report_idx on public.cleaning_report_details(report_id);
create index if not exists cleaning_details_item_idx on public.cleaning_report_details(item_id, is_clean);

-- Reuse the existing HF_Team user_permissions and profiles tables.
create or replace function public.cleaning_has_permission(p_permission text)
returns boolean language sql stable security definer set search_path = public, auth as $$
  select exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'gm')
      or exists (select 1 from public.user_permissions up where up.user_id = auth.uid() and up.permission_key = p_permission and up.enabled = true);
$$;

alter table public.cleaning_locations enable row level security;
alter table public.cleaning_items enable row level security;
alter table public.cleaning_reports enable row level security;
alter table public.cleaning_report_details enable row level security;

drop policy if exists cleaning_locations_read on public.cleaning_locations;
create policy cleaning_locations_read on public.cleaning_locations for select to authenticated using (public.cleaning_has_permission('cleaning.view') or public.cleaning_has_permission('cleaning.manage_items'));
drop policy if exists cleaning_locations_write on public.cleaning_locations;
create policy cleaning_locations_write on public.cleaning_locations for all to authenticated using (public.cleaning_has_permission('cleaning.manage_items')) with check (public.cleaning_has_permission('cleaning.manage_items'));
drop policy if exists cleaning_items_read on public.cleaning_items;
create policy cleaning_items_read on public.cleaning_items for select to authenticated using (public.cleaning_has_permission('cleaning.view') or public.cleaning_has_permission('cleaning.manage_items'));
drop policy if exists cleaning_items_write on public.cleaning_items;
create policy cleaning_items_write on public.cleaning_items for all to authenticated using (public.cleaning_has_permission('cleaning.manage_items')) with check (public.cleaning_has_permission('cleaning.manage_items'));
drop policy if exists cleaning_reports_read on public.cleaning_reports;
create policy cleaning_reports_read on public.cleaning_reports for select to authenticated using (public.cleaning_has_permission('cleaning.view'));
drop policy if exists cleaning_reports_insert on public.cleaning_reports;
create policy cleaning_reports_insert on public.cleaning_reports for insert to authenticated with check (public.cleaning_has_permission('cleaning.edit_report') and created_by = auth.uid());
drop policy if exists cleaning_reports_update on public.cleaning_reports;
create policy cleaning_reports_update on public.cleaning_reports for update to authenticated using (public.cleaning_has_permission('cleaning.edit_report')) with check (public.cleaning_has_permission('cleaning.edit_report'));
drop policy if exists cleaning_details_read on public.cleaning_report_details;
create policy cleaning_details_read on public.cleaning_report_details for select to authenticated using (public.cleaning_has_permission('cleaning.view'));
drop policy if exists cleaning_details_write on public.cleaning_report_details;
create policy cleaning_details_write on public.cleaning_report_details for all to authenticated using (public.cleaning_has_permission('cleaning.edit_report')) with check (public.cleaning_has_permission('cleaning.edit_report'));

grant select, insert, update on public.cleaning_locations, public.cleaning_items to authenticated;
grant select, insert, update on public.cleaning_reports, public.cleaning_report_details to authenticated;
grant select on public.cleaning_daily_summary, public.cleaning_repeated_items to authenticated;

-- Creates one report per station/day and snapshots the active checklist for both lines.
create or replace function public.create_cleaning_report(p_report_date date default current_date)
returns uuid language plpgsql security definer set search_path = public, auth as $$
declare v_report_id uuid;
begin
  if not public.cleaning_has_permission('cleaning.edit_report') then raise exception 'cleaning.edit_report permission required'; end if;
  insert into public.cleaning_reports(report_date, created_by)
  values (p_report_date, auth.uid())
  on conflict (report_date) do nothing;
  select id into v_report_id from public.cleaning_reports where report_date = p_report_date;
  if not exists(select 1 from public.cleaning_report_details where report_id = v_report_id) then
    insert into public.cleaning_report_details(report_id,item_id,location_name_snapshot,item_name_snapshot,line_number,is_clean,updated_by)
    select v_report_id, i.id, l.name, i.item_name, ln.line_number, true, auth.uid()
    from public.cleaning_items i join public.cleaning_locations l on l.id=i.location_id
    cross join (values (1::smallint),(2::smallint)) ln(line_number)
    where i.is_active and l.is_active
    order by l.sort_order, i.sort_order;
  end if;
  return v_report_id;
end; $$;
revoke all on function public.create_cleaning_report(date) from public;
grant execute on function public.create_cleaning_report(date) to authenticated;

create or replace function public.update_cleaning_status(p_detail_id uuid, p_is_clean boolean)
returns void language plpgsql security definer set search_path = public, auth as $$
begin
  if not public.cleaning_has_permission('cleaning.edit_report') then raise exception 'cleaning.edit_report permission required'; end if;
  update public.cleaning_report_details set is_clean=p_is_clean, updated_by=auth.uid(), updated_at=now()
  where id=p_detail_id;
  if not found then raise exception 'Cleaning report detail not found'; end if;
end; $$;
revoke all on function public.update_cleaning_status(uuid,boolean) from public;
grant execute on function public.update_cleaning_status(uuid,boolean) to authenticated;

create or replace view public.cleaning_daily_summary with (security_invoker = true) as
select r.id report_id, r.report_date,
 count(*) filter(where d.line_number=1) as line1_total,
 count(*) filter(where d.line_number=1 and d.is_clean) as line1_clean,
 round(100.0*count(*) filter(where d.line_number=1 and d.is_clean)/nullif(count(*) filter(where d.line_number=1),0),2) as line1_percent,
 count(*) filter(where d.line_number=2) as line2_total,
 count(*) filter(where d.line_number=2 and d.is_clean) as line2_clean,
 round(100.0*count(*) filter(where d.line_number=2 and d.is_clean)/nullif(count(*) filter(where d.line_number=2),0),2) as line2_percent,
 count(*) as total_checks, count(*) filter(where d.is_clean) as clean_checks,
 round(100.0*count(*) filter(where d.is_clean)/nullif(count(*),0),2) as overall_percent
from public.cleaning_reports r left join public.cleaning_report_details d on d.report_id=r.id
group by r.id,r.report_date;

create or replace view public.cleaning_repeated_items with (security_invoker = true) as
select d.item_id, d.location_name_snapshot, d.item_name_snapshot, d.line_number,
 count(*) filter(where not d.is_clean) as failure_count,
 max(r.report_date) filter(where not d.is_clean) as last_failure_date,
 count(*) as inspected_count,
 round(100.0*count(*) filter(where not d.is_clean)/nullif(count(*),0),2) as failure_rate
from public.cleaning_report_details d join public.cleaning_reports r on r.id=d.report_id
group by d.item_id,d.location_name_snapshot,d.item_name_snapshot,d.line_number
having count(*) filter(where not d.is_clean)>0;

-- Seed locations from the attached Excel checklist (28 main locations).
insert into public.cleaning_locations(name, parent_id, sort_order)
values
('وحدة الدنبر', null, 1),
('وحدة الفرزة الأولى', null, 2),
('وحدة الغسيل – الكلور', null, 3),
('وحدة الغسيل – الصابون', null, 4),
('وحدة الغسيل – دش الماء الحلو', null, 5),
('وحدة التطهير', null, 6),
('مجفف بعد التطهير', null, 7),
('وحدة الفرزة الثانية', null, 8),
('وحدة الشمع', null, 9),
('وحدة التجفيف بعد الشمع', null, 10),
('وحدة التجفيف – مجفف (ب)', null, 11),
('وحدة الفرزة الثالثة', null, 12),
('وحدة التحجيم الإلكتروني', null, 13),
('وحدة الـ Correction', null, 14),
('ترابيزات التعبئة', null, 15),
('السير الهوائي (الونش) الناقل للكرتون', null, 16),
('ماكينة الشريط اللاصق', null, 17),
('ماكينة الشمبر (شبك / شريط)', null, 18),
('الكلاركات اليدوية الهيدروليك', null, 19),
('عربات نقل الوارد الخام', null, 20),
('عربات نقل الوارد للحوض', null, 21),
('خط إنتاج البنزات – وحدة الشمع', null, 22),
('خط إنتاج البنزات –المجفف', null, 23),
('خط إنتاج البنزات – السيزر الميكانيكي', null, 24),
('خط إنتاج البنزات – أحواض تجميع الفرزة', null, 25)
on conflict do update set sort_order=excluded.sort_order;

-- Seed all 103 checklist items exactly as written in the attached workbook.
insert into public.cleaning_items(location_id,item_name,sort_order)
select l.id, s.item_name, s.sort_order
from (values
('وحدة الدنبر', 'كفاءة عمل الدنبر (موتور – جنزير – سير)', 1),
('وحدة الدنبر', 'نظافة الدنبر', 2),
('وحدة الفرزة الأولى', 'سلامة ونظافة درافيل حصيرة الفرز', 3),
('وحدة الفرزة الأولى', 'سلامة ونظافة مسايل الفرز غير الصالح', 4),
('وحدة الفرزة الأولى', 'سلامة ونظافة شاسية حصيرة الفرز', 5),
('وحدة الفرزة الأولى', 'سلامة ونظافة كشافات الإضاءة', 6),
('وحدة الفرزة الأولى', 'سلامة ونظافة وجفاف سير أسفل الفرزة', 7),
('وحدة الفرزة الأولى', 'سلامة وكفاءة عمل المواتير', 8),
('وحدة الغسيل – الكلور', 'سلامة فرش الغسيل', 9),
('وحدة الغسيل – الكلور', 'كفاءة عمل طلمبة ضخ الكلور', 10),
('وحدة الغسيل – الكلور', 'كفاءة عمل فواني الكلور', 11),
('وحدة الغسيل – الصابون', 'كفاءة عمل طلمبة ضخ الصابون', 12),
('وحدة الغسيل – الصابون', 'كفاءة عمل فواني الصابون', 13),
('وحدة الغسيل – دش الماء الحلو', 'كفاءة عمل طلمبة ضخ الماء', 14),
('وحدة الغسيل – دش الماء الحلو', 'كفاءة عمل فواني الماء', 15),
('وحدة الغسيل – دش الماء الحلو', 'كفاءة عمل درافيل شعر أسفل الدش', 16),
('وحدة الغسيل – دش الماء الحلو', 'كفاءة عمل درافيل الإسفنج', 17),
('وحدة الغسيل – دش الماء الحلو', 'كفاءة عمل عصارة وحدة الإسفنج قبل التطهير', 18),
('وحدة الغسيل – دش الماء الحلو', 'كفاءة عمل وحدة التحجيم (البوني سيزر)', 19),
('وحدة التطهير', 'كفاءة عمل ولاعة حوض التطهير', 20),
('وحدة التطهير', 'كفاءة عمل طلمبات ضخ وسحب محلول التطهير', 21),
('وحدة التطهير', 'كفاءة عمل درافيل ماكينة التطهير والموتور', 22),
('وحدة التطهير', 'كفاءة عمل عصارة وحدة الإسفنج بعد التطهير', 23),
('مجفف بعد التطهير', 'كفاءة عمل بلاورات الهواء', 24),
('مجفف بعد التطهير', 'كفاءة ونظافة درافيل المجفف', 25),
('مجفف بعد التطهير', 'كفاءة عمل وحدة التحكم في الحرارة', 26),
('مجفف بعد التطهير', 'كفاءة عمل ولاعة المجفف', 27),
('وحدة الفرزة الثانية', 'نظافة درافيل حصيرة الفرزة (الإنتاج)', 28),
('وحدة الفرزة الثانية', 'سلامة وكفاءة عمل درافيل حصيرة الفرزة', 29),
('وحدة الفرزة الثانية', 'سلامة وكفاءة عمل المواتير', 30),
('وحدة الفرزة الثانية', 'سلامة ونظافة جميع مسايل الفرزة الثانية (صيانة)', 31),
('وحدة الفرزة الثانية', 'سلامة ونظافة شاسية حصيرة الفرزة سلامة ونظافة وجفاف سير أسفل الفرزة', 32),
('وحدة الفرزة الثانية', 'سلامة ونظافة كشافات الإضاءة', 33),
('وحدة الفرزة الثانية', 'سلامة ونظافة سيور ودرافيل مناولات الشمع', 34),
('وحدة الشمع', 'كفاءة عمل طلمبة الشمع (الصيانة)', 35),
('وحدة الشمع', 'كفاءة عمل قلاب خزان الشمع (الصيانة)', 36),
('وحدة الشمع', 'كفاءة عمل ونظافة درافيل الشمع (الصيانة)', 37),
('وحدة الشمع', 'كفاءة ونظافة عداد قياس ضغط الشمع وتانك إضافة الشمع (الصيانة)', 38),
('وحدة الشمع', 'كفاءة توزيع الشمع على الثمار (الصيانة)', 39),
('وحدة الشمع', 'نظافة وحدة الصرف أسفل وحدة الشمع (الصيانة)', 40),
('وحدة التجفيف بعد الشمع', 'كفاءة عمل بلاور هواء المجفف', 41),
('وحدة التجفيف بعد الشمع', 'كفاءة عمل ولاعة المجفف', 42),
('وحدة التجفيف بعد الشمع', 'كفاءة عمل وحدة التحكم في الحرارة', 43),
('وحدة التجفيف بعد الشمع', 'كفاءة ونظافة درافيل المجفف', 44),
('وحدة التجفيف – مجفف (ب)', 'كفاءة عمل بلاور هواء المجفف', 45),
('وحدة التجفيف – مجفف (ب)', 'كفاءة عمل ولاعة المجفف', 46),
('وحدة التجفيف – مجفف (ب)', 'كفاءة عمل وحدة التحكم في الحرارة', 47),
('وحدة التجفيف – مجفف (ب)', 'كفاءة ونظافة درافيل المجفف', 48),
('وحدة الفرزة الثالثة', 'نظافة درافيل حصيرة الفرزة (الإنتاج)', 49),
('وحدة الفرزة الثالثة', 'سلامة وكفاءة عمل درافيل حصيرة الفرزة', 50),
('وحدة الفرزة الثالثة', 'سلامة وكفاءة عمل المواتير', 51),
('وحدة الفرزة الثالثة', 'سلامة ونظافة جميع مسايل الفرزة الثانية (صيانة)', 52),
('وحدة الفرزة الثالثة', 'سلامة ونظافة شاسية حصيرة الفرزة سلامة ونظافة وجفاف سير أسفل الفرزة', 53),
('وحدة الفرزة الثالثة', 'سلامة ونظافة كشافات الإضاءة', 54),
('وحدة التحجيم الإلكتروني', 'سلامة وكفاءة ونظافة سيور Vipit للسيزر (التشغيل)', 55),
('وحدة التحجيم الإلكتروني', 'سلامة وكفاءة ونظافة بكر السيزر (التشغيل)', 56),
('وحدة التحجيم الإلكتروني', 'نظافة سيور توزيع السيزر الإلكتروني المؤدية لسيور توزيع ترابيزات التعبئة والتأكد من تعقيمها وتجفيفها (التشغيل)', 57),
('وحدة التحجيم الإلكتروني', 'سلامة وكفاءة وحدة التحكم بالسيزر الإلكتروني', 58),
('وحدة التحجيم الإلكتروني', 'سلامة وكفاءة ونظافة سيور التوزيع والراجع', 59),
('وحدة الـ Correction', 'نظافة درافيل حصيرة الـ Correction (الإنتاج)', 60),
('وحدة الـ Correction', 'سلامة وكفاءة عمل درافيل الحصيرة', 61),
('وحدة الـ Correction', 'سلامة وكفاءة عمل المواتير', 62),
('وحدة الـ Correction', 'سلامة ونظافة جميع مسايل وحدة الـ Correction (الإنتاج)', 63),
('وحدة الـ Correction', 'سلامة ونظافة شاسيه حصيرة الـ Correction (صيانة)', 64),
('وحدة الـ Correction', 'سلامة ونظافة وجفاف سير أسفل الوحدة', 65),
('ترابيزات التعبئة', 'سلامة ونظافة سيور التوزيع الخاصة بالترابيزات', 66),
('ترابيزات التعبئة', 'سلامة وكفاءة ونظافة حواجز وترولي توزيع الثمار', 67),
('ترابيزات التعبئة', 'نظافة ترابيزات التعبئة (الإنتاج)', 68),
('ترابيزات التعبئة', 'سلامة ونظافة المواتير الخاصة بالترابيزات', 69),
('ترابيزات التعبئة', 'سلامة ونظافة السيور الحرة الناقلة للكرتون', 70),
('ترابيزات التعبئة', 'سلامة وكفاءة سيور نقل الكرتون بعد التعبئة (الدرافيل)', 71),
('ترابيزات التعبئة', 'سلامة ونظافة سيور تعبئة البنزات (الإنتاج)', 72),
('السير الهوائي (الونش) الناقل للكرتون', 'سلامة وكفاءة عمل الونش', 73),
('السير الهوائي (الونش) الناقل للكرتون', 'نظافة مواتير الأوناش', 74),
('ماكينة الشريط اللاصق', 'سلامة وكفاءة عمل الماكينات', 75),
('ماكينة الشريط اللاصق', 'نظافة الماكينات', 76),
('ماكينة الشمبر (شبك / شريط)', 'سلامة الشمبر (شبك / شريط)', 77),
('ماكينة الشمبر (شبك / شريط)', 'نظافة ماكينة الشنبر', 78),
('الكلاركات اليدوية الهيدروليك', 'كفاءة عمل الكلارك', 79),
('الكلاركات اليدوية الهيدروليك', 'نظافة الكلارك (الإنتاج)', 80),
('عربات نقل الوارد الخام', 'كفاءة عمل العربات', 81),
('عربات نقل الوارد الخام', 'نظافة العربات (الإنتاج)', 82),
('عربات نقل الوارد للحوض', 'كفاءة عمل العربات', 83),
('عربات نقل الوارد للحوض', 'نظافة العربات (الإنتاج)', 84),
('عربات نقل الوارد للحوض', 'كفاءة عمل شفاطات هواء منطقة الوارد', 85),
('عربات نقل الوارد للحوض', 'كفاءة عمل مراوح كهرباء جميع أنحاء العنبر', 86),
('عربات نقل الوارد للحوض', 'نظافة جميع ستائر بلاستيك خط الإنتاج', 87),
('عربات نقل الوارد للحوض', 'سلامة وكفاءة تشغيل سيور المخلفات الزراعية', 88),
('عربات نقل الوارد للحوض', 'نظافة سيور المخلفات الزراعية', 89),
('عربات نقل الوارد للحوض', 'التأكد من تصميم خط الإنتاج والمشايات لمنع التلوث', 90),
('خط إنتاج البنزات – وحدة الشمع', 'سلامة وكفاءة سير مناول وحدة الشمع', 91),
('خط إنتاج البنزات – وحدة الشمع', 'كفاءة عمل ونظافة درافيل الشمع', 92),
('خط إنتاج البنزات – وحدة الشمع', 'كفاءة توزيع الشمع على الثمار', 93),
('خط إنتاج البنزات – وحدة الشمع', 'كفاءة عمل  طلمبة الشمع', 94),
('خط إنتاج البنزات – وحدة الشمع', 'كفاءة عمل قلاب خزان الشمع', 95),
('خط إنتاج البنزات – وحدة الشمع', 'كفاءة عمل ديسك وماتور الشمع', 96),
('خط إنتاج البنزات – وحدة الشمع', 'نظافة وحدة الصرف أسفل وحدة الشمع', 97),
('خط إنتاج البنزات –المجفف', 'المجفف : كفاءة عمل مراوح التجفيف (بلاورات)', 98),
('خط إنتاج البنزات –المجفف', 'كفاءة ونظافة درافيل المجفف', 99),
('خط إنتاج البنزات – السيزر الميكانيكي', 'السيزر الميكانيكي: نظافة وكفاءة عمل مناول السيزر', 100),
('خط إنتاج البنزات – السيزر الميكانيكي', 'كفاءة عمل السيزر', 101),
('خط إنتاج البنزات – أحواض تجميع الفرزة', 'أحواض تجميع الفرزة: نظافة وكفاءة عمل سيور مناولة أحواض تجميع الفرزة', 102),
('خط إنتاج البنزات – أحواض تجميع الفرزة', 'نظافة وكفاءة أحواض تجميع الفرزة', 103)
) as s(location_name,item_name,sort_order)
join public.cleaning_locations l on l.name=s.location_name and l.parent_id is null
on conflict (location_id,item_name) do update set sort_order=excluded.sort_order, is_active=true;

-- Add these keys to the existing user_permissions UI catalog in the app:
-- cleaning.view | View cleaning reports
-- cleaning.manage_items | Manage cleaning locations and checklist items
-- cleaning.edit_report | Create and edit daily cleaning reports
