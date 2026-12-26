USE MavenFuzzyFactory;
GO

-- 1. Products
CREATE TABLE dbo.Products (
    ProductID INT PRIMARY KEY,
    CreatedAt DATETIME2,
    ProductName NVARCHAR(255)
);

-- 2. Website Sessions
CREATE TABLE dbo.WebsiteSessions (
    WebsiteSessionID INT PRIMARY KEY,
    CreatedAt DATETIME2,
    UserID INT,
    IsRepeatSession BIT,
    UTMSource NVARCHAR(255),
    UTMCampaign NVARCHAR(255),
    UTMContent NVARCHAR(255),
    DeviceType NVARCHAR(100),
    HTTPReferer NVARCHAR(2048)
);

-- 3. Orders
CREATE TABLE dbo.Orders (
    OrderID INT PRIMARY KEY,
    CreatedAt DATETIME2,
    WebsiteSessionID INT,
    UserID INT,
    PrimaryProductID INT,
    ItemsPurchased INT,
    PriceUSD DECIMAL(12,2),
    COGSUSD DECIMAL(12,2),

    FOREIGN KEY (WebsiteSessionID)
        REFERENCES dbo.WebsiteSessions(WebsiteSessionID),

    FOREIGN KEY (PrimaryProductID)
        REFERENCES dbo.Products(ProductID)
);

-- 4. Order Items
CREATE TABLE dbo.OrderItems (
    OrderItemID INT PRIMARY KEY,
    CreatedAt DATETIME2,
    OrderID INT,
    ProductID INT,
    IsPrimaryItem BIT,
    PriceUSD DECIMAL(12,2),
    COGSUSD DECIMAL(12,2),

    FOREIGN KEY (OrderID)
        REFERENCES dbo.Orders(OrderID),

    FOREIGN KEY (ProductID)
        REFERENCES dbo.Products(ProductID)
);

-- 5. Order Item Refunds
CREATE TABLE dbo.OrderItemRefunds (
    OrderItemRefundID INT PRIMARY KEY,
    CreatedAt DATETIME2,
    OrderItemID INT,
    OrderID INT,
    RefundAmountUSD DECIMAL(12,2),

    FOREIGN KEY (OrderItemID)
        REFERENCES dbo.OrderItems(OrderItemID),

    FOREIGN KEY (OrderID)
        REFERENCES dbo.Orders(OrderID)
);

-- 6. Website Pageviews
CREATE TABLE dbo.WebsitePageviews (
    WebsitePageviewID INT PRIMARY KEY,
    CreatedAt DATETIME2,
    WebsiteSessionID INT,
    PageviewURL NVARCHAR(2048),

    FOREIGN KEY (WebsiteSessionID)
        REFERENCES dbo.WebsiteSessions(WebsiteSessionID)
);


SELECT
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;

USE MavenFuzzyFactory;
GO

SELECT TOP 10 *
FROM dbo.Products;

SELECT COUNT(*) AS TotalProducts
FROM dbo.Products;


USE MavenFuzzyFactory;
GO

SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'products';

SELECT COUNT(*) AS n FROM dbo.products;

SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'products'
ORDER BY ORDINAL_POSITION;

INSERT INTO dbo.products (ProductID, CreatedAt, ProductName) VALUES
(1, '2012-03-19 08:00:00', N'The Original Mr. Fuzzy'),
(2, '2013-01-06 13:00:00', N'The Forever Love Bear'),
(3, '2013-12-12 09:00:00', N'The Birthday Sugar Panda'),
(4, '2014-02-05 10:00:00', N'The Hudson River Mini bear');

SELECT * FROM dbo.products;

SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE, CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
ORDER BY TABLE_NAME, ORDINAL_POSITION;




EXEC master.sys.xp_dirtree 'C:\Dadehkar-Toy Store E-Commerce Database', 1, 1;


/* ============================================================
   Toy Store - BULK INSERT load script (SQL Server)
   Tables already created by you: Products (loaded), WebsiteSessions,
   WebsitePageviews, Orders, OrderItems, OrderItemRefunds.

   BEFORE RUNNING
   1) Copy the CSV files to C:\Dadehkar-Toy Store E-Commerce Database\  (the SQL Server SERVICE must be able
      to read this folder - not Desktop/Downloads).
   2) Change the database name in the USE line below.
   3) Pageviews uses FORMAT = 'CSV' (needs SQL Server 2017+).
      Check with:  SELECT @@VERSION;
   ============================================================ */

USE MavenFuzzyFactory;   -- <-- put your database name here
GO

/* ------------------------------------------------------------
   Step 1: money columns.
   A bare DECIMAL defaults to DECIMAL(18,0), which would round
   49.99 to 50. The tables are still empty, so this is safe.
   ------------------------------------------------------------ */
ALTER TABLE dbo.Orders           ALTER COLUMN PriceUSD        DECIMAL(10,2) NULL;
ALTER TABLE dbo.Orders           ALTER COLUMN COGSUSD         DECIMAL(10,2) NULL;
ALTER TABLE dbo.OrderItems       ALTER COLUMN PriceUSD        DECIMAL(10,2) NULL;
ALTER TABLE dbo.OrderItems       ALTER COLUMN COGSUSD         DECIMAL(10,2) NULL;
ALTER TABLE dbo.OrderItemRefunds ALTER COLUMN RefundAmountUSD DECIMAL(10,2) NULL;
GO

/* ------------------------------------------------------------
   Step 2: load, parents first (foreign key order).
   Products is already loaded.
   ------------------------------------------------------------ */

-- 2.1 WebsiteSessions (CRLF line endings, no quotes)
BULK INSERT dbo.WebsiteSessions
FROM 'C:\Dadehkar-Toy Store E-Commerce Database\website_sessions.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0d0a',
    KEEPNULLS,
    KEEPIDENTITY,
    CHECK_CONSTRAINTS,
    TABLOCK
);

-- 2.2 WebsitePageviews (LF-only line endings, created_at is quoted)
BULK INSERT dbo.WebsitePageviews
FROM 'C:\Dadehkar-Toy Store E-Commerce Database\website_pageviews.csv'
WITH (
    FORMAT = 'CSV',
    FIELDQUOTE = '"',
    FIRSTROW = 2,
    ROWTERMINATOR = '0x0a',
    KEEPNULLS,
    KEEPIDENTITY,
    CHECK_CONSTRAINTS,
    TABLOCK
);

-- 2.3 Orders
BULK INSERT dbo.Orders
FROM 'C:\Dadehkar-Toy Store E-Commerce Database\orders.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0d0a',
    KEEPNULLS,
    KEEPIDENTITY,
    CHECK_CONSTRAINTS,
    TABLOCK
);

-- 2.4 OrderItems
BULK INSERT dbo.OrderItems
FROM 'C:\Dadehkar-Toy Store E-Commerce Database\order_items.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0d0a',
    KEEPNULLS,
    KEEPIDENTITY,
    CHECK_CONSTRAINTS,
    TABLOCK
);

-- 2.5 OrderItemRefunds
BULK INSERT dbo.OrderItemRefunds
FROM 'C:\Dadehkar-Toy Store E-Commerce Database\order_item_refunds.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0d0a',
    KEEPNULLS,
    KEEPIDENTITY,
    CHECK_CONSTRAINTS,
    TABLOCK
);
GO

/* ------------------------------------------------------------
   Step 3: verify row counts.
   Expected: Products 4, WebsiteSessions 472871, WebsitePageviews 1188124,
             Orders 32313, OrderItems 40025, OrderItemRefunds 1731
   ------------------------------------------------------------ */
SELECT 'Products'         AS tbl, COUNT(*) AS n FROM dbo.Products
UNION ALL SELECT 'WebsiteSessions',   COUNT(*) FROM dbo.WebsiteSessions
UNION ALL SELECT 'WebsitePageviews',  COUNT(*) FROM dbo.WebsitePageviews
UNION ALL SELECT 'Orders',            COUNT(*) FROM dbo.Orders
UNION ALL SELECT 'OrderItems',        COUNT(*) FROM dbo.OrderItems
UNION ALL SELECT 'OrderItemRefunds',  COUNT(*) FROM dbo.OrderItemRefunds;

-- Quick check that prices kept their decimals (should show cents, e.g. 49.99):
SELECT TOP 5 OrderID, PriceUSD, COGSUSD FROM dbo.Orders ORDER BY OrderID;

/* ------------------------------------------------------------
   To re-run from scratch, empty the tables child-first
   (TRUNCATE is blocked by foreign keys, so use DELETE):

   DELETE FROM dbo.OrderItemRefunds;
   DELETE FROM dbo.OrderItems;
   DELETE FROM dbo.Orders;
   DELETE FROM dbo.WebsitePageviews;
   DELETE FROM dbo.WebsiteSessions;
   ------------------------------------------------------------ */


   USE MavenFuzzyFactory;

UPDATE dbo.WebsiteSessions
SET UTMSource   = NULLIF(UTMSource,   'NULL'),
    UTMCampaign = NULLIF(UTMCampaign, 'NULL'),
    UTMContent  = NULLIF(UTMContent,  'NULL'),
    HTTPReferer = NULLIF(HTTPReferer, 'NULL')
WHERE UTMSource = 'NULL' OR UTMCampaign = 'NULL'
   OR UTMContent = 'NULL' OR HTTPReferer = 'NULL';

SELECT
  SUM(CASE WHEN UTMSource   IS NULL THEN 1 ELSE 0 END) AS src_null,
  SUM(CASE WHEN HTTPReferer IS NULL THEN 1 ELSE 0 END) AS ref_null,
  SUM(CASE WHEN UTMSource = 'NULL' THEN 1 ELSE 0 END)  AS text_null
FROM dbo.WebsiteSessions;




/* ============================================================
   Toy Store - Step 3 (SQL Server): KPI views

   Needs (already created): dbo.WebsiteSessions, dbo.Orders,
   dbo.OrderItemRefunds, dbo.SessionChannels.
   Run each CREATE block, then the checks at the bottom.

   KPI definitions (fixed here, reused everywhere)
   - Week            : Monday-start week of the SESSION date.
                       Orders and refunds are attributed to the week of the
                       session that produced them (one order per session here).
   - Sessions        : number of unique sessions.
   - Orders          : number of unique orders.
   - Conversion rate : sessions with at least one order / sessions.
   - Gross revenue   : SUM(Orders.PriceUSD).
   - Refund USD      : SUM(refund amounts) of those orders.
   - Net revenue     : gross revenue - refund USD.
   - AOV             : gross revenue / orders.
   - RPS             : gross revenue / sessions.
   - Return rate     : orders with at least one refund row / orders
                       (several refund rows on one order count once).
   - IsCompleteWeek  : 0 for the last, partial week of data.
   ============================================================ */

USE MavenFuzzyFactory;
GO

/* ---------- 1) One row per session (the base of everything) ---------- */
CREATE OR ALTER VIEW dbo.vw_SessionFacts AS
SELECT
    s.WebsiteSessionID,
    CAST(s.CreatedAt AS date) AS SessionDate,
    DATEADD(DAY,
            -(DATEDIFF(DAY, CAST('19000101' AS date), CAST(s.CreatedAt AS date)) % 7),
            CAST(s.CreatedAt AS date)) AS WeekStart,      -- 1900-01-01 was a Monday
    s.DeviceType,
    c.Channel,
    ISNULL(o.Orders, 0)         AS Orders,
    ISNULL(o.GrossRevenue, 0)   AS GrossRevenue,
    ISNULL(o.RefundUSD, 0)      AS RefundUSD,
    ISNULL(o.RefundedOrders, 0) AS RefundedOrders
FROM dbo.WebsiteSessions AS s
JOIN dbo.SessionChannels AS c
    ON c.WebsiteSessionID = s.WebsiteSessionID
LEFT JOIN (
    SELECT
        ord.WebsiteSessionID,
        COUNT(*)                                            AS Orders,
        SUM(ord.PriceUSD)                                   AS GrossRevenue,
        SUM(ISNULL(r.RefundUSD, 0))                         AS RefundUSD,
        SUM(CASE WHEN r.OrderID IS NULL THEN 0 ELSE 1 END) AS RefundedOrders
    FROM dbo.Orders AS ord
    LEFT JOIN (
        SELECT OrderID, SUM(RefundAmountUSD) AS RefundUSD
        FROM dbo.OrderItemRefunds
        GROUP BY OrderID
    ) AS r ON r.OrderID = ord.OrderID
    GROUP BY ord.WebsiteSessionID
) AS o ON o.WebsiteSessionID = s.WebsiteSessionID;
GO

/* ---------- 2) Weekly KPIs (ratios included) ---------- */

CREATE OR ALTER VIEW dbo.vw_WeeklyKPIs AS
SELECT
    WeekStart,
    CASE WHEN DATEADD(DAY, 6, WeekStart) <
              (SELECT CAST(MAX(CreatedAt) AS date) FROM dbo.WebsiteSessions)
         THEN 1 ELSE 0 END                                         AS IsCompleteWeek,
    COUNT(*)                                                       AS Sessions,
    SUM(CASE WHEN Orders > 0 THEN 1 ELSE 0 END)                    AS SessionsWithOrder,
    SUM(Orders)                                                    AS Orders,
    SUM(GrossRevenue)                                              AS GrossRevenue,
    SUM(RefundUSD)                                                 AS RefundUSD,
    SUM(GrossRevenue) - SUM(RefundUSD)                             AS NetRevenue,
    SUM(RefundedOrders)                                            AS RefundedOrders,
    CAST(1.0 * SUM(CASE WHEN Orders > 0 THEN 1 ELSE 0 END) / COUNT(*)
         AS decimal(9,4))                                          AS ConversionRate,
    CAST(1.0 * SUM(GrossRevenue) / NULLIF(SUM(Orders), 0)
         AS decimal(10,2))                                         AS AOV,
    CAST(1.0 * SUM(GrossRevenue) / COUNT(*)
         AS decimal(10,4))                                         AS RPS,
    CAST(1.0 * SUM(RefundedOrders) / NULLIF(SUM(Orders), 0)
         AS decimal(9,4))                                          AS ReturnRate
FROM dbo.vw_SessionFacts
GROUP BY WeekStart;
GO

/* ---------- 3) Weekly mart: week x channel x device (additive columns only) ----------
   This is the dataset for the Excel dashboard. Ratios are NOT stored here,
   because a ratio of ratios is wrong: compute them from the sums. */

CREATE OR ALTER VIEW dbo.vw_WeeklyMart AS
SELECT
    WeekStart,
    Channel,
    DeviceType,
    COUNT(*)                                    AS Sessions,
    SUM(CASE WHEN Orders > 0 THEN 1 ELSE 0 END) AS SessionsWithOrder,
    SUM(Orders)                                 AS Orders,
    SUM(GrossRevenue)                           AS GrossRevenue,
    SUM(RefundUSD)                              AS RefundUSD,
    SUM(RefundedOrders)                         AS RefundedOrders
FROM dbo.vw_SessionFacts
GROUP BY WeekStart, Channel, DeviceType;
GO


/* ============================================================
   CHECKS - compare with the expected values (computed
   independently in Python from the raw CSV files)
   ============================================================ */

-- Check 1. Totals
-- Expected: Sessions 472871 | Orders 32313 | GrossRevenue 1938509.75
--           RefundUSD 85338.69 | RefundedOrders 1723

SELECT SUM(Sessions) AS Sessions, SUM(Orders) AS Orders,
       SUM(GrossRevenue) AS GrossRevenue, SUM(RefundUSD) AS RefundUSD,
       SUM(RefundedOrders) AS RefundedOrders
FROM dbo.vw_WeeklyKPIs;

-- Check 2. Overall KPIs
-- Expected: ConversionRate 0.0683 | AOV 59.99 | RPS 4.0994 | ReturnRate 0.0533


SELECT CAST(1.0 * SUM(SessionsWithOrder) / SUM(Sessions) AS decimal(9,4)) AS ConversionRate,
       CAST(1.0 * SUM(GrossRevenue) / SUM(Orders)        AS decimal(10,2)) AS AOV,
       CAST(1.0 * SUM(GrossRevenue) / SUM(Sessions)      AS decimal(10,4)) AS RPS,
       CAST(1.0 * SUM(RefundedOrders) / SUM(Orders)      AS decimal(9,4)) AS ReturnRate
FROM dbo.vw_WeeklyKPIs;

-- Check 3. Number of weeks
-- Expected: Weeks 157 | IncompleteWeeks 1 (the week of 2015-03-16)


SELECT COUNT(*) AS Weeks,
       SUM(CASE WHEN IsCompleteWeek = 0 THEN 1 ELSE 0 END) AS IncompleteWeeks
FROM dbo.vw_WeeklyKPIs;

-- Check 4. Four sample weeks
-- Expected (Sessions / Orders / GrossRevenue / RefundUSD / RefundedOrders / ConversionRate / AOV / RPS / ReturnRate):
--   2012-03-19:   969 /  29 /  1449.71 /    0.00 /  0 / 0.0299 / 49.99 / 1.4961 / 0.0000
--   2013-11-25:  6241 / 358 / 19576.23 /  919.82 / 18 / 0.0574 / 54.68 / 3.1367 / 0.0503
--   2015-03-09:  5701 / 514 / 32736.95 / 1189.76 / 24 / 0.0902 / 63.69 / 5.7423 / 0.0467
--   2015-03-16:  3027 / 247 / 15290.72 /  521.90 / 10 / 0.0816 / 61.91 / 5.0514 / 0.0405  (incomplete week)


SELECT WeekStart, IsCompleteWeek, Sessions, Orders, GrossRevenue, RefundUSD,
       RefundedOrders, ConversionRate, AOV, RPS, ReturnRate
FROM dbo.vw_WeeklyKPIs
WHERE WeekStart IN ('2012-03-19', '2013-11-25', '2015-03-09', '2015-03-16')
ORDER BY WeekStart;

-- Check 5. The mart must add up to the same totals
-- Expected: Sessions 472871 | Orders 32313 | GrossRevenue 1938509.75


SELECT SUM(Sessions) AS Sessions, SUM(Orders) AS Orders, SUM(GrossRevenue) AS GrossRevenue
FROM dbo.vw_WeeklyMart;




-- 1) ماهانه
SELECT YEAR(SessionDate) AS Yr, MONTH(SessionDate) AS Mo,
       COUNT(*) AS Sessions, SUM(Orders) AS Orders,
       CAST(1.0 * SUM(CASE WHEN Orders > 0 THEN 1 ELSE 0 END) / COUNT(*) AS decimal(9,4)) AS ConversionRate,
       SUM(GrossRevenue) AS GrossRevenue
FROM dbo.vw_SessionFacts
GROUP BY YEAR(SessionDate), MONTH(SessionDate)
ORDER BY Yr, Mo;

-- 2) هفته‌ی شکرگزاری و جمعه‌ی سیاه
SELECT WeekStart, Sessions, Orders, ConversionRate
FROM dbo.vw_WeeklyKPIs
WHERE WeekStart IN ('2012-11-12','2012-11-19','2013-11-18','2013-11-25','2014-11-17','2014-11-24')
ORDER BY WeekStart;

-- 3) روز هفته (۰ = دوشنبه)، ۵۳ هفته‌ی آخرِ کامل
SELECT DATEDIFF(DAY, CAST('19000101' AS date), SessionDate) % 7 AS DayNo,
       COUNT(*) AS Sessions, SUM(Orders) AS Orders,
       CAST(1.0 * SUM(CASE WHEN Orders > 0 THEN 1 ELSE 0 END) / COUNT(*) AS decimal(9,4)) AS ConversionRate
FROM dbo.vw_SessionFacts
WHERE SessionDate BETWEEN '2014-03-10' AND '2015-03-15'
GROUP BY DATEDIFF(DAY, CAST('19000101' AS date), SessionDate) % 7
ORDER BY DayNo;




-- 1) اولین و آخرین باری که هر صفحه دیده شده
SELECT PageviewURL, MIN(CreatedAt) AS FirstSeen, MAX(CreatedAt) AS LastSeen, COUNT(*) AS Views
FROM dbo.WebsitePageviews
GROUP BY PageviewURL
ORDER BY MIN(CreatedAt);

-- 2) دو صفحه‌ی پرداخت، فقط در بازه‌ای که هر دو فعال بودن
SELECT f.BillingVersion,
       COUNT(*) AS Sessions,
       SUM(CAST(f.HitThankYou AS int)) AS Completed,
       CAST(1.0 * SUM(CAST(f.HitThankYou AS int)) / COUNT(*) AS decimal(9,4)) AS CompletionRate
FROM dbo.SessionFunnel AS f
JOIN dbo.WebsiteSessions AS s ON s.WebsiteSessionID = f.WebsiteSessionID
WHERE f.HitBilling = 1
  AND s.CreatedAt BETWEEN '2012-09-10 00:13:05' AND '2013-01-05 20:53:22'
GROUP BY f.BillingVersion;

-- 3) دسکتاپ در برابر موبایل، ۵۳ هفته‌ی آخرِ کامل
SELECT DeviceType, COUNT(*) AS Sessions, SUM(Orders) AS Orders,
       CAST(1.0 * SUM(CASE WHEN Orders > 0 THEN 1 ELSE 0 END) / COUNT(*) AS decimal(9,4)) AS ConversionRate
FROM dbo.vw_SessionFacts
WHERE SessionDate BETWEEN '2014-03-10' AND '2015-03-15'
GROUP BY DeviceType;





SELECT f.LandingPage,
       COUNT(*) AS Sessions,
       SUM(CASE WHEN v.Orders > 0 THEN 1 ELSE 0 END) AS Orders,
       CAST(1.0 * SUM(CASE WHEN v.Orders > 0 THEN 1 ELSE 0 END) / COUNT(*) AS decimal(9,4)) AS ConversionRate
FROM dbo.SessionFunnel AS f
JOIN dbo.WebsiteSessions AS s ON s.WebsiteSessionID = f.WebsiteSessionID
JOIN dbo.vw_SessionFacts AS v ON v.WebsiteSessionID = f.WebsiteSessionID
WHERE v.Channel = 'paid_nonbrand'
  AND v.DeviceType = 'desktop'
  AND s.CreatedAt BETWEEN '2014-08-02' AND '2014-11-10 23:59:59'
  AND f.LandingPage IN ('/lander-2', '/lander-5')
GROUP BY f.LandingPage;


SELECT f.LandingPage,
       COUNT(*) AS Sessions,
       SUM(CASE WHEN v.Orders > 0 THEN 1 ELSE 0 END) AS Orders,
       CAST(1.0 * SUM(CASE WHEN v.Orders > 0 THEN 1 ELSE 0 END) / COUNT(*) AS decimal(9,4)) AS ConversionRate
FROM dbo.SessionFunnel AS f
JOIN dbo.WebsiteSessions AS s ON s.WebsiteSessionID = f.WebsiteSessionID
JOIN dbo.vw_SessionFacts AS v ON v.WebsiteSessionID = f.WebsiteSessionID
WHERE v.Channel = 'paid_nonbrand'
  AND v.DeviceType = 'desktop'
  AND s.CreatedAt BETWEEN '2014-02-02' AND '2014-04-19 23:59:59'
  AND f.LandingPage IN ('/lander-2', '/lander-4')
GROUP BY f.LandingPage;




SELECT Channel, COUNT(*) AS Sessions, SUM(Orders) AS Orders,
       CAST(1.0 * SUM(CASE WHEN Orders > 0 THEN 1 ELSE 0 END) / COUNT(*) AS decimal(9,4)) AS ConversionRate,
       SUM(GrossRevenue) AS GrossRevenue,
       CAST(1.0 * SUM(GrossRevenue) / COUNT(*) AS decimal(10,2)) AS RPS
FROM dbo.vw_SessionFacts
WHERE SessionDate BETWEEN '2014-03-10' AND '2015-03-15'
GROUP BY Channel
ORDER BY Sessions DESC;

SELECT Channel, DeviceType, COUNT(*) AS Sessions, SUM(Orders) AS Orders,
       CAST(1.0 * SUM(CASE WHEN Orders > 0 THEN 1 ELSE 0 END) / COUNT(*) AS decimal(9,4)) AS ConversionRate
FROM dbo.vw_SessionFacts
WHERE SessionDate BETWEEN '2014-03-10' AND '2015-03-15'
GROUP BY Channel, DeviceType
ORDER BY Channel, DeviceType;



/* ============================================================
   Toy Store - Step 5 (SQL Server)
   Part A: add COGS and gross profit to the three views
   Part B: checks against independently computed values
   Part C: analysis queries (channel break-even, add-on effect on AOV)

   Run Part A block by block (each block ends with GO).
   New columns are added at the END of each view, so nothing that
   already reads the views breaks.

   Definitions added here
   - GrossProfit            = GrossRevenue - COGS   (before refunds, before marketing cost)
   - GrossMargin            = GrossProfit / GrossRevenue
   - GrossProfitPerSession  = GrossProfit / Sessions
   ============================================================ */

USE MavenFuzzyFactory;
GO

/* ---------- A1) session-level base view, now with COGS ---------- */
CREATE OR ALTER VIEW dbo.vw_SessionFacts AS
SELECT
    s.WebsiteSessionID,
    CAST(s.CreatedAt AS date) AS SessionDate,
    DATEADD(DAY,
            -(DATEDIFF(DAY, CAST('19000101' AS date), CAST(s.CreatedAt AS date)) % 7),
            CAST(s.CreatedAt AS date)) AS WeekStart,
    s.DeviceType,
    c.Channel,
    ISNULL(o.Orders, 0)         AS Orders,
    ISNULL(o.GrossRevenue, 0)   AS GrossRevenue,
    ISNULL(o.RefundUSD, 0)      AS RefundUSD,
    ISNULL(o.RefundedOrders, 0) AS RefundedOrders,
    ISNULL(o.COGS, 0)           AS COGS                -- new
FROM dbo.WebsiteSessions AS s
JOIN dbo.SessionChannels AS c
    ON c.WebsiteSessionID = s.WebsiteSessionID
LEFT JOIN (
    SELECT
        ord.WebsiteSessionID,
        COUNT(*)                                            AS Orders,
        SUM(ord.PriceUSD)                                   AS GrossRevenue,
        SUM(ord.COGSUSD)                                    AS COGS,
        SUM(ISNULL(r.RefundUSD, 0))                         AS RefundUSD,
        SUM(CASE WHEN r.OrderID IS NULL THEN 0 ELSE 1 END) AS RefundedOrders
    FROM dbo.Orders AS ord
    LEFT JOIN (
        SELECT OrderID, SUM(RefundAmountUSD) AS RefundUSD
        FROM dbo.OrderItemRefunds
        GROUP BY OrderID
    ) AS r ON r.OrderID = ord.OrderID
    GROUP BY ord.WebsiteSessionID
) AS o ON o.WebsiteSessionID = s.WebsiteSessionID;
GO

/* ---------- A2) weekly KPIs, now with gross profit ---------- */
CREATE OR ALTER VIEW dbo.vw_WeeklyKPIs AS
SELECT
    WeekStart,
    CASE WHEN DATEADD(DAY, 6, WeekStart) <
              (SELECT CAST(MAX(CreatedAt) AS date) FROM dbo.WebsiteSessions)
         THEN 1 ELSE 0 END                                         AS IsCompleteWeek,
    COUNT(*)                                                       AS Sessions,
    SUM(CASE WHEN Orders > 0 THEN 1 ELSE 0 END)                    AS SessionsWithOrder,
    SUM(Orders)                                                    AS Orders,
    SUM(GrossRevenue)                                              AS GrossRevenue,
    SUM(RefundUSD)                                                 AS RefundUSD,
    SUM(GrossRevenue) - SUM(RefundUSD)                             AS NetRevenue,
    SUM(RefundedOrders)                                            AS RefundedOrders,
    CAST(1.0 * SUM(CASE WHEN Orders > 0 THEN 1 ELSE 0 END) / COUNT(*)
         AS decimal(9,4))                                          AS ConversionRate,
    CAST(1.0 * SUM(GrossRevenue) / NULLIF(SUM(Orders), 0)
         AS decimal(10,2))                                         AS AOV,
    CAST(1.0 * SUM(GrossRevenue) / COUNT(*)
         AS decimal(10,4))                                         AS RPS,
    CAST(1.0 * SUM(RefundedOrders) / NULLIF(SUM(Orders), 0)
         AS decimal(9,4))                                          AS ReturnRate,
    SUM(COGS)                                                      AS COGS,            -- new
    SUM(GrossRevenue) - SUM(COGS)                                  AS GrossProfit,     -- new
    CAST(1.0 * (SUM(GrossRevenue) - SUM(COGS)) / NULLIF(SUM(GrossRevenue), 0)
         AS decimal(9,4))                                          AS GrossMargin,     -- new
    CAST(1.0 * (SUM(GrossRevenue) - SUM(COGS)) / COUNT(*)
         AS decimal(10,4))                                         AS GrossProfitPerSession  -- new
FROM dbo.vw_SessionFacts
GROUP BY WeekStart;
GO

/* ---------- A3) weekly mart, now with COGS (still additive columns only) ---------- */
CREATE OR ALTER VIEW dbo.vw_WeeklyMart AS
SELECT
    WeekStart,
    Channel,
    DeviceType,
    COUNT(*)                                    AS Sessions,
    SUM(CASE WHEN Orders > 0 THEN 1 ELSE 0 END) AS SessionsWithOrder,
    SUM(Orders)                                 AS Orders,
    SUM(GrossRevenue)                           AS GrossRevenue,
    SUM(RefundUSD)                              AS RefundUSD,
    SUM(RefundedOrders)                         AS RefundedOrders,
    SUM(COGS)                                   AS COGS                -- new
FROM dbo.vw_SessionFacts
GROUP BY WeekStart, Channel, DeviceType;
GO


/* ============================================================
   PART B - checks (expected values computed independently in Python)
   ============================================================ */

-- Check 1. Totals
-- Expected: GrossRevenue 1938509.75 | COGS 722370.25 | GrossProfit 1216139.50
--           GrossMargin 0.6274 | GrossProfitPerSession 2.5718
SELECT SUM(GrossRevenue) AS GrossRevenue, SUM(COGS) AS COGS,
       SUM(GrossProfit) AS GrossProfit,
       CAST(1.0 * SUM(GrossProfit) / SUM(GrossRevenue) AS decimal(9,4)) AS GrossMargin,
       CAST(1.0 * SUM(GrossProfit) / SUM(Sessions) AS decimal(10,4)) AS GrossProfitPerSession
FROM dbo.vw_WeeklyKPIs;

-- Check 2. Three sample weeks
-- Expected (COGS / GrossProfit / GrossMargin / GrossProfitPerSession):
--   2012-03-19:   565.21 /   884.50 / 0.6101 / 0.9128
--   2013-11-25:  7566.73 / 12009.50 / 0.6135 / 1.9243
--   2015-03-09: 11967.45 / 20769.50 / 0.6344 / 3.6431
SELECT WeekStart, COGS, GrossProfit, GrossMargin, GrossProfitPerSession
FROM dbo.vw_WeeklyKPIs
WHERE WeekStart IN ('2012-03-19', '2013-11-25', '2015-03-09')
ORDER BY WeekStart;

-- Check 3. Then run toystore_step4_validate.py again (it now also compares COGS and gross profit).


/* ============================================================
   PART C - analysis
   ============================================================ */

-- C1. Break-even cost per session by channel (last 53 full weeks)
--     A channel is worth paying for only if its cost per session stays below
--     its gross profit per session. We have NO marketing cost data, so this
--     is a ceiling, not an ROI.
-- Expected (GrossProfitPerSession / after refunds):
--   paid_nonbrand 3.09 / 2.89 | organic_search 3.11 / 2.89 | paid_brand 3.29 / 3.07
--   direct 3.03 / 2.82       | paid_social 1.93 / 1.79
SELECT Channel, COUNT(*) AS Sessions,
       CAST(1.0 * (SUM(GrossRevenue) - SUM(COGS)) / COUNT(*) AS decimal(10,2)) AS GrossProfitPerSession,
       CAST(1.0 * (SUM(GrossRevenue) - SUM(COGS) - SUM(RefundUSD)) / COUNT(*) AS decimal(10,2)) AS GrossProfitAfterRefundsPerSession
FROM dbo.vw_SessionFacts
WHERE SessionDate BETWEEN '2014-03-10' AND '2015-03-15'
GROUP BY Channel
ORDER BY Sessions DESC;

-- C2. What happened to AOV around the Mini bear launch (2014-02-05 10:00)?
--     Two weeks before vs two weeks after.
-- Expected: before: 490 orders, AOV 57.62, share of 2+ item orders about 0.129
--           after : 529 orders, AOV 66.41, share of 2+ item orders about 0.333
SELECT CASE WHEN CreatedAt < '2014-02-05 10:00:00' THEN 'before' ELSE 'after' END AS Period,
       COUNT(*) AS Orders,
       CAST(AVG(CAST(PriceUSD AS decimal(10,2))) AS decimal(10,2)) AS AOV,
       CAST(1.0 * SUM(CASE WHEN ItemsPurchased > 1 THEN 1 ELSE 0 END) / COUNT(*) AS decimal(9,4)) AS ShareTwoPlusItems
FROM dbo.Orders
WHERE CreatedAt >= '2014-01-22 10:00:00' AND CreatedAt < '2014-02-19 10:00:00'
GROUP BY CASE WHEN CreatedAt < '2014-02-05 10:00:00' THEN 'before' ELSE 'after' END;




/* ============================================================
   Toy Store - Step 6 (SQL Server): products and refunds
   Question group E of the brief.

   Note on two refund rates (write both definitions in the README):
   - ITEM refund rate  = refunded order items / order items   (used below)
   - ORDER return rate = orders with at least one refund / orders (the KPI, 5.33%)
   They differ on purpose: an order can hold several items.
   Each refunded item has exactly one refund row here (1731 rows = 1731 items),
   so joining refunds to items does not multiply rows.
   ============================================================ */

USE MavenFuzzyFactory;
GO

-- E1. Product summary (item level)
-- Expected (Items / Revenue / GrossProfit / RefundedItems / ItemRefundRate):
--   The Original Mr. Fuzzy      24226 / 1211057.74 / 738893.00 / 1237 / 0.0511
--   The Forever Love Bear        5796 /  347702.04 / 217350.00 /  129 / 0.0223
--   The Birthday Sugar Panda     4985 /  229260.15 / 157027.50 /  301 / 0.0604
--   The Hudson River Mini bear   5018 /  150489.82 / 102869.00 /   64 / 0.0128
SELECT p.ProductName,
       COUNT(*)                                   AS Items,
       SUM(oi.PriceUSD)                           AS Revenue,
       SUM(oi.PriceUSD - oi.COGSUSD)              AS GrossProfit,
       COUNT(r.OrderItemRefundID)                 AS RefundedItems,
       CAST(1.0 * COUNT(r.OrderItemRefundID) / COUNT(*) AS decimal(9,4)) AS ItemRefundRate
FROM dbo.OrderItems AS oi
JOIN dbo.Products AS p
    ON p.ProductID = oi.ProductID
LEFT JOIN dbo.OrderItemRefunds AS r
    ON r.OrderItemID = oi.OrderItemID
GROUP BY p.ProductName
ORDER BY Revenue DESC;

-- E2. The Original Mr. Fuzzy: monthly item refund rate (by purchase month)
-- Expected (Items / RefundedItems / ItemRefundRate):
--   2014-04  917 /  32 / 0.0349     2014-08   958 / 132 / 0.1378
--   2014-05 1030 /  30 / 0.0291     2014-09  1056 / 140 / 0.1326
--   2014-06  893 /  51 / 0.0571     2014-10  1173 /  29 / 0.0247
--   2014-07  961 /  42 / 0.0437     2014-11  1451 /  50 / 0.0345
--                                   2014-12  1584 /  59 / 0.0372
SELECT YEAR(oi.CreatedAt)  AS Yr,
       MONTH(oi.CreatedAt) AS Mo,
       COUNT(*)            AS Items,
       COUNT(r.OrderItemRefundID) AS RefundedItems,
       CAST(1.0 * COUNT(r.OrderItemRefundID) / COUNT(*) AS decimal(9,4)) AS ItemRefundRate
FROM dbo.OrderItems AS oi
LEFT JOIN dbo.OrderItemRefunds AS r
    ON r.OrderItemID = oi.OrderItemID
WHERE oi.ProductID = 1
  AND oi.CreatedAt >= '2014-04-01' AND oi.CreatedAt < '2015-01-01'
GROUP BY YEAR(oi.CreatedAt), MONTH(oi.CreatedAt)
ORDER BY Yr, Mo;

-- E3. How long after the purchase do refunds arrive? (calendar days)
-- Expected: 0-7 days 671 | 8-14 days 887 | over 14 days 173   (total 1731)
SELECT CASE WHEN DATEDIFF(DAY, oi.CreatedAt, r.CreatedAt) <= 7  THEN '0-7 days'
            WHEN DATEDIFF(DAY, oi.CreatedAt, r.CreatedAt) <= 14 THEN '8-14 days'
            ELSE 'over 14 days' END AS RefundLag,
       COUNT(*) AS RefundedItems
FROM dbo.OrderItemRefunds AS r
JOIN dbo.OrderItems AS oi
    ON oi.OrderItemID = r.OrderItemID
GROUP BY CASE WHEN DATEDIFF(DAY, oi.CreatedAt, r.CreatedAt) <= 7  THEN '0-7 days'
              WHEN DATEDIFF(DAY, oi.CreatedAt, r.CreatedAt) <= 14 THEN '8-14 days'
              ELSE 'over 14 days' END
ORDER BY MIN(DATEDIFF(DAY, oi.CreatedAt, r.CreatedAt));

---------------------------------------------------------------------------------------------------------------

USE master;
GO

CREATE LOGIN n8n_user
WITH PASSWORD = N'Samyar2253',
     CHECK_POLICY = ON;
GO

USE MavenFuzzyFactory;
GO

CREATE USER n8n_user FOR LOGIN n8n_user;
GO

ALTER ROLE db_datareader ADD MEMBER n8n_user;
GO

CREATE TABLE dbo.ReportRuns (
    RunID INT IDENTITY(1,1) PRIMARY KEY,
    RunAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    ReportWeek DATE NOT NULL,
    AlertsTriggered INT NOT NULL,
    ValidatorPassed BIT NOT NULL,
    UsedFallback BIT NOT NULL,
    LlmModel NVARCHAR(100) NULL,
    ReportText NVARCHAR(MAX) NULL
);
GO

GRANT INSERT ON dbo.ReportRuns TO n8n_user;
GO

----------------------------------------------------------------------------------------------------------------
--Q1 (dates):


SELECT CONVERT(varchar(10), MAX(WeekStart), 23) AS report_week,
       CONVERT(varchar(10), (SELECT CAST(MAX(CreatedAt) AS date) FROM dbo.Orders), 23) AS last_order_date
FROM dbo.vw_WeeklyKPIs
WHERE IsCompleteWeek = 1;

--Q2 (report week and the 8 weeks before it, 9 rows):


SELECT
    CONVERT(varchar(10), WeekStart, 23) AS WeekStart,
    Sessions,
    SessionsWithOrder,
    Orders,
    GrossRevenue,
    COGS,
    RefundUSD,
    RefundedOrders
FROM dbo.vw_WeeklyKPIs
WHERE IsCompleteWeek = 1
  AND WeekStart BETWEEN DATEADD(DAY, -56, '2015-03-09')
                    AND '2015-03-09'
ORDER BY WeekStart;

--Q3 (weeks with mature refunds):


SELECT
    CONVERT(varchar(10), WeekStart, 23) AS WeekStart,
    Orders,
    RefundedOrders
FROM dbo.vw_WeeklyKPIs
WHERE IsCompleteWeek = 1
  AND WeekStart <= DATEADD(DAY, -(14 + 6), '2015-03-19')
ORDER BY WeekStart;

--Q4 (complete, mature months only; the upper bound is the first day of the month that contains last_order_date minus refund_days):


SELECT
    p.ProductName,
    CONVERT(varchar(7), oi.CreatedAt, 120) AS Month,
    COUNT(*) AS Items,
    COUNT(r.OrderItemRefundID) AS RefundedItems
FROM dbo.OrderItems AS oi
JOIN dbo.Products AS p
    ON p.ProductID = oi.ProductID
LEFT JOIN dbo.OrderItemRefunds AS r
    ON r.OrderItemID = oi.OrderItemID
WHERE oi.CreatedAt >= '2013-01-01'
  AND oi.CreatedAt < DATEFROMPARTS(
        YEAR(DATEADD(DAY, -14, '2015-03-19')),
        MONTH(DATEADD(DAY, -14, '2015-03-19')),
        1
    )
GROUP BY
    p.ProductName,
    CONVERT(varchar(7), oi.CreatedAt, 120)
ORDER BY
    Month,
    p.ProductName;

--Q5 (channels, last 4 weeks):


SELECT
    Channel,
    DeviceType,
    SUM(Sessions) AS Sessions,
    SUM(SessionsWithOrder) AS SessionsWithOrder,
    SUM(Orders) AS Orders,
    SUM(GrossRevenue) AS GrossRevenue,
    SUM(COGS) AS COGS
FROM dbo.vw_WeeklyMart
WHERE WeekStart BETWEEN DATEADD(DAY, -21, '2015-03-09')
                    AND '2015-03-09'
GROUP BY
    Channel,
    DeviceType;


    USE MavenFuzzyFactory;

SELECT OBJECT_ID('dbo.ReportRuns', 'U') AS TableID;



SELECT TOP 5
    RunID,
    RunAt,
    ReportWeek,
    AlertsTriggered,
    ValidatorPassed,
    UsedFallback,
    LlmModel,
    ReportText
FROM dbo.ReportRuns
ORDER BY RunID DESC;