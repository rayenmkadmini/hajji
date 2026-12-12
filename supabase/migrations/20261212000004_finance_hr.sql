-- Finance & Accounting
create table financial_accounts (
  id uuid primary key default uuid_generate_v4(),
  name text not null,
  type text not null, -- asset, liability, equity, revenue, expense
  balance numeric(12, 2) default 0,
  created_at timestamptz default now()
);

create table journal_entries (
  id uuid primary key default uuid_generate_v4(),
  reference_type text,
  reference_id uuid,
  description text,
  posted_date timestamptz default now(),
  created_by uuid references profiles(id),
  created_at timestamptz default now()
);

create table journal_lines (
  id uuid primary key default uuid_generate_v4(),
  journal_entry_id uuid references journal_entries(id) on delete cascade,
  account_id uuid references financial_accounts(id),
  debit numeric(12, 2) default 0,
  credit numeric(12, 2) default 0,
  created_at timestamptz default now()
);

-- HR
create table employees (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid references profiles(id),
  branch_id uuid references branches(id),
  employee_number text not null unique,
  full_name text not null,
  position text,
  hire_date date,
  base_salary numeric(12, 2),
  is_active boolean default true,
  created_at timestamptz default now()
);

-- RLS
alter table financial_accounts enable row level security;
alter table journal_entries enable row level security;
alter table journal_lines enable row level security;
alter table employees enable row level security;
