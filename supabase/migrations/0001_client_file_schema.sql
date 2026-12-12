-- Applied to Supabase project liberty-solutions (eaopewwkmzelssrnzlif) on 2026-12-12.
create type engagement_status as enum ('intake','awaiting_quote_approval','in_progress','in_review','awaiting_signoff','delivered','follow_up','closed');
create type section_kind as enum ('idea_brief','scope_quote','work_plan','market_report','financial_model','risk_register','scaling_roadmap','go_to_market','review_notes','final_report','follow_up');
create type task_status as enum ('todo','in_progress','done','blocked','sent_back');
create type approval_kind as enum ('quote','final_report');
create type approval_decision as enum ('pending','approved','rejected');

create table public.clients (id uuid primary key default gen_random_uuid(), name text not null, email text, phone text, country text not null default 'Sri Lanka', created_at timestamptz not null default now());
create table public.engagements (id uuid primary key default gen_random_uuid(), client_id uuid not null references public.clients(id) on delete restrict, title text not null, status engagement_status not null default 'intake', currency text not null default 'LKR', quoted_amount numeric(14,2), services text[] not null default '{}', due_date date, created_at timestamptz not null default now(), updated_at timestamptz not null default now());
create table public.client_file_sections (id uuid primary key default gen_random_uuid(), engagement_id uuid not null references public.engagements(id) on delete cascade, kind section_kind not null, version int not null default 1, author_agent text not null, content_md text not null, data jsonb, doc_url text, created_at timestamptz not null default now(), unique (engagement_id, kind, version));
create table public.tasks (id uuid primary key default gen_random_uuid(), engagement_id uuid not null references public.engagements(id) on delete cascade, agent text not null, brief text not null, status task_status not null default 'todo', depends_on uuid[] not null default '{}', attempts int not null default 0, created_at timestamptz not null default now(), updated_at timestamptz not null default now());
create table public.reviews (id uuid primary key default gen_random_uuid(), engagement_id uuid not null references public.engagements(id) on delete cascade, section_id uuid not null references public.client_file_sections(id) on delete cascade, passed boolean not null, fix_list text, created_at timestamptz not null default now());
create table public.approvals (id uuid primary key default gen_random_uuid(), engagement_id uuid not null references public.engagements(id) on delete cascade, kind approval_kind not null, decision approval_decision not null default 'pending', note text, decided_at timestamptz, created_at timestamptz not null default now());
create table public.requests (id uuid primary key default gen_random_uuid(), engagement_id uuid not null references public.engagements(id) on delete cascade, question text not null, answer text, needs_new_work boolean not null default false, created_at timestamptz not null default now());
create table public.knowledge_base (id uuid primary key default gen_random_uuid(), topic text not null, title text not null, content_md text not null, created_at timestamptz not null default now());

create index on public.engagements (client_id);
create index on public.client_file_sections (engagement_id, kind);
create index on public.tasks (engagement_id, status);
create index on public.reviews (engagement_id);
create index on public.reviews (section_id);
create index on public.approvals (engagement_id);
create index on public.requests (engagement_id);

-- Only the server (service role) can read or write until a client portal adds policies.
alter table public.clients enable row level security;
alter table public.engagements enable row level security;
alter table public.client_file_sections enable row level security;
alter table public.tasks enable row level security;
alter table public.reviews enable row level security;
alter table public.approvals enable row level security;
alter table public.requests enable row level security;
alter table public.knowledge_base enable row level security;

create or replace function public.touch_updated_at() returns trigger language plpgsql set search_path = '' as $$ begin new.updated_at = now(); return new; end; $$;
create trigger engagements_touch before update on public.engagements for each row execute function public.touch_updated_at();
create trigger tasks_touch before update on public.tasks for each row execute function public.touch_updated_at();
