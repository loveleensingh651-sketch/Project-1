USE ecommerce;

SELECT *
FROM customers;

-- 1. total revenue by male vs female 

SELECT gender, SUM(purchase_amount) AS total_revenue, 
ROUND(SUM(purchase_amount)/(SELECT SUM(purchase_amount)
	FROM customers)*100,2) AS total_share_percantage
FROM customers
GROUP BY gender;

-- 2. customers used discounts but still spent more than average purchase amount
SELECT customer_id, SUM(purchase_amount) AS total_revenue
FROM customers
WHERE discount_applied = "Yes"
GROUP BY customer_id
HAVING SUM(purchase_amount)>(
	SELECT AVG(purchase_amount)
    FROM customers
    )
ORDER BY total_revenue DESC;

-- 3. top 5 products with highest average review rating?
SELECT item_purchased AS product, ROUND(AVG(review_rating),3) AS average_rating
FROM customers
GROUP BY item_purchased
ORDER BY average_rating DESC
LIMIT 5;

-- 4. Average purchase amount between standard and express shipping?
SELECT shipping_type, ROUND(AVG(purchase_amount),2) AS average_amount
FROM customers
WHERE shipping_type IN ("Express", "Standard")
GROUP BY shipping_type;

-- 5. Do subscribed customers spend more? 
-- Compare average spend and total revenue btw subscribed and non-subscribed
SELECT subscription_status, 
COUNT(customer_id) AS total_customers,
SUM(purchase_amount) AS total_revenue, 
ROUND(AVG(purchase_amount),2) AS avg_revenue
FROM customers
GROUP BY subscription_status
ORDER BY total_revenue DESC,avg_revenue DESC;

-- 6. which 5 products have highest percentage of purchases with discounts applied
SELECT item_purchased  AS products, 
COUNT(CASE WHEN discount_applied = "Yes" THEN 1 END)/COUNT(*) * 100 AS total_discount_applied_percantage
FROM customers
GROUP BY item_purchased
ORDER BY total_discount_applied_percantage DESC
LIMIT 5;

-- 7. Segment customers into New , Returning , and Loyal based on their 
-- total numbers of previous purchases and show the count of each segment
WITH customer_segment AS (
	SELECT customer_id, previous_purchases, 
    CASE WHEN previous_purchases = 1 THEN "New"
		WHEN previous_purchases BETWEEN 2 AND 10 THEN "Returning"
        WHEN previous_purchases > 10 THEN "Loyal"
        END AS customer_segment
	FROM customers
    )
SELECT customer_segment, COUNT(*) AS total_customers 
FROM customer_segment
GROUP BY customer_segment;

-- TOP 3 most purchased products within each category
WITH rnk AS (
	SELECT DENSE_RANK() OVER(PARTITION BY category
    ORDER BY COUNT(*) DESC) AS ranking,
    category,
    item_purchased, 
    COUNT(*) AS total_customers
    FROM customers
    GROUP BY category, item_purchased
    )
SELECT *
FROM rnk
WHERE ranking <=3;

-- 9. are customers who are repeat buyers( more than 5 times) 
-- also likely to be subscribed
SELECT COUNT(CASE WHEN previous_purchases>5 AND subscription_status ="Yes" THEN 1 END)/COUNT(*) * 100 AS subscribed_and_repeated,
	COUNT(CASE WHEN previous_purchases>5 AND subscription_status ="No" THEN 1 END)/COUNT(*) * 100 AS repeated,
    COUNT(CASE WHEN subscription_status ="Yes" THEN 1 END)/COUNT(*) * 100 AS subscribed
FROM customers;

-- SELECT 
--     CASE 
--         WHEN previous_purchases > 5 THEN 'Repeat Buyer (>5)' 
--         ELSE 'Non-Repeat Buyer (<=5)' 
--     END AS buyer_type,
--     COUNT(*) AS total_customers,
--     COUNT(CASE WHEN subscription_status = 'Yes' THEN 1 END) AS subscribed_customers,
--     ROUND(
--         COUNT(CASE WHEN subscription_status = 'Yes' THEN 1 END) * 100.0 / COUNT(*), 
--         2
--     ) AS subscription_rate_pct
-- FROM customers
-- GROUP BY 
--     CASE 
--         WHEN previous_purchases > 5 THEN 'Repeat Buyer (>5)' 
--         ELSE 'Non-Repeat Buyer (<=5)' 
--     END;

CREATE DATABASE UCI_Retail;
