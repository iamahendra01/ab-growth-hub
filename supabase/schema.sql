-- AB Social Media Growth Hub: Supabase (PostgreSQL) schema + Row Level Security
create table profiles(id uuid primary key references auth.users on delete cascade,full_name text,country text,linkedin_url text,avatar_url text,headline text,
 role text not null default 'member' check(role in('member','admin','superadmin')),status text not null default 'active' check(status in('active','suspended')),
 plan_id text default 'free',points int default 0,created_at timestamptz default now());
create table plans(id text primary key,name text,price_inr int,monthly_post_limit int default 0,features jsonb default '[]');
create table categories(id serial primary key,name text unique);
create table posts(id uuid primary key default gen_random_uuid(),user_id uuid references profiles on delete cascade,linkedin_url text unique,title text,category text,description text,created_at timestamptz default now());
create table comments(id uuid primary key default gen_random_uuid(),post_id uuid references posts on delete cascade,user_id uuid references profiles,parent_id uuid references comments on delete cascade,body text check(char_length(body)>=20),created_at timestamptz default now());
create table reports(id uuid primary key default gen_random_uuid(),post_id uuid references posts on delete cascade,user_id uuid references profiles,reason text,created_at timestamptz default now());
create table payments(id uuid primary key default gen_random_uuid(),user_id uuid references profiles,plan_id text references plans,amount_inr int,provider text,provider_payment_id text,status text check(status in('paid','failed','refunded')),created_at timestamptz default now());
create table notifications(id uuid primary key default gen_random_uuid(),user_id uuid references profiles on delete cascade,title text,body text,is_read bool default false,created_at timestamptz default now());
create table announcements(id uuid primary key default gen_random_uuid(),body text,created_at timestamptz default now());
create table follows(user_id uuid references profiles on delete cascade,category text,primary key(user_id,category));
create or replace function is_admin() returns bool language sql security definer as $$select exists(select 1 from profiles where id=auth.uid() and role in('admin','superadmin') and status='active')$$;
create or replace function handle_new_user() returns trigger language plpgsql security definer as $$begin insert into profiles(id,full_name,country,linkedin_url) values(new.id,new.raw_user_meta_data->>'full_name',new.raw_user_meta_data->>'country',new.raw_user_meta_data->>'linkedin_url');return new;end$$;
create trigger on_auth_user_created after insert on auth.users for each row execute function handle_new_user();
alter table profiles enable row level security;alter table plans enable row level security;alter table categories enable row level security;alter table posts enable row level security;alter table comments enable row level security;
alter table reports enable row level security;alter table payments enable row level security;alter table notifications enable row level security;alter table announcements enable row level security;alter table follows enable row level security;
create policy "read profiles" on profiles for select using(true);
create policy "edit own profile (not role/status/plan)" on profiles for update using(auth.uid()=id) with check(auth.uid()=id and role=(select role from profiles where id=auth.uid()) and status=(select status from profiles where id=auth.uid()));
create policy "admin manage profiles" on profiles for all using(is_admin());
create policy "read plans" on plans for select using(true);create policy "admin plans" on plans for all using(is_admin());
create policy "read cats" on categories for select using(true);create policy "admin cats" on categories for all using(is_admin());
create policy "read posts" on posts for select using(true);create policy "own posts insert" on posts for insert with check(auth.uid()=user_id);
create policy "own posts edit" on posts for update using(auth.uid()=user_id);create policy "own or admin delete" on posts for delete using(auth.uid()=user_id or is_admin());
create policy "read comments" on comments for select using(true);create policy "own comment insert" on comments for insert with check(auth.uid()=user_id);create policy "own or admin delete c" on comments for delete using(auth.uid()=user_id or is_admin());
create policy "report insert" on reports for insert with check(auth.uid()=user_id);create policy "admin reports" on reports for all using(is_admin());
create policy "own payments" on payments for select using(auth.uid()=user_id or is_admin());  -- writes only via Edge Function (service role) after Razorpay signature check
create policy "own notifications" on notifications for all using(auth.uid()=user_id);
create policy "read announcements" on announcements for select using(true);create policy "admin announcements" on announcements for all using(is_admin());
create policy "own follows" on follows for all using(auth.uid()=user_id);
insert into plans values('free','Free',0,3,'["3 post submissions / month","Community feed & discussions","Public member profile"]'),('starter','Starter',299,15,'["15 submissions / month","Category spotlight eligibility","Discussion notifications"]'),('professional','Professional',599,0,'["Unlimited submissions","Featured profile badge","Feedback circles"]'),('premium','Premium',999,0,'["Monthly expert content review","Private mastermind access","Priority support"]');
insert into categories(name) values('Leadership'),('Marketing'),('Tech'),('Careers'),('Entrepreneurship'),('Personal Branding');
-- After first signup: update profiles set role='superadmin' where id='<owner auth uid>';
