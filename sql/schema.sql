-- 在 Supabase Dashboard → SQL Editor 貼上執行一次即可（可重複執行）
-- 欄位名稱沿用現有 ERP 的中文慣例

create table if not exists customers (
  "公司編號" text primary key,
  "公司名稱" text, "簡稱" text, "統一編號" text, "負責人" text, "連絡人" text,
  "電話" text, "傳真" text, "手機" text, "Email" text,
  "公司地址" text, "送貨地址" text,
  "付款條件" text, "稅金狀況" text, "業務編號" text, "備註" text,
  "來源" text,                       -- 'local-sync' 本機同步 / 'web' 雲端新增
  "異動人員" text, "異動時間" timestamptz default now()
);

create table if not exists quotes (
  "報價單號" text primary key,
  "日期" date, "公司編號" text, "公司名稱" text, "連絡人" text, "電話" text, "地址" text,
  "有效期限" date, "付款條件" text, "交易條件" text, "稅金狀況" text default '外加5%',
  "未稅金額" numeric default 0, "稅金" numeric default 0, "總計" numeric default 0,
  "業務編號" text, "備註" text, "狀態" text default '草稿',
  "製單人" text, "建立時間" timestamptz default now(), "異動時間" timestamptz default now()
);

create table if not exists quote_items (
  "報價單號" text not null, "項次" int not null,
  "型號" text, "品名規格" text, "單位" text,
  "數量" numeric default 0, "單價" numeric default 0, "金額" numeric default 0, "備註" text,
  primary key ("報價單號","項次")
);

alter table customers   enable row level security;
alter table quotes      enable row level security;
alter table quote_items enable row level security;

-- 與現有庫存表一致：anon key 可讀寫。正式上線建議改為登入後才可存取。
do $$ declare t text; begin
  foreach t in array array['customers','quotes','quote_items'] loop
    execute format('drop policy if exists "anon_all" on %I', t);
    execute format('create policy "anon_all" on %I for all to anon using (true) with check (true)', t);
  end loop; end $$;
