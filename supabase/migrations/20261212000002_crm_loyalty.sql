-- CRM and Loyalty
create table customers (
  id uuid primary key default uuid_generate_v4(),
  customer_number text not null unique,
  full_name text not null,
  phone text,
  email text,
  address text,
  customer_type text default 'retail',
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table loyalty_accounts (
  id uuid primary key default uuid_generate_v4(),
  customer_id uuid references customers(id) on delete cascade unique,
  points_balance integer default 0,
  membership_tier text default 'standard',
  total_spent numeric(12, 2) default 0,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table nfc_cards (
  id uuid primary key default uuid_generate_v4(),
  customer_id uuid references customers(id) on delete cascade,
  card_uid text not null unique,
  status text default 'active',
  issued_at timestamptz default now(),
  last_used_at timestamptz
);

create table qr_credentials (
  id uuid primary key default uuid_generate_v4(),
  customer_id uuid references customers(id) on delete cascade unique,
  qr_token text not null unique,
  expires_at timestamptz,
  is_active boolean default true,
  created_at timestamptz default now()
);

create table loyalty_transactions (
  id uuid primary key default uuid_generate_v4(),
  loyalty_account_id uuid references loyalty_accounts(id) on delete cascade,
  type text not null, -- earn, redeem, adjustment
  points integer not null,
  reference_id uuid,
  user_id uuid references profiles(id),
  created_at timestamptz default now()
);

-- RLS
alter table customers enable row level security;
alter table loyalty_accounts enable row level security;
alter table nfc_cards enable row level security;
alter table qr_credentials enable row level security;
alter table loyalty_transactions enable row level security;
