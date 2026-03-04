show databases;
use customer_acquisition;
show tables;
 

select * from customers;

select * from orders;
select * from marketing_spend;

select count(*) as customers_count from customers; -- total number of rows of customer table
select count(*) as customers_count from orders; -- total number of rows of orders table
select count(*) as customers_count from marketing_spend; -- total number of rows in table marketing_spend;

select distinct(acquisition_channel) from customers;

-- Which channel brings the most customers?


select acquisition_channel, count(customer_id) as total_customers
from customers
group by acquisition_channel
order by total_customers desc;

-- What is the total marketing spend per channel?

select channel, round(sum(spend),2) as total_amount 
from marketing_spend
group by channel
order by total_amount desc;

-- What is the Customer Acquisition Cost (CAC) per channel?

with spend_data as (
    select channel, sum(spend) AS total_spend
    from marketing_spend
    group by channel
),
customer_data AS (
    select acquisition_channel as channel, count(*) AS total_customers
    from customers
    group by acquisition_channel
)
select 
    s.channel,
    s.total_spend,
    c.total_customers,
    round(s.total_spend / c.total_customers, 2) as CAC
from spend_data s
join customer_data c
    on s.channel = c.channel;

-- Which channel brings the highest total revenue?
select 
    c.acquisition_channel as channel,
    round(sum(o.order_amount),2) as total_revenue
from orders o
join customers c
    on o.customer_id = c.customer_id
group by c.acquisition_channel
order by total_revenue desc;

-- What is the average revenue per customer by channel?
select 
    c.acquisition_channel as channel,
    round(sum(o.order_amount) / count(distinct c.customer_id), 2) as avg_revenue_per_customer
from orders o
join customers c on o.customer_id = c.customer_id
group by c.acquisition_channel
order by avg_revenue_per_customer desc;

-- How many clicks does each channel generate?

select 
    channel,
    sum(clicks) AS total_clicks
from marketing_spend
group by channel
order by total_clicks desc;

-- What is the conversion rate (clicks → customers) per channel?
with click_data as (
    select channel, sum(clicks) AS total_clicks
    from marketing_spend
    group by channel
),
customer_data as (
    select acquisition_channel as channel,
           count(*) as total_customers
    from customers
    group by acquisition_channel
)
select 
    c.channel,
    c.total_clicks,
    cu.total_customers,
    round((cu.total_customers / c.total_clicks)*100, 2) as conversion_rate
from click_data c
join customer_data cu
    on c.channel = cu.channel
order by conversion_rate desc;








