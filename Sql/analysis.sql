SELECT
    DATE_FORMAT(disbursement_date, '%Y-%m') AS month,
    SUM(loan_amount) AS total_disbursed
FROM loans
GROUP BY DATE_FORMAT(disbursement_date, '%Y-%m')
ORDER BY month;
SELECT
    DATE_FORMAT(disbursement_date, '%Y-%m') AS month,
    ROUND(SUM(loan_amount * interest_rate / 100), 2) AS interest_income
FROM loans
WHERE status = 'active'
GROUP BY DATE_FORMAT(disbursement_date, '%Y-%m')
ORDER BY month;
DESC loans;
DESC customers;
ALTER TABLE customers
CHANGE COLUMN `ï»¿customer_id` customer_id INT;
SELECT
    c.region,

    ROUND(
        COUNT(
            CASE
                WHEN l.status = 'defaulted'
                THEN 1
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS default_rate_pct

FROM loans l

JOIN customers c
ON c.customer_id = l.customer_id

GROUP BY c.region

ORDER BY default_rate_pct DESC;
DESC payments;
ALTER TABLE loans
CHANGE COLUMN `ï»¿loan_id` loan_id INT;
DESC payments;
SELECT
    c.customer_id,
    c.name,
    c.credit_score,

    SUM(
        CASE
            WHEN p.is_delayed = 1 THEN 1
            ELSE 0
        END
    ) AS delayed_payments,

    CASE
        WHEN c.credit_score < 600
             OR SUM(CASE WHEN p.is_delayed = 1 THEN 1 ELSE 0 END) > 3
        THEN 'High Risk'

        WHEN c.credit_score BETWEEN 600 AND 700
        THEN 'Medium Risk'

        ELSE 'Low Risk'
    END AS risk_segment

FROM customers c

JOIN loans l
ON c.customer_id = l.customer_id

JOIN payments p
ON p.loan_id = l.loan_id

GROUP BY c.customer_id, c.name, c.credit_score;
SELECT
    c.customer_id,
    c.name,

    SUM(l.loan_amount) AS total_loan,

    RANK() OVER (
        ORDER BY SUM(l.loan_amount) DESC
    ) AS customer_rank

FROM customers c

JOIN loans l
ON c.customer_id = l.customer_id

GROUP BY c.customer_id, c.name;
SELECT
    customer_id,

    COUNT(loan_id) AS loans_taken,

    MIN(disbursement_date) AS first_loan,

    MAX(disbursement_date) AS last_loan

FROM loans

GROUP BY customer_id

HAVING
COUNT(loan_id) > 1

AND
DATEDIFF(
    MAX(disbursement_date),
    MIN(disbursement_date)
) < 7;
CREATE VIEW high_risk_customers AS

SELECT
    customer_id,
    name,
    credit_score

FROM customers

WHERE credit_score < 600;
SELECT * FROM high_risk_customers;
DELIMITER //

CREATE PROCEDURE get_high_risk_customers()
BEGIN

    SELECT *
    FROM customers
    WHERE credit_score < 600;

END //

DELIMITER ;
CALL get_high_risk_customers();
CREATE INDEX idx_customer_id
ON loans(customer_id);