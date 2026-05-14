-- create table
create table retail_sales
      (
			transactions_id	INT PRIMARY KEY,
			sale_date DATE,
			sale_time TIME,
			customer_id INT,
			gender VARCHAR(50),
			age INT,
			category VARCHAR(25),
			quantity INT,
			price_per_unit FLOAT,
			cogs FLOAT,
			total_sale FLOAT
	  )
select * from retail_sales

-- Removing null values
select * from retail_sales
where transactions_id is null or
			sale_date is null or
			sale_time is null or
			customer_id is null or
			gender is null or
			age is null or
			category is null or
			quantity is null or
			price_per_unit is null or
			cogs is null or
			total_sale is null;
 
delete from retail_sales
where transactions_id is null or
			sale_date is null or
			sale_time is null or
			customer_id is null or
			gender is null or
			age is null or
			category is null or
			quantity is null or
			price_per_unit is null or
			cogs is null or
			total_sale is null;

--- Data exploration
-- how many sales we had
select count(*) AS Total_sales
from retail_sales
-- how many unique cutomers we have
select count( distinct customer_id) AS Total_customers
from retail_sales

select distinct category
from retail_sales

-- Data analysis and busines key problems and Answers
-- Q.1 Write a SQL query to retreive all columns for sales made on 2022-11-05
select *
from retail_sales
where sale_date = '2022-11-05' ;

-- Q.2 Write a SQL query to retreive all the transactions where the category is clothing and the quntity sold is more than 4 in the month of nov-2022

select *
from retail_sales
where category = 'Clothing'
and quantity >= 4
and TO_CHAR(sale_date, 'YYYY-MM') = '2022-11';

-- Q.3 Write a SQL query to calculate the total sales (total_sales) for each category

select category,
sum(total_sale) as total_sales_per_category,
--count(*) as total_orders_per_category
from retail_sales
group by category ;

-- Q.4 Write a SQL query to find the average age of customers who purchased items from the 'beauty' category
select round(avg(age), 2)
from retail_sales
where category = 'Beauty'

-- Q.5 Write a SQL query to find all transactions where the total sale is greater than 1000
select *
from retail_sales
where total_sale > 1000

-- Q.6 Write a SQL query to find the total number of transactions (transactions_id) made by each gender in each category

select category, gender,
count(*) as total_transactions
from retail_sales
group by category, gender
Order by 1

-- Q.7 Write a SQL query to calc. the average sale for each month. find out best selling month in each year
select 
		year,
		month,
		avg_sale
from (
		select 
		extract(year from sale_date) as year,
		extract(month from sale_date) as month,
		--year(sale_date), in MS server
		--month(sale-date),  in MS server
		avg(total_sale) as avg_sale,
		rank() over(partition by extract(year from sale_date) order by avg(total_sale) desc) as rank
		from retail_sales
		group by 1,2
		--order by 1,3 desc
	) as t1
where rank = 1

-- Q.8 Write a SQL query to find the top 5 customers based on the highest total sales
select customer_id,
 		sum(total_sale)
from retail_sales
group by 1
order by 2 desc
limit 5

-- Q.9 Write a SQL query to find the number of unique customers who purchased items from each category
select 
	category,
	count( distinct customer_id) as count_of_unique_cs
from retail_sales 
group by 1
order by 1

-- Q.10 Write a SQL query to create each shift and number of orders ( example morning <=12, Afternoon Between 12 & 17, Evening >17)
with hourly_sale as
(
select *,
		case 
			when extract(hour from sale_time) < 12  then 'Morning'
			when extract(hour from sale_time) Between 12 and 17 then 'Afternoon'
			else 'Evening'
		end shift
from retail_sales
)
select 
	shift,
	count(*) total_orders
from hourly_sale
group by shift

-- Q.11 Find the month with the highest total sales across all years combined
select
	extract(month from sale_date) as month, 
	sum(total_sale) as total_sale
from retail_sales
group by extract(month from sale_date)
order by total_sale desc
limit 1

-- Q.12 Write a query to find customers who have made more than 5 transactions.
select 
    customer_id,
    count(transactions_id) AS total_transactions
from retail_sales
group by customer_id
having count(transactions_id) > 5
order by total_transactions desc;

-- Q.13 Calculate the profit (total_sale - cogs) for each transaction and find the top 10 most profitable transactions.
select transactions_id, (total_sale - cogs) as profit
from retail_sales
--group by 1
order by 2 desc
limit 10

-- Q.14 Find the average quantity sold per category per gender.
select 
	category,
	gender,
	round(avg(quantity), 2) as avg_quantity
from retail_sales
group by 1,2

-- Q.15 Write a query to find the age group that spends the most, using these buckets:
Young: age < 30, Middle-aged: 30–50, Senior: > 50

with age_group as 
(
select *,
	case
		when age < 30 then 'Young'
		when age between 30 and 50 then 'Middle-aged'
		else 'Senior'
	end as age_group
from retail_sales
)
select age_group, sum(total_sale) as total_sales
from age_group
group by age_group
order by total_sales desc
limit 1

-- Q.16 Find the percentage contribution of each category to the overall total sales.

/* 
select 
    category,
    sum(total_sale) as category_sales,
    round(sum(total_sale) / (select sum(total_sale) from retail_sales) * 100, 2) as percentage
from retail_sales
group by category
order by percentage desc;
*/

select 
    category,
    sum(total_sale) as category_sales,
    round(sum(total_sale)::numeric / (select sum(total_sale) from retail_sales)::numeric * 100, 2) as percentage
from retail_sales
group by category
order by percentage desc;

-- Q.17 Retrieve customers who purchased from at least 2 different categories.
select 
    customer_id,
    count(distinct category) as category_count
from retail_sales
group by customer_id
having count(distinct category) >= 2
order by category_count desc;

--Q.18 Find the best performing day of the week by average sales.
select 
    to_char(sale_date, 'Day') as day,
    round(avg(total_sale):: numeric,2) as avg_sale
from retail_sales
group by to_char(sale_date, 'Day')
order by avg_sale desc
limit 1;

-- Q.19 Write a query to rank customers by their total spending within each category using window functions.
select
    customer_id,
    category,
    sum(total_sale) as total_spending,
    rank() over(partition by category order by sum(total_sale) desc) as rank
from retail_sales
group by customer_id, category
order by category, rank;

-- Q.20 Find customers whose total spending is above the average total spending of all customers.
select
    customer_id,
    sum(total_sale) as total_spending
from retail_sales
group by customer_id
having sum(total_sale) > (select avg(total_sale) from retail_sales)
order by total_spending desc;

-- Q.21 Write a query to show month-over-month sales growth for each year.
with monthly_sales as (
    select
        extract(year from sale_date) as year,
        extract(month from sale_date) as month,
        sum(total_sale) as total_sales
    from retail_sales
    group by 1, 2
)
select
    year,
    month,
    total_sales,
    lag(total_sales, 1) over(partition by year order by month) as prev_month_sales,
    total_sales - lag(total_sales, 1) over(partition by year order by month) as mom_growth
from monthly_sales
order by year, month;

-- Q.22 Find the top selling category for each shift (Morning, Afternoon, Evening).
with shift_table as (
    select *,
        case 
            when extract(hour from sale_time) < 12 then 'Morning'
            when extract(hour from sale_time) between 12 and 17 then 'Afternoon'
            else 'Evening'
        end as shift
    from retail_sales
),
shift_sales as (
    select 
        category, 
        shift, 
        sum(total_sale) as total_sales,
        rank() over(partition by shift order by sum(total_sale) desc) as rank
    from shift_table
    group by 1, 2
)
select category, shift, total_sales
from shift_sales
where rank = 1
order by total_sales desc;

-- Q.23 Identify repeat customers — customers who made purchases on more than one distinct date.
select 
    customer_id,
    count(distinct sale_date) as purchase_days
from retail_sales
group by customer_id
having count(distinct sale_date) > 1
order by purchase_days desc;

-- Q.24 Write a query to find the running total of sales ordered by date.
select
    sale_date,
    sum(total_sale) as daily_sales,
    sum(sum(total_sale)) over(order by sale_date) as running_total
from retail_sales
group by sale_date
order by sale_date;

-- Q.25 Find the category with the highest profit margin, where profit margin = (total_sale - cogs) / total_sale * 100.
select
    category,
    sum(total_sale) as total_sales,
    sum(cogs) as total_cogs,
    round((sum(total_sale) - sum(cogs))::numeric / sum(total_sale)::numeric * 100, 2) as profit_margin
from retail_sales
group by category
order by profit_margin desc
limit 1;

-- End of project







