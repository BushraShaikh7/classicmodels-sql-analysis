# classicmodels-sql-analysis
15 business questions answered in MySQL (joins, CTEs, window functions) on the Classic Models sample database

# Classic Models SQL project (database `classicmodels`, MySQL): the end-to-end portfolio project

Started 9 Dec 2026. Real-style sample database from mysqltutorial.org (fictional company, say so in the README).
Claude plays the company: gives one business question at a time (basic, then intermediate, then advanced). Bushra writes the SQL first; Claude guides only if she is stuck. All 15 questions DONE on 9 Dec 2026. Next: GitHub repo + README (started 11 Dec), then LinkedIn post, then the Oasis Infobyte Data Analytics tasks.

## The company
Classic Models sells scale-model cars through sales offices around the world. Customers are shops and companies, not individual people (customerName is the company name). Each customer has a sales rep (an employee).

## Table map (row counts to check)
- customers (122): customerNumber, customerName, contactLastName, contactFirstName, phone, addressLine1, addressLine2, city, state, postalCode, country, salesRepEmployeeNumber, creditLimit
- orders (326): orderNumber, orderDate, requiredDate, shippedDate, status, comments, customerNumber
- orderdetails (2,996): orderNumber, productCode, quantityOrdered, priceEach, orderLineNumber
- payments (273): customerNumber, checkNumber, paymentDate, amount
- products (110): productCode, productName, productLine, productScale, productVendor, productDescription, quantityInStock, buyPrice, MSRP
- productlines (7): productLine, textDescription, htmlDescription, image
- employees (23): employeeNumber, lastName, firstName, extension, email, officeCode, reportsTo, jobTitle
- offices (7): officeCode, city, phone, addressLine1, addressLine2, state, country, postalCode, territory

## Links
- orders.customerNumber -> customers.customerNumber
- orderdetails.orderNumber -> orders.orderNumber
- orderdetails.productCode -> products.productCode
- products.productLine -> productlines.productLine
- payments.customerNumber -> customers.customerNumber
- customers.salesRepEmployeeNumber -> employees.employeeNumber
- employees.officeCode -> offices.officeCode
- employees.reportsTo -> employees.employeeNumber (self link: boss)
- Revenue of a line = quantityOrdered * priceEach (sum it up from orderdetails)

## Question ladder
Basic: counts and groups, filters, sorting, one join.
Intermediate: revenue per customer / product line / month, joins across 3 or more tables, CASE WHEN, subqueries, HAVING.
Advanced: rank and dense_rank in a CTE (top N per group), running totals, month-on-month growth with lag, share of total with sum over, rank with a 4-table join.

## Progress log (9 Dec 2026, all 15 done)
- Q1 DONE: customers in total and per country, biggest first. 122 customers in 27 countries; USA 36, Germany 13, France 12 (half of all customers). Data quality catch: Norway appeared twice ('Norway  ' with trailing spaces), fixed with trim() in both select and group by. Also learned with rollup and sum(count(*)) over () for the total.
- Q2 DONE: products per product line. 7 lines, 110 products; Classic Cars 38, Vintage Cars 24, Motorcycles 13, Planes 12, Trucks and Buses 11, Ships 9, Trains 3.
- Q3 DONE: top 10 customers by credit limit. Euro+ Shopping Channel (Spain) 227,600; Mini Gifts Distributors Ltd. (USA) 210,500; top 10 spread over 8 countries, 3 in the USA. Lesson: customerName is the company.
- Q4 DONE: each customer with their sales rep (first join). Inner join gives 100 rows, left join 122: 22 customers (18%) have no sales rep. Lessons: do not add filters that were not asked for; check row counts with count(*) instead of reading the result grid.
- Q5 DONE: total revenue 9,604,190.61 (sum of quantityOrdered * priceEach).
- Q6 DONE: revenue per product line. Classic Cars 3,853,922.49 (about 40%), Vintage Cars 1,797,559.63, Motorcycles 1,121,426.12, Trucks and Buses 1,024,113.57, Planes 954,637.54, Ships 663,998.34, Trains 188,532.92; with rollup gives the grand total row.
- Q7 DONE: top 10 customers by revenue (customers, orders, orderdetails). Euro+ Shopping Channel 820,689.54, Mini Gifts Distributors 591,827.34; top 2 about 15% of revenue, top 10 about 28%.
- Q8 DONE: monthly revenue (year(), month(), group by both). 29 months (Jan 2003 to May 2005). Biggest month Nov 2003 988,025.15, Nov 2004 979,291.98. 2003 total 3.32M, 2004 total 4.52M; Jan to May grew 60% (2003 to 2004) and 43% (2004 to 2005).
- Q9 DONE: customers with no orders (left join + is null): 24 of 122 customers (about 20%) have never ordered.
- Q10 DONE: customers by credit limit band (CASE WHEN). Low 37, Medium 60, High 25 (about 30%, 49%, 20%). Lessons: CASE lines are checked top to bottom, use else, single quotes, group by the alias (not "as band" inside group by).
- Q11 DONE: top 3 products by revenue in each product line (CTE + rank() over (partition by productLine order by revenue desc), filter rank <= 3). 21 rows, no ties. Overall best product: 1992 Ferrari 360 Spider red 276,839.98. Trains smallest line (best product 82,617.12). Trucks and Buses most even.
- Q12 DONE: running total of revenue by month. Last row = 9,604,190.61 (matches Q5). Year-end totals: 3.32M (2003), 7.83M (2004). Lessons: no partition for an all-time total; order by per_year, per_month inside over( ) (year first); month-only order made the same month in different years tie; partition by year gives year-to-date (a separate useful version).
- Q13 DONE: month-on-month revenue change (lag + percentage). Pattern: rises every Oct and Nov (Oct 2003 +117.30%, Nov 2003 +92.10%, Nov 2004 +95.77%), falls in December (Dec 2003 -71.99%, Dec 2004 -56.21%). May 2005 +28.03%. Percentage = (this - previous) / previous * 100; first row NULL; do the maths in the select after the box.
- Q14 DONE: product line share of total revenue (sum(revenue) over () = grand total on every row). Classic Cars 40.13%, Vintage Cars 18.72%, Motorcycles 11.68%, Trucks and Buses 10.66%, Planes 9.94%, Ships 6.91%, Trains 1.96%; shares add up to 100.
- Q15 DONE: rank sales reps by revenue of their customers (employees, customers, orders, orderdetails; rank() over (order by total_revenue desc), no partition). 15 reps, revenue adds up to 9,604,190.61 (all 326 orders). 1 Gerard Hernandez 1,258,577.81 (7 customers); 2 Leslie Jennings 1,081,530.54 (6); 3 Pamela Castillo 868,220.55 (10, the most customers); 15 Leslie Thompson 347,533.03. Their customers add up to 98 (2 customers with a rep have no orders). About 13% of revenue from Hernandez, 24% from the top two.
- Saved queries: q1_customers_by_country.sql to q9_customers_without_orders.sql; Q10 to Q15 to be saved/collected into one file for GitHub.

## Next steps
- GitHub repo (planned name classicmodels-sql-analysis, public), README with business answers, data-quality notes (Norway trailing spaces), say classicmodels is a fictional sample database (mysqltutorial.org).
- LinkedIn post after the repo exists (story-first version was drafted; she was not happy with the drafts, so ask for a post she likes and her own messy version).
- Performance report saved in claude/sql-performance-report-dec-2026.md.
