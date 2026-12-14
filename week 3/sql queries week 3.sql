CREATE TABLE customers_week3 (
  customer_id TEXT PRIMARY KEY,
  customer_name TEXT NOT NULL,
  segment TEXT NOT NULL
);

INSERT INTO customers_week3 (customer_id,customer_name,segment)
Values
('C-01','Ada Stores','Small Business'),
('C-02','Bello Ventures','Small Business'),
('C-03','Chioma Retail','Individual'),
('C-04','Dara Office Supplies','Small Business'),
('C-05','Emeka Services','Individual'),
('C-06','Farida Enterprises','Small Business'),
('C-07','Grace Trading','Individual');

SELECT customer_id, COUNT(*) AS count1
FROM customers_week3
GROUP BY customer_id
HAVING COUNT(*) > 1;

SELECT order_id, COUNT(*) AS count2
FROM sales_data
GROUP BY order_id
HAVING COUNT(*) > 1;

SELECT s.*
FROM sales_data s
LEFT JOIN customers_week3 c ON s.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

SELECT c.customer_id, c.customer_name, c.segment
FROM customers_week3 c
LEFT JOIN sales_data s
    ON c.customer_id = s.customer_id
WHERE s.customer_id IS NULL;

SELECT *
FROM sales_data
WHERE revenue IS NULL;

SELECT COUNT(*) FROM sales_data;      -- before join

SELECT COUNT(*) FROM customers_week3;        -- before join

SELECT COUNT(*)
FROM sales_data s
LEFT JOIN customers_week3 c
ON s.customer_id = c.customer_id;        -- after join

-- 1. Recorded positive sales, refund amount, and recorded net revenue
SELECT
 COALESCE(SUM(CASE WHEN revenue > 0 THEN revenue END), 0) AS recorded_positive_sales_ngn,
 COALESCE(SUM(CASE WHEN revenue < 0 THEN ABS(revenue) END), 0) AS recorded_refund_amount_ngn,
 COALESCE(SUM(revenue), 0) AS recorded_net_revenue_ngn,
 COUNT(*) FILTER (WHERE revenue IS NULL) AS missing_revenue_orders
FROM sales_data;

-- 2. Recorded net revenue by month
SELECT
  TO_CHAR(order_date, 'YYYY-MM') AS order_month,
  COALESCE(SUM(revenue), 0) AS recorded_net_revenue_ngn,
  COUNT(*) FILTER (WHERE revenue IS NULL) AS missing_revenue_orders
FROM sales_data
GROUP BY TO_CHAR(order_date, 'YYYY-MM')
ORDER BY order_month;

-- 3. Recorded net revenue by region
SELECT
  COALESCE(region, 'Unassigned') AS region,
  COALESCE(SUM(revenue), 0) AS recorded_net_revenue_ngn,
  COUNT(*) FILTER (WHERE revenue IS NULL) AS missing_revenue_orders
FROM sales_data
GROUP BY COALESCE(region, 'Unassigned')
ORDER BY recorded_net_revenue_ngn DESC;

-- 4. Recorded net revenue by product
SELECT
  COALESCE(product, 'Unassigned') AS product,
  COALESCE(SUM(revenue), 0) AS recorded_net_revenue,
  COUNT(*) FILTER (WHERE revenue IS NULL) AS missing_revenue_orders
FROM sales_data
GROUP BY COALESCE(product, 'Unassigned')
ORDER BY recorded_net_revenue DESC;

-- 5. Recorded net revenue by customer segment (keeps unmatched sales visible)
SELECT
  COALESCE(c.segment, 'Unmatched Customer') AS segment,
  COALESCE(SUM(s.revenue), 0) AS recorded_net_revenue,
  COUNT(*) FILTER (WHERE s.revenue IS NULL) AS missing_revenue_orders
FROM sales_data s
LEFT JOIN customers_week3 c ON s.customer_id = c.customer_id
GROUP BY COALESCE(c.segment, 'Unmatched Customer')
ORDER BY recorded_net_revenue DESC;

-- 6. All customers, including those without transactions
SELECT
  c.customer_id,
  c.customer_name,
  c.segment,
  COUNT(s.order_id) AS order_count,
  COALESCE(SUM(s.revenue), 0) AS recorded_net_revenue,
  COUNT(s.order_id) FILTER (WHERE s.revenue IS NULL) AS missing_revenue_count,
  CASE
    WHEN COUNT(s.order_id) = 0 THEN 'No transactions'
    WHEN COUNT(s.order_id) FILTER (WHERE s.revenue IS NULL) > 0 THEN 'Incomplete (unknown revenue)'
    ELSE 'Complete'
  END AS completeness_flag
FROM customers_week3 c
LEFT JOIN sales_data s ON c.customer_id = s.customer_id
GROUP BY c.customer_id, c.customer_name, c.segment
ORDER BY c.customer_id;

-- 7. Customers whose recorded net revenue exceeds ₦15,000
SELECT
  c.customer_id,
  c.customer_name,
  c.segment,
  COALESCE(SUM(s.revenue), 0) AS recorded_net_revenue_ngn,
  COUNT(s.order_id) FILTER (WHERE s.revenue IS NULL) AS missing_revenue_count,
  CASE
    WHEN COUNT(s.order_id) FILTER (WHERE s.revenue IS NULL) > 0 THEN 'Incomplete (unknown revenue)'
	ELSE 'Complete'
  END AS completeness_flag
FROM customers_week3 c
LEFT JOIN sales_data s ON c.customer_id = s.customer_id
GROUP BY c.customer_id, c.customer_name, c.segment
HAVING COALESCE(SUM(s.revenue), 0) > 15000
ORDER BY recorded_net_revenue_ngn DESC;	