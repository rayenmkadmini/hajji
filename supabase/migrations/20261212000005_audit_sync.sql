-- Audit & Synchronization
create table audit_logs (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid references profiles(id),
  action text not null,
  table_name text not null,
  record_id uuid,
  old_data jsonb,
  new_data jsonb,
  ip_address text,
  created_at timestamptz default now()
);

create table sync_queue (
  id uuid primary key default uuid_generate_v4(),
  device_id text not null,
  operation text not null,
  payload jsonb not null,
  status text default 'pending', -- pending, synced, conflict, failed
  error_message text,
  created_at timestamptz default now(),
  synced_at timestamptz
);

-- RLS
alter table audit_logs enable row level security;
alter table sync_queue enable row level security;
