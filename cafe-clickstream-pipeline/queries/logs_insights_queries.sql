-- ============================================================
-- CloudWatch Logs Insights queries
-- Log group: apache/access (JSON-formatted Apache access log)
-- ============================================================

-- 1. Menu visitors: count of unique visits to /cafe/menu.php over time
fields @timestamp, remoteIP
| filter request = "/cafe/menu.php"
| count(remoteIP) as Visitors by @timestamp
| sort @timestamp asc


-- 2. Purchasers: identical pattern, filtered to the order-processing endpoint
fields @timestamp, remoteIP
| filter request = "/cafe/processOrder.php"
| count(remoteIP) as Visitors by @timestamp
| sort @timestamp asc


-- Results:
--   Menu visitors (records matched)      : 49,784
--   Purchasers (records matched)         : 37,269
--   Menu visitors who did NOT purchase   : 12,515  (49,784 - 37,269)
--   Conversion rate                      : 74.86%  (37,269 / 49,784 * 100)


-- ============================================================
-- Dashboard widget queries (cafe-dashboard)
-- Log group: apache/access, geolocation-enabled log
-- ============================================================

-- 3. Cities visiting the menu the most (pie widget)
fields remoteIP, city
| filter request = "/cafe/menu.php"
| stats count() as menupopular by city
| sort menupopular desc
| limit 10


-- 4. Cities placing the most orders (log table widget)
fields remoteIP, city
| filter request = "/cafe/processOrder.php"
| stats count() as orders by city
| sort orders desc
| limit 10


-- 5. Regions visiting the website the most (pie widget)
fields remoteIP, region
| filter request = "/cafe"
| stats count() as visits by region
| sort visits desc
| limit 10


-- 6. Regions placing the most orders (bar widget)
fields remoteIP, region
| filter request = "/cafe/processOrder.php"
| stats count() as orders by region
| sort orders desc
| limit 10
