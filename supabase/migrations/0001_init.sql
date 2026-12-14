-- Aporia 초기 스키마
-- 모든 테이블은 user_id로 나뉘고 RLS로 본인 행만 읽고 쓴다.
-- iPad 앱은 사용자 토큰(anon key + 로그인)으로, MCP 서버는 service role로 접근한다.
-- MCP 서버는 RLS를 건너뛰므로 코드에서 항상 user_id 조건을 건다.

create type item_status as enum ('todo', 'doing', 'done');
create type resource_status as enum ('inbox', 'filed', 'later', 'archived');
create type resource_kind as enum ('web', 'video', 'pdf', 'image', 'note');
create type content_level as enum ('intro', 'core', 'advanced');
create type feedback_kind as enum ('hint', 'question', 'praise', 'mistake');

-- 공부 주제
create table topics (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users on delete cascade,
  title text not null,
  goal text,
  deadline date,
  created_at timestamptz not null default now()
);

-- 확정된 목차 (내 교재의 뼈대)
create table outline_items (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users on delete cascade,
  topic_id uuid not null references topics on delete cascade,
  parent_id uuid references outline_items on delete cascade,
  title text not null,
  goal text,
  position int not null default 0,
  status item_status not null default 'todo',
  -- 0 모름, 1 개념 이해, 2 풀 수 있음, 3 응용 가능
  mastery_level smallint not null default 0 check (mastery_level between 0 and 3),
  mastery_evidence text,
  created_at timestamptz not null default now()
);

-- AI가 제안한 목차 초안. 사용자가 앱에서 수락하면 outline_items로 옮긴다.
create table outline_proposals (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users on delete cascade,
  topic_id uuid not null references topics on delete cascade,
  items jsonb not null,
  rationale text,
  accepted_at timestamptz,
  created_at timestamptz not null default now()
);

-- 수집 자료 (공유 시트, Safari/Chrome 확장, 스크린샷, AI 제안)
create table resources (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users on delete cascade,
  outline_item_id uuid references outline_items on delete set null,
  kind resource_kind not null,
  title text not null,
  url text,
  excerpt text,               -- 사용자가 고른 부분 또는 본문 요약
  video_timestamp_sec int,    -- 영상은 링크 + 시점 + 메모로만 저장
  note text,
  level content_level,
  status resource_status not null default 'inbox',
  source text not null default 'share_sheet', -- share_sheet | safari_ext | chrome_ext | screenshot | ai
  storage_path text,          -- 이미지·PDF 원본
  created_at timestamptz not null default now()
);

-- 필기 페이지. 앱이 저장할 때 스냅샷 이미지와 인식된 텍스트를 올린다.
create table pages (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users on delete cascade,
  topic_id uuid references topics on delete set null,
  outline_item_id uuid references outline_items on delete set null,
  title text,
  ocr_text text,
  snapshot_path text,         -- storage: page-snapshots/{user_id}/{page_id}.png
  updated_at timestamptz not null default now()
);

-- AI 피드백. 앱은 realtime으로 구독해 페이지 위에 표시한다.
create table feedback (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users on delete cascade,
  page_id uuid not null references pages on delete cascade,
  kind feedback_kind not null,
  body text not null,
  anchor jsonb,               -- {x, y} 0~1
  resolved_at timestamptz,
  created_at timestamptz not null default now()
);

-- ④ 보충 설명. 목차 항목 아래에 끼워져 내 교재에 쌓인다.
create table explainers (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users on delete cascade,
  outline_item_id uuid not null references outline_items on delete cascade,
  title text not null,
  body_md text not null,
  level content_level not null,
  source_resource_ids uuid[] not null,
  triggered_by_page_id uuid references pages on delete set null,
  created_at timestamptz not null default now()
);

-- AI 연결 상태 (앱의 "AI 연결" 화면). 구독 정보는 저장하지 않는다. 알 수도 없다.
create table ai_connections (
  user_id uuid primary key references auth.users on delete cascade,
  first_call_at timestamptz not null default now(),
  last_call_at timestamptz not null default now()
);

create index on outline_items (topic_id, parent_id, position);
create index on resources (user_id, status, created_at desc);
create index on pages (user_id, updated_at desc);
create index on feedback (page_id, created_at);
create index on explainers (outline_item_id);

-- RLS: 본인 행만
do $$
declare t text;
begin
  foreach t in array array['topics','outline_items','outline_proposals','resources','pages','feedback','explainers','ai_connections'] loop
    execute format('alter table %I enable row level security', t);
    execute format('create policy own_rows on %I for all using (user_id = auth.uid()) with check (user_id = auth.uid())', t);
  end loop;
end $$;

-- 앱이 실시간으로 받을 테이블
alter publication supabase_realtime add table feedback, explainers, outline_proposals, resources, ai_connections;

-- 페이지 스냅샷 저장소: 경로 첫 폴더가 user_id
insert into storage.buckets (id, name, public) values ('page-snapshots', 'page-snapshots', false);
create policy own_snapshots on storage.objects for all
  using (bucket_id = 'page-snapshots' and (storage.foldername(name))[1] = auth.uid()::text)
  with check (bucket_id = 'page-snapshots' and (storage.foldername(name))[1] = auth.uid()::text);
