USE customer_database
-- total revenue comparsion between male and female buyers
select gender Gender, SUM(purchase_amount) Revenue
from customer 
group by gender;

-- which customers used a discount but still spent more than the avg purchase amount?

SELECT customer_id, purchase_amount
from customer
where discount_applied = 'Yes' AND 
purchase_amount>(select AVG(purchase_amount) from customer);

-- top 5 products with highest avg review ratings

select item_purchased, ROUND(AVG(review_rating),2) as rating
from customer
group by item_purchased
order by rating DESC limit 5;

-- compare the avg purchase amount based on shipping type express or standard

select shipping_type, round(AVG(purchase_amount),2)
from customer
where shipping_type IN ('Standard','Express')
group by shipping_type;

-- compared total spent and avg spent between subbed and non subbed customers

select COUNT(customer_id),subscription_status,SUM(purchase_amount),ROUND(avg(purchase_amount),2)
from customer
group by subscription_status; 

-- which 5 products have the highest percentage of purchases with discount applied?
Select item_purchased,
SUM(CASE WHEN discount_applied = 'Yes' THEN 1 ELSE 0 END)/COUNT(*) * 100 AS discounted_purchases
FROM customer
Group by item_purchased
Order by discounted_purchases DESC LIMIT 5;

-- segment customers into new,returning and loyal based on their total no of prev purchases and show count of each segment
SELECT 
customer_segment,
COUNT(*) AS customer_count
FROM
( SELECT customer_id,
	CASE WHEN MAX(previous_purchases) = 1 THEN "New"
         WHEN MAX(previous_purchases) between 2 AND 10 THEN "Returning"
         ELSE "Loyal" 
	END AS customer_segment
from customer
GROUP BY customer_id
) AS segmented
GROUP BY customer_segment;
         
-- top 3 purchased products within each category
WITH ranked_products AS(
SELECT
category,
item_purchased,
COUNT(*) AS purchase_count,
ROW_NUMBER() OVER (PARTITION BY category
ORDER BY COUNT(*) DESC) AS rank_in_category
FROM customer
GROUP BY category, item_purchased
)
SELECT 
category,
item_purchased,
purchase_count
FROM ranked_products
WHERE rank_in_category<=3;

-- are customers who are repeat buyers (more than 5 previous purchases) also likely to subscribe?
SELECT subscription_status,
COUNT(customer_id) AS repeated_buyers
FROM customer
WHERE previous_purchases>5
GROUP BY subscription_status;

-- check revenue by age group
SELECT age_group, SUM(purchase_amount) as revenue
FROM customer
GROUP BY age_group
ORDER BY revenue DESC;