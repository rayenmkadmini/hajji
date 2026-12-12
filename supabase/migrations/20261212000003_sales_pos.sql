-- Sales and POS
create table cash_registers (
  id uuid primary key default uuid_generate_v4(),
  branch_id uuid references branches(id) on delete cascade,
  name text not null,
  status text default 'closed',
  opened_by uuid references profiles(id),
  closed_by uuid references profiles(id),
  opening_float numeric(12, 2) default 0,
  closing_cash numeric(12, 2) default 0,
  opened_at timestamptz default now(),
  closed_at timestamptz
);

create table sales (
  id uuid primary key default uuid_generate_v4(),
  receipt_number text not null unique,
  branch_id uuid references branches(id),
  warehouse_id uuid references warehouses(id),
  customer_id uuid references customers(id),
  user_id uuid references profiles(id),
  register_id uuid references cash_registers(id),
  subtotal numeric(12, 2) not null,
  discount_amount numeric(12, 2) default 0,
  tax_amount numeric(12, 2) default 0,
  total_amount numeric(12, 2) not null,
  payment_status text default 'unpaid',
  sale_status text default 'completed',
  created_at timestamptz default now()
);

create table sale_items (
  id uuid primary key default uuid_generate_v4(),
  sale_id uuid references sales(id) on delete cascade,
  product_id uuid references products(id),
  variant_id uuid references product_variants(id),
  quantity integer not null,
  unit_price numeric(12, 2) not null,
  discount numeric(12, 2) default 0,
  total_price numeric(12, 2) not null,
  created_at timestamptz default now()
);

create table payments (
  id uuid primary key default uuid_generate_v4(),
  sale_id uuid references sales(id) on delete cascade,
  customer_id uuid references customers(id),
  method text not null, -- cash, card, transfer, credit
  amount numeric(12, 2) not null,
  reference_number text,
  user_id uuid references profiles(id),
  created_at timestamptz default now()
);

-- RLS
alter table cash_registers enable row level security;
alter table sales enable row level security;
alter table sale_items enable row level security;
alter table payments enable row level security;
