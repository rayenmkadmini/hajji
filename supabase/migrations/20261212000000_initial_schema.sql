-- Enable necessary extensions
create extension if not exists "uuid-ossp";

-- 1. Identity and Access Control
create table roles (
  id uuid primary key default uuid_generate_v4(),
  name text not null,
  description text,
  created_at timestamptz default now()
);

create table permissions (
  id uuid primary key default uuid_generate_v4(),
  code text not null unique,
  module text not null,
  description text,
  created_at timestamptz default now()
);

create table role_permissions (
  role_id uuid references roles(id) on delete cascade,
  permission_id uuid references permissions(id) on delete cascade,
  primary key (role_id, permission_id)
);

create table profiles (
  id uuid references auth.users(id) primary key,
  full_name text,
  email text,
  phone text,
  role_id uuid references roles(id),
  is_active boolean default true,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- RLS setup example for roles
alter table roles enable row level security;
create policy "Authenticated users can view roles" on roles for select using (auth.role() = 'authenticated');

-- 2. Branches & Warehouses
create table branches (
  id uuid primary key default uuid_generate_v4(),
  name text not null,
  code text not null unique,
  address text,
  phone text,
  is_active boolean default true,
  created_at timestamptz default now()
);

create table warehouses (
  id uuid primary key default uuid_generate_v4(),
  branch_id uuid references branches(id) on delete cascade,
  name text not null,
  code text not null unique,
  is_default boolean default false,
  created_at timestamptz default now()
);

-- 3. Inventory Management (Basic Tables)
create table categories (
  id uuid primary key default uuid_generate_v4(),
  name_ar text,
  name_fr text,
  name_en text not null,
  slug text not null unique,
  parent_id uuid references categories(id),
  created_at timestamptz default now()
);
