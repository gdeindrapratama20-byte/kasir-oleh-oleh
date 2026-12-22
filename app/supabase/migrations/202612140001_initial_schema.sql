create extension if not exists pgcrypto;

create table if not exists public.shops (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  currency text not null default 'IDR',
  created_at timestamptz not null default now()
);

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  shop_id uuid not null references public.shops(id) on delete cascade,
  display_name text not null,
  role text not null check (role in ('owner','cashier'))
);

create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.shops(id) on delete cascade,
  name text not null,
  sort_order integer not null default 0,
  archived_at timestamptz
);

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.shops(id) on delete cascade,
  category_id uuid references public.categories(id) on delete set null,
  name text not null,
  variant text,
  sku text not null,
  price bigint not null check (price >= 0),
  stock integer not null default 0 check (stock >= 0),
  low_stock_threshold integer not null default 5,
  active boolean not null default true,
  updated_at timestamptz not null default now(),
  unique (shop_id, sku)
);

create table if not exists public.sales (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.shops(id) on delete cascade,
  cashier_id uuid references public.profiles(id) on delete set null,
  subtotal bigint not null,
  discount bigint not null default 0,
  total bigint not null,
  payment_method text not null check (payment_method in ('Tunai','QRIS')),
  amount_received bigint not null,
  change_due bigint not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.sale_items (
  id uuid primary key default gen_random_uuid(),
  sale_id uuid not null references public.sales(id) on delete cascade,
  product_id uuid references public.products(id) on delete set null,
  product_name text not null,
  variant text,
  unit_price bigint not null,
  quantity integer not null check (quantity > 0),
  line_total bigint not null
);

alter table public.shops enable row level security;
alter table public.profiles enable row level security;
alter table public.categories enable row level security;
alter table public.products enable row level security;
alter table public.sales enable row level security;
alter table public.sale_items enable row level security;

create policy "users read own shop" on public.shops for select
  using (id in (select shop_id from public.profiles where id = auth.uid()));
create policy "users read own profile" on public.profiles for select
  using (id = auth.uid());
create policy "shop members manage categories" on public.categories for all
  using (shop_id in (select shop_id from public.profiles where id = auth.uid()))
  with check (shop_id in (select shop_id from public.profiles where id = auth.uid()));
create policy "shop members manage products" on public.products for all
  using (shop_id in (select shop_id from public.profiles where id = auth.uid()))
  with check (shop_id in (select shop_id from public.profiles where id = auth.uid()));
create policy "shop members manage sales" on public.sales for all
  using (shop_id in (select shop_id from public.profiles where id = auth.uid()))
  with check (shop_id in (select shop_id from public.profiles where id = auth.uid()));
create policy "shop members manage sale items" on public.sale_items for all
  using (sale_id in (select id from public.sales where shop_id in
    (select shop_id from public.profiles where id = auth.uid())))
  with check (sale_id in (select id from public.sales where shop_id in
    (select shop_id from public.profiles where id = auth.uid())));
