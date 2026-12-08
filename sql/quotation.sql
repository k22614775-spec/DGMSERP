-- ============================================================
--  報價單模組 資料表（Supabase / PostgreSQL）
--  使用方式：Supabase 後台 → SQL Editor → 貼上整份 → Run
--
--  命名依 supabase-case-rule：欄位名稱保留中文原字（需加雙引號）。
--  欄位與老系統「訂單／訂單細項」對齊，之後轉訂單時可直接對應：
--    報價單號 ↔ 訂單細項.報價單號
--    稅金狀況 / 稅金 / 幣別編號 / 匯率 / 交易條件 ↔ 訂單同名欄位
--
--  可重複執行（create ... if not exists）。
-- ============================================================

-- ------------------------------------------------------------
--  報價單主檔
-- ------------------------------------------------------------
create table if not exists public.quotation_master (
  "報價單號"   text primary key,            -- 民國年(3)+月日(4)+流水號(3)，例：1151208001
  "日期"       date not null default current_date,
  "有效期限"   date,
  "狀態"       text not null default '1',   -- 1草稿 2已送出 3已成交 4已失效 5作廢
  "公司編號"   text,                        -- 客戶編號（建立當下的快照，不隨客戶資料變動）
  "客戶名稱"   text,
  "連絡人"     text,
  "連絡電話"   text,
  "傳真號碼"   text,
  "公司地址"   text,
  "統一編號"   text,
  "客戶單號"   text,                        -- 客戶詢價單號 / 採購單號
  "案名"       text,
  "業務編號"   text,
  "幣別編號"   text default 'NTD',
  "匯率"       numeric default 1,
  "稅金狀況"   text default '1',            -- 1外加 2內含 3免稅（請與老系統訂單.稅金狀況編碼確認一致）
  "稅金"       numeric default 5,           -- 稅率 %（與訂單.稅金 相同用法：5 = 5%）
  "交易條件"   text,                        -- 付款條件
  "條文"       text,                        -- 報價條款（列印在報價單下方）
  "備註"       text,
  "未稅金額"   numeric default 0,
  "稅額"       numeric default 0,
  "含稅金額"   numeric default 0,
  "轉訂單單號" text,                        -- 轉成銷貨訂單後回填
  "異動人員"   text,
  "異動時間"   timestamptz default now()
);

create index if not exists quotation_master_date_idx on public.quotation_master ("日期" desc);
create index if not exists quotation_master_cust_idx on public.quotation_master ("公司編號");

-- ------------------------------------------------------------
--  報價單細項
-- ------------------------------------------------------------
create table if not exists public.quotation_detail (
  "序號"       text primary key,            -- 前端產生的唯一碼
  "報價單號"   text not null references public.quotation_master ("報價單號") on delete cascade,
  "項次"       integer,                     -- 10, 20, 30 …
  "型號"       text,
  "品名規格"   text,
  "單位"       text,
  "厚度"       numeric default 0,
  "寬度"       numeric default 0,
  "長度"       numeric default 0,
  "單位重"     numeric default 0,
  "數量"       numeric default 0,
  "總數"       numeric default 0,           -- 總重量（KG）
  "計價基準"   text default '1',            -- 1依總數計價 2依數量計價（同訂單細項）
  "單價"       numeric default 0,
  "成本單價"   numeric default 0,           -- 僅內部看毛利，不印在報價單上
  "金額"       numeric default 0,
  "交貨日期"   date,
  "備註"       text,
  "異動人員"   text,
  "異動時間"   timestamptz default now()
);

create index if not exists quotation_detail_no_idx on public.quotation_detail ("報價單號", "項次");

-- ------------------------------------------------------------
--  權限說明
-- ------------------------------------------------------------
--  目前整個 ERP 前端使用 anon key 直連（見 庫存管理.html 的 DEFAULT_KEY），
--  用 SQL Editor 建立的資料表預設未啟用 RLS，anon 可讀寫，與庫存資料表行為一致。
--  若日後啟用 RLS，需自行為這兩張表建立 policy，例如：
--
--    alter table public.quotation_master enable row level security;
--    alter table public.quotation_detail enable row level security;
--    create policy "erp_all" on public.quotation_master for all to anon using (true) with check (true);
--    create policy "erp_all" on public.quotation_detail for all to anon using (true) with check (true);
--
--  （上面的 policy 等於全開，只有在你確定要沿用 anon 直連時才執行。）
