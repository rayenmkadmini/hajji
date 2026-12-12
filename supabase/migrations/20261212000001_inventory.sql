-- Inventory Management
create table brands (
  id uuid primary key default uuid_generate_v4(),
  name text not null,
  logo_url text,
  created_at timestamptz default now()
);

create table products (
  id uuid primary key default uuid_generate_v4(),
  sku text not null unique,
  barcode text unique,
  name_ar text,
  name_fr text,
  name_en text not null,
  category_id uuid references categories(id),
  brand_id uuid references brands(id),
  cost_price numeric(12, 2) not null default 0,
  selling_price numeric(12, 2) not null default 0,
  wholesale_price numeric(12, 2) not null default 0,
  min_stock integer not null default 0,
  image_url text,
  is_active boolean default true,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table product_variants (
  id uuid primary key default uuid_generate_v4(),
  product_id uuid references products(id) on delete cascade,
  sku text not null unique,
  barcode text unique,
  attribute_name text,
  attribute_value text,
  cost_price numeric(12, 2) default 0,
  selling_price numeric(12, 2) default 0,
  created_at timestamptz default now()
);

create table inventory_stocks (
  id uuid primary key default uuid_generate_v4(),
  warehouse_id uuid references warehouses(id) on delete cascade,
  product_id uuid references products(id) on delete cascade,
  variant_id uuid references product_variants(id) on delete cascade,
  quantity integer not null default 0,
  reserved_quantity integer not null default 0,
  updated_at timestamptz default now()
);

create table stock_movements (
  id uuid primary key default uuid_generate_v4(),
  warehouse_id uuid references warehouses(id) on delete cascade,
  product_id uuid references products(id) on delete cascade,
  variant_id uuid references product_variants(id),
  type text not null, -- purchase, sale, adjustment, return, transfer
  quantity integer not null,
  reference_id uuid,
  user_id uuid references profiles(id),
  notes text,
  created_at timestamptz default now()
);

-- RLS
alter table brands enable row level security;
alter table products enable row level security;
alter table product_variants enable row level security;
alter table inventory_stocks enable row level security;
alter table stock_movements enable row level security;

-- Simple policy example
create policy "Authenticated users can view inventory" on products for select using (auth.role() = 'authenticated');
