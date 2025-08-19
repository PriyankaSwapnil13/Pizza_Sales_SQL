use Pizza_Sales
go

select * from [dbo].[Pizza_Sales];

--Retrive the Total Number of Order Placed.

select count(distinct order_id) as Total_Orders from [dbo].[Pizza_Sales];

--Calculate the total revenue generated from pizza sales.

select cast(sum (total_price) as decimal (18,2)) as Total_Revenue from [dbo].[Pizza_Sales];

--Identitfy the highest - priced Pizza.

select Top 5 pizza_name, total_price
from [dbo].[Pizza_Sales]
order by total_price desc ;

--Identify the most common pizza size ordered.

select pizza_size, COUNT(order_details_id) as order_count
from [dbo].[Pizza_Sales]
group by pizza_size 
order by order_count desc;

--List the Top 5 most ordered pizza type along with their quntities.

select Top 5 
pizza_name, 
sum(cast(quantity as int)) as Total_Quantity
from [dbo].[Pizza_Sales]
group by pizza_name  
order by Total_Quantity desc;

--Find the total quantity of each pizza category ordered.

select Top 5 pizza_category,
sum(cast(quantity as int)) as Total_Quantity
from [dbo].[Pizza_Sales]
group by pizza_category 
order by Total_Quantity desc;

-- Determine the distribution of orders by hour of the day.

select datepart(hour, order_time) as hour,
count(order_id) as order_count
from [dbo].[Pizza_Sales]
group by datepart(hour, order_time)
order by order_count desc;

--Find the category wise distribution of pizzas.

select pizza_category, count(pizza_name) as Count_Pizza_Name
from [dbo].[Pizza_Sales]
group by pizza_category
order by Count_Pizza_Name desc;

--group the orders by date and calculate the average number
--of pizzas ordered per day

select avg(Total_Quantity) as Avg_Daily_Quantity
from(
select 
convert(date, order_date) as Order_date,
sum(cast(quantity as int)) as Total_Quantity
from [dbo].[Pizza_Sales]
group by convert(date, order_date)
) as Daily_Totals;


--Determine the top 3 most ordered pizza types based on revenue.

select top 3 pizza_name,
sum(total_price) as Revenue
from [dbo].[Pizza_Sales]
group by pizza_name
order by Revenue desc;

--Calculate the percentage contribution of 
--each pizza type to total revenue.

select pizza_category,
sum(total_price) as Revenue
from [dbo].[Pizza_Sales]
group by pizza_category
order by Revenue desc;

select 
pizza_category,
round(sum(total_price)*100.0 /
(select sum(total_price) 
from [dbo].[Pizza_Sales]),2) as Revenue_Percentage
from [dbo].[Pizza_Sales]
group by pizza_category
order by Revenue_Percentage desc;

--Analyze the cumulative revenue generated over time.

select 
convert(date, order_date) as Order_date,
sum(total_price) as Revenue
from [dbo].[Pizza_Sales]
group by order_date;

--With Cumulative Revenue

WITH DailySales AS (
SELECT 
CONVERT(DATE, order_date) AS Order_Date,
SUM(total_price) AS Revenue
FROM [dbo].[Pizza_Sales]
GROUP BY CONVERT(DATE, order_date)
)
SELECT 
Order_Date,
Revenue,
SUM(Revenue) OVER (ORDER BY Order_Date) AS Cum_Revenue
FROM DailySales
ORDER BY Order_Date;

--Determine the Top 3 most ordered pizza types 
--based on revenue for each pizza Category.

select pizza_category,
pizza_name,
sum(total_price) as Revenue
from [dbo].[Pizza_Sales]
group by pizza_category, pizza_name;

--

select pizza_category, pizza_name, Revenue,
rank() Over (partition by pizza_category order by revenue desc) as rn
from
(select pizza_category,
pizza_name,
sum(total_price) as Revenue
from [dbo].[Pizza_Sales]
group by pizza_category, pizza_name) as a;

--
select pizza_category, pizza_name, Revenue 
from
(select pizza_category, pizza_name, Revenue,
rank() Over (partition by pizza_category order by revenue desc) as rn
from
(select pizza_category,
pizza_name,
sum(total_price) as Revenue
from [dbo].[Pizza_Sales]
group by pizza_category, pizza_name) as a) as b
where rn <= 3;