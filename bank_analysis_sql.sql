create database bank_analysis ;
use bank_analysis ;
select count(*) from accounts ;
select count(*) from branches ;
select count(*) from card_transactions ;


select count(*) from customers ;
select count(distinct customer_id) from customers ;
select customer_id , count(*) as repeated_id from customers group by customer_id having count(*) > 1;
select * from customers where first_name or Last_name is null ;
select * from customers where city is null ;
select customer_id , first_name , last_name , date_of_birth from customers where date_of_birth is null ;
 select city , count(*) as number_of_customers from customers group by city ;
 select customer_segment , count(customer_id) as total_customers from customers group by customer_segment having total_customers > 40 order by total_customers desc;
 select customer_id , count(*) as repeated_ds from customers  group by customer_id having count(*) > 1; 
 select customer_id , count(*) as no_of_acc from accounts group by customer_id having count(*) > 1 order by no_of_acc desc ;
 select customer_id , count(*) as no_accounts , account_status from accounts where account_status = 'active' group by customer_id having count(*) > 1 order by no_accounts desc ;
 select customer_id , count(*) as no_accounts , account_status from accounts group by customer_id having count(*) > 1 and account_status = 'active' order by no_accounts desc ;
 select account_status , count(account_id) , sum(opening_balance) as open_bal from accounts group by account_status order by open_bal desc ;
  select b.branch_id , b.branch_name , count(a.account_id) as no_acc , sum(a.opening_balance ) as open_bal 
  from accounts a inner join branches b on b.branch_id = a.branch_id group by branch_name , branch_id  order by open_bal desc ; 
 select b.branch_id , b.branch_name, count(distinct a.customer_id) as total_customers from branches b inner join accounts a on b.branch_id = a.branch_id group by b.branch_id , b.branch_name order by total_customers desc ;   
 select a.customer_id , count( distinct b.branch_id) as total_branches , count(a.account_id) as total_accounts from branches b inner join accounts a on b.branch_id = a.branch_id group by
a.customer_id having count(a.account_id) > 1 and count( distinct b.branch_id) > 1 order by total_branches desc ;
select c.customer_id , c.first_name , c.last_name , count(distinct t.transaction_id ) as total_transactions , sum(t.amount) as total_transaction_value from transactions t join accounts a on t.account_id = a.account_id
join customers c on c.customer_id = a.customer_id where transaction_status = 'successful' group by c.customer_id , c.first_name , c.last_name order by total_transaction_value desc ;
select c.city , count(distinct c.customer_id ) as total_customers , count(distinct t.transaction_id ) as total_transactions , sum(t.amount) as total_transaction_value from 
 transactions t join accounts a on t.account_id = a.account_id
join customers c on c.customer_id = a.customer_id where transaction_status = 'successful' group by c.city order by total_transaction_value desc ;

WITH customer_revenue AS (
    SELECT
        c.city,
        c.customer_id,
        c.first_name,
        c.last_name,
        SUM(t.amount) AS total_transaction_value
    FROM customers c
    JOIN accounts a
        ON c.customer_id = a.customer_id
    JOIN transactions t
        ON a.account_id = t.account_id
    WHERE t.transaction_status = 'success'
    GROUP BY
        c.city,
        c.customer_id,
        c.first_name,
        c.last_name
),

customer_ranking AS (
    SELECT
        city,
        customer_id,
        first_name,
        last_name,
        total_transaction_value,
        rank() OVER (
            PARTITION BY city
            ORDER BY total_transaction_value DESC
        ) AS customer_rank
    FROM customer_revenue
)

SELECT
    city,
    customer_id,
    first_name,
    last_name,
    total_transaction_value,
    customer_rank
FROM customer_ranking
WHERE customer_rank <= 3
ORDER BY city, customer_rank;

SELECT
    transaction_status,
    COUNT(*) AS total_records
FROM transactions
GROUP BY transaction_status;

select * from transactions ;
select date_format(transaction_datetime , '%y-%m') as monthly , transaction_type , count( transaction_id) as total_transactions , sum(amount) as total_value from transactions 
where transaction_status = 'success' group by date_format(transaction_datetime , '%y-%m') , transaction_type order by monthly , transaction_type ;

SELECT
    COUNT(*) AS total_transactions,

    SUM(CASE
        WHEN transaction_status = 'Success' THEN 1
        ELSE 0
    END) AS successful_transactions,

    SUM(CASE
        WHEN transaction_status = 'Failed' THEN 1
        ELSE 0
    END) AS failed_transactions,

    SUM(CASE
        WHEN transaction_status = 'Reversed' THEN 1
        ELSE 0
    END) AS reversed_transactions,

    SUM(CASE
        WHEN transaction_status = 'Pending' THEN 1
        ELSE 0
    END) AS pending_transactions,

    ROUND(
        SUM(CASE WHEN transaction_status = 'Success' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS success_rate,

    ROUND(
        SUM(CASE WHEN transaction_status = 'Failed' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS failure_rate

FROM transactions;

WITH monthly_transactions AS (
    SELECT
        DATE_FORMAT(transaction_datetime, '%Y-%m') AS transaction_month,
        SUM(amount) AS monthly_transaction_value
    FROM transactions
    WHERE transaction_status = 'Success'
    GROUP BY DATE_FORMAT(transaction_datetime, '%Y-%m')
),

monthly_growth AS (
    SELECT
        transaction_month,
        monthly_transaction_value,

        LAG(monthly_transaction_value) OVER (
            ORDER BY transaction_month
        ) AS previous_month_value

    FROM monthly_transactions
)

SELECT
    transaction_month,
    monthly_transaction_value,
    previous_month_value,

    ROUND(
        (monthly_transaction_value - previous_month_value)
        * 100.0 / NULLIF(previous_month_value, 0),
        2
    ) AS growth_percentage

FROM monthly_growth
ORDER BY transaction_month;

with customer_monthly_transactions as (
select c.customer_id, c.customer_name , date_format(t.transaction_date, '%y-%m') as transaction_month ,
sum(t.amount) as monthly_transaction_value 
from customers c join accounts a on c.customer_id = a.customer_id join transaction t on a.account_id = t.account_id 
where t.transaction_status = 'success' 
group by 
c.customer_id , c.customer_name , date_format(t.transaction_date, '%y-%m'),

average_monthly_value AS (
select 
avg( monthly_transaction_value) as overall_avg_monthly_value 
from customer_monthly_transactions )
select m.customer_id, m.customer_name , m.transaction_month, m.monthly_transaction_value, 
ROUND(a.overall_avg_monthly_value, 2) AS overall_avg_monthly_value,
round(m.monthly_transaction_value - a.overall_avg_monthly_value,2) as difference_from_average
from customer_monthly_transactions m cross join average_monthly_value a 
where m.monthly_transaction_value > a.overall_avg_monthly_value
order by m.monthly_transaction_value desc;

WITH customer_monthly_transactions AS (
    SELECT
        c.customer_id,
        c.customer_name,
        DATE_FORMAT(t.transaction_date, '%Y-%m') AS transaction_month,
        SUM(t.amount) AS monthly_transaction_value

    FROM customers c
    JOIN accounts a
        ON c.customer_id = a.customer_id
    JOIN transactions t
        ON a.account_id = t.account_id

    WHERE t.transaction_status = 'Success'

    GROUP BY
        c.customer_id,
        c.customer_name,
        DATE_FORMAT(t.transaction_date, '%Y-%m')
),

average_monthly_value AS (
    SELECT
        AVG(monthly_transaction_value) AS overall_avg_monthly_value
    FROM customer_monthly_transactions
)

SELECT
    m.customer_id,
    m.customer_name,
    m.transaction_month,
    m.monthly_transaction_value,
    ROUND(a.overall_avg_monthly_value, 2) AS overall_avg_monthly_value,

    ROUND(
        m.monthly_transaction_value - a.overall_avg_monthly_value,
        2
    ) AS difference_from_average

FROM customer_monthly_transactions m
CROSS JOIN average_monthly_value a

WHERE m.monthly_transaction_value > a.overall_avg_monthly_value

ORDER BY m.monthly_transaction_value DESC;

WITH monthly_transactions AS (
    SELECT
        c.customer_id,
        c.first_name,
        DATE_FORMAT(t.transaction_datetime, '%Y-%m') AS transaction_month,
        SUM(t.amount) AS monthly_transaction_value

    FROM customers c

    JOIN accounts a
        ON c.customer_id = a.customer_id

    JOIN transactions t
        ON a.account_id = t.account_id

    WHERE t.transaction_status = 'Success'

    GROUP BY
        c.customer_id,
        c.first_name,
        DATE_FORMAT(t.transaction_datetime, '%Y-%m')
),

ranked_transactions AS (
    SELECT
        customer_id,
        first_name,
        transaction_month,
        monthly_transaction_value,

        DENSE_RANK() OVER (
            PARTITION BY customer_id
            ORDER BY monthly_transaction_value DESC
        ) AS month_rank

    FROM monthly_transactions
)

SELECT
    customer_id,
    first_name,
    transaction_month,
    monthly_transaction_value,
    month_rank

FROM ranked_transactions

WHERE month_rank = 1

ORDER BY customer_id;

WITH monthly_transactions AS (
    SELECT
        c.customer_id,
        c.first_name,
        DATE_FORMAT(t.transaction_datetime, '%Y-%m') AS transaction_month,
        SUM(t.amount) AS monthly_transaction_value

    FROM customers c

    JOIN accounts a
        ON c.customer_id = a.customer_id

    JOIN transactions t
        ON a.account_id = t.account_id

    WHERE t.transaction_status = 'Success'

    GROUP BY
        c.customer_id,
        c.first_name,
        DATE_FORMAT(t.transaction_datetime, '%Y-%m')
),

transaction_comparison AS (
    SELECT
        customer_id,
        first_name,
        transaction_month,
        monthly_transaction_value,

        LAG(monthly_transaction_value, 1) OVER (
            PARTITION BY customer_id
            ORDER BY transaction_month
        ) AS previous_month_value,

        LAG(monthly_transaction_value, 2) OVER (
            PARTITION BY customer_id
            ORDER BY transaction_month
        ) AS two_months_ago_value

    FROM monthly_transactions
)

SELECT
    customer_id,
    first_name,
    transaction_month,
    monthly_transaction_value AS current_month_value,
    previous_month_value,
    two_months_ago_value

FROM transaction_comparison

WHERE
    monthly_transaction_value < previous_month_value
    AND previous_month_value < two_months_ago_value

ORDER BY customer_id;
select * from accounts ;
select * from transactions ;

WITH monthly_transactions AS (
    SELECT
        c.customer_id,
        c.first_name,
        DATE_FORMAT(t.transaction_datetime, '%Y-%m') AS transaction_month,
        SUM(t.amount) AS monthly_transaction_value

    FROM customers c

    JOIN accounts a
        ON c.customer_id = a.customer_id

    JOIN transactions t
        ON a.account_id = t.account_id

    WHERE t.transaction_status = 'Success'

    GROUP BY
        c.customer_id,
        c.first_name,
        DATE_FORMAT(t.transaction_datetime, '%Y-%m')
),

latest_month AS (
    SELECT
        MAX(transaction_month) AS latest_transaction_month
    FROM monthly_transactions
),

customer_activity AS (
    SELECT
        customer_id,
        first_name,
        COUNT(DISTINCT transaction_month) AS active_months,
        MAX(transaction_month) AS last_transaction_month,

        SUM(
            CASE
                WHEN transaction_month = (
                    SELECT latest_transaction_month
                    FROM latest_month
                )
                THEN 1
                ELSE 0
            END
        ) AS latest_month_activity

    FROM monthly_transactions

    GROUP BY
        customer_id,
        first_name
),

last_activity_value AS (
    SELECT
        m.customer_id,
        m.transaction_month,
        m.monthly_transaction_value

    FROM monthly_transactions m
)

SELECT
    ca.customer_id,
    ca.first_name,
    ca.active_months,
    ca.last_transaction_month,
    lav.monthly_transaction_value AS last_transaction_value,

    TIMESTAMPDIFF(
        MONTH,
        STR_TO_DATE(
            CONCAT(ca.last_transaction_month, '-01'),
            '%Y-%m-%d'
        ),
        STR_TO_DATE(
            CONCAT(lm.latest_transaction_month, '-01'),
            '%Y-%m-%d'
        )
    ) AS inactivity_months

FROM customer_activity ca

JOIN last_activity_value lav
    ON ca.customer_id = lav.customer_id
    AND ca.last_transaction_month = lav.transaction_month

CROSS JOIN latest_month lm

WHERE
    ca.active_months >= 3
    AND ca.latest_month_activity = 0

ORDER BY inactivity_months DESC;

select c.customer_id , c.first_name , count(t.transaction_id) as total_transaction , avg(t.amount) as avg_amount from customers c join accounts a on c.customer_id = a.customer_id join transactions t 
on a.account_id = t.account_id where transaction_status = 'success' group by c.customer_id , c.first_name having avg(t.amount) > 10000 order by avg_amount desc ;  

select c.customer_id , c.first_name , count(t.transaction_id) as total_transaction from customers c join accounts a  on c.customer_id = a.customer_id join
 transactions t on a.account_id = t.account_id
where t.transaction_status = 'success' group by c.customer_id , c.first_name having count(t.transaction_id) > (SELECT AVG(customer_transaction_count) 
from (select count(t2.transaction_id)
as customer_transaction_count from accounts a2 join transactions t2 on a2.account_id = t2.account_id  where t2.transaction_status = 'success'group by a2.customer_id ) as customer_counts )
order by total_transaction desc ;
select c.customer_id , c.first_name , avg(t.amount) as avg_amount from customers c join accounts a on c.customer_id = a.customer_id join transactions t on t.account_id = a.account_id 
  where transaction_status = 'success' 
group by c.customer_id , c.first_name having avg(t.amount) > (select avg(amount) from transactions where transaction_status = 'success' ) order by avg_amount desc ;

SELECT
    c.customer_id,
    c.first_name,
    AVG(t.amount) AS avg_transaction_amount

FROM customers c

JOIN accounts a
    ON c.customer_id = a.customer_id

JOIN transactions t
    ON a.account_id = t.account_id

WHERE t.transaction_status = 'Success'

GROUP BY
    c.customer_id,
    c.first_name

HAVING AVG(t.amount) > (

    SELECT AVG(t2.amount)

    FROM accounts a2

    JOIN transactions t2
        ON a2.account_id = t2.account_id

    WHERE a2.customer_id = c.customer_id
      AND t2.transaction_status = 'Success'

)
ORDER BY avg_transaction_amount DESC;

  SELECT
     c.customer_id,
     c.city,
     t.amount,
     RANK() OVER (
         PARTITION BY city
         ORDER BY amount DESC
   ) AS city_rank
FROM customers c join accounts a on c.customer_id = a.customer_id join transactions t on a.account_id = t.account_id ;
show tables;
select * from accounts;
select * from branches ;
select * from card_transactions;
select * from cards ;
select * from complaints;
select * from customers ;
select * from kyc ;
select * from loan_payments ;
select * from loans ;
select * from transactions;

with customer_summary as
(select  c.customer_id , c.first_name , count(t.transaction_id) as total_transactions , sum(t.amount) as total_amount ,
avg(t.amount) as avg_amount from customers c join accounts a 
on c.customer_id = a.customer_id join transactions t on a.account_id = t.account_id where t.transaction_status = "success"
group by c.customer_id , c.first_name )
select customer_id , first_name , total_transactions , total_amount , avg_amount from customer_summary where total_amount > 5000 order by total_amount desc;

select  c.customer_id , c.first_name , count(t.transaction_id) as total_transactions , sum(t.amount) as total_amount ,
avg(t.amount) as avg_amount from customers c join accounts a 
on c.customer_id = a.customer_id join transactions t on a.account_id = t.account_id where t.transaction_status = "success"
group by c.customer_id , c.first_name;

with customer_summary as (
select c.customer_id , c.first_name , c.customer_segment , sum(t.amount) as total_amount from 
customers c join accounts a 
on c.customer_id = a.customer_id join transactions t on a.account_id = t.account_id where t.transaction_status = "success"
group by c.customer_id , c.first_name , c.customer_segment ), 
customer_ranking as ( select customer_id , first_name , customer_segment ,  total_amount , rank() over( partition by customer_segment
order by total_amount desc ) as rank_position , dense_rank() over( partition by customer_segment order by total_amount desc ) as dense_rank_position from customer_summary )
select * from customer_ranking where rank_position <= 3 order by customer_segment , rank_position;

select account_id , transaction_id , amount , lag(amount) over (partition by account_id order by transaction_id ) as previous_amount ,
amount - lag(amount) over ( partition by account_id order by transaction_id ) as amount_difference 
from transactions where transaction_status = "success" order by account_id , transaction_id ;

WITH transaction_comparison AS (
    SELECT
        account_id,
        transaction_id,
        amount,

        LAG(amount) OVER (
            PARTITION BY account_id
            ORDER BY transaction_id
        ) AS previous_amount

    FROM transactions
    WHERE transaction_status = 'Success'
)

SELECT
    account_id,
    transaction_id,
    amount,
    previous_amount,

    amount - previous_amount AS amount_difference,

    CASE
        WHEN previous_amount IS NULL THEN 'No Previous Transaction'
        WHEN amount > previous_amount THEN 'Increased'
        WHEN amount < previous_amount THEN 'Decreased'
        ELSE 'No Change'
    END AS transaction_status

FROM transaction_comparison
WHERE previous_amount IS NOT NULL
  AND amount > previous_amount
ORDER BY account_id, transaction_id;


