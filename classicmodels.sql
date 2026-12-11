-- The company: Classic Models sells scale-model cars through sales offices worldwide. 
-- Its customers are shops and companies, and each has a sales rep. 
-- The questions go from basic to intermediate to advanced.

-- Business question 1 (basic). 
-- The sales director says: "How many customers do we have in total, and how many in each country? 
-- Show the biggest country first."

use classicmodels;
select * from customers;

-- FIRST WAY 
select count(customerNumber), trim(country) 
from customers
group by trim(country)
order by count(customerNumber) desc;
select count(customerNumber) from customers;

-- SECOND WAY with rollup
select count(customerNumber), trim(country) 
from customers
group by trim(country)
with rollup
order by count(customerNumber) desc;

-- THIRD WAY the total beside every country, with a window function.
select count(customerNumber), trim(country),
sum(count(*)) over() as total_customers
from customers
group by trim(country)
order by count(customerNumber) desc;

-- Business question 2 (basic). 
-- The merchandising manager asks: "What product lines do we sell, and how many products are in each line?
-- Show the biggest line first."
select * from products;
select count(productName), productLine
from products 
group by productline
order by count(productName) desc;

-- Business question 3 (basic). 
-- The finance director asks: "Who are our 10 customers with the highest credit limit? 
-- Show the customer name, country and credit limit, biggest first."
select customerName, country, max(creditLimit) as highest_credit_limit
from customers
group by customerName, country
order by highest_credit_limit desc
limit 10;
select max(creditLimit) as highest_credit_limit from customers; 

-- Business question 4 (your first join).
--  The sales director asks: "Show me every customer with the name of the sales rep who looks after them: 
-- customer name, country, and the rep's first and last name. Sort by customer name."
select* from employees;

select c.customerName, e.firstName, e.lastName, c.country
from customers c
join employees e
on c.salesRepEmployeeNumber = e.employeeNumber
order by c.customerName;

select count(customerNumber), count(salesRepEmployeeNumber), sum(salesRepEmployeeNumber is null) as no_rep
from customers;

-- Business question 5 (basic). The CEO asks: "What is our total sales revenue across all orders?"
 select sum(quantityOrdered*priceEach) as total_revenue from orderdetails;

-- Business question 6 (intermediate).
--  The merchandising manager asks: "How much revenue does each product line bring in? Show the biggest first."
select sum(o.quantityOrdered*o.priceEach) as total_revenue, p.productLine
from orderdetails o
left join products p
on o.productCode = p.productCode
group by p.productLine
with rollup
order by total_revenue desc;

-- Business question 7 (intermediate). 
-- The sales director asks: "Who are our top 10 customers by revenue? 
-- Show the company name, country and total revenue, biggest first"
select sum(d.quantityOrdered*d.priceEach) as total_revenue, c.customerName, c.country
from orders o
join customers c
on o.customerNumber = c.customerNumber
join orderdetails d
on d.orderNumber=o.orderNumber
group by c.customerName, c.country
order by total_revenue desc
limit 10 ;

-- Business question 8 (intermediate). 
-- The finance director asks: "What is our revenue for each month, in date order? 
-- Show the year, the month and the revenue."
select sum(d.quantityOrdered*d.priceEach) as revenue, year(o.orderDate) as per_year, month(o.orderDate) as per_month
from orders o
join orderdetails d
on o.orderNumber = d.orderNumber
group by year(o.orderDate),month(orderDate)
order by per_year, per_month desc;

-- Business question 9 (intermediate). 
-- The marketing manager asks: "Which customers have never placed an order? 
-- Show the company name and country, sorted by name, and tell me how many there are."
select count(c.customerName), o.orderNumber, c.country
from customers c 
left join orders o 
on c.customerNumber = o.customerNumber
where o.orderNumber is null
group by o.orderNumber, c.country;

-- Business question 10 (intermediate). 
-- The finance director asks: "Group our customers by credit limit:
-- Low (under 50,000), Medium (50,000 to 100,000) and High (over 100,000). How many customers are in each group?"

select 
CASE WHEN creditLimit <= 50000 then 'Low'
WHEN creditLimit > 50000 and creditLimit < 100000 then 'Medium'
WHEN creditLimit > 100000 then 'High'
end as band,
count(*) as customers
from customers 
group by band;

-- Business question 11 (advanced).
--  The merchandising manager asks: "What are the top 3 products by revenue in each product line?"

with product_revenue  as
(select sum(d.quantityOrdered * d.priceEach) as total_revenue, p.productName, l.productLine
from orderdetails d
join products p
on d.productCode = p.productCode 
join productlines l
on p.productLine = l.productLine
group by p.productName, l.productLine),

ranked as
(select total_revenue, productName, productLine,
rank() over( partition by productLine order by total_revenue desc) as product_rank
from product_revenue)

select * from ranked 
where product_rank <= 3
order by productLine, product_rank ;

 -- Q12 (advanced), from the finance team: 
 -- "Show the running total of revenue month by month, so we can see how total sales have built up since the first order.
 
 with running_total as
 (
 select sum(d.quantityOrdered*d.priceEach) as total_revenue, year(o.orderDate) as per_year, month(o.orderDate)  as per_month
 from orders o 
 left join orderdetails d
 on o.orderNumber = d.orderNumber
 group by year(o.orderDate), month(o.orderDate))
,
sums as ( select per_year,per_month,
sum(total_revenue) over ( order by per_year,per_month) as time_span
from running_total
)
select * from sums
order by per_year, per_month;

-- Q13 (advanced), 
-- from the finance team: "How much did revenue grow or shrink compared with the previous month, 
-- in money and as a percentage?"

with revenue_growth as 
(
select sum(d.quantityOrdered * d.priceEach) as total_revenue,
year(o.orderDate) per_year, month(o.orderDate) as per_month
from orders o
left join orderdetails d
on o.orderNumber = d.orderNumber
group by per_year, per_month
),
shrinkage as 
(
select per_year, per_month, total_revenue,
lag(total_revenue) over (order by per_year, per_month) as prev_revenue 
from revenue_growth
)
select per_year, per_month, total_revenue, prev_revenue,
round(total_revenue - prev_revenue,2) as change_amount,
round((total_revenue - prev_revenue)/ prev_revenue*100, 2) as percent_amount
from shrinkage
order by per_year, per_month;

-- Q14 (advanced), from the sales director: "What share of our total revenue does each product line bring in?"

with sales_revenue as
(
select sum(d.quantityOrdered*priceEach) as revenue, l.productLine
from orderdetails d
left join products p
on d.productCode = p.productCode
left join productlines l
on p.productLine = l.productLine
group by l.productLine
),
shares as
(
select revenue, productLine, 
sum(revenue) over () as total_revenue
from sales_revenue 
)
select round((revenue/ total_revenue*100),2) as percent, productLine
from shares
order by productLine;

-- Q15 (advanced), from the sales director: "Rank our sales reps by the revenue their customers have brought in."
with sales_reps as
(
select count(distinct(c.customerNumber)) as customer, e.firstName, e.lastName, sum(quantityOrdered*priceEach) as total_revenue
from customers c
join employees e
on c.salesRepEmployeeNumber = e.employeeNumber
join orders o
on o.customerNumber = c.customerNumber
join orderdetails d
on o.orderNumber = d.orderNumber
group by e.firstName, e.lastName
)
, ranked as 
( select total_revenue, customer, firstName, lastName,
rank() over (order by total_revenue desc) as rep_rank
from sales_Reps
)
select rep_rank, total_revenue, firstName, lastName, customer
from ranked 
order by rep_rank 
;


