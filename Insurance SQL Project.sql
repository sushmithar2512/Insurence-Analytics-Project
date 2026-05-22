use practicedb;
show tables;
RENAME TABLE `policy data customers raw` TO policy_customers;
RENAME TABLE `policy data claims raw` TO policy_claims;
RENAME TABLE `policy details raw` TO policy_detail;
ALTER TABLE policy_customers 
CHANGE `Customer ID` customer_id VARCHAR(50);
ALTER TABLE policy_detail 
CHANGE `Policy ID` policy_id VARCHAR(50);
ALTER TABLE policy_detail 
CHANGE `Customer ID` customer_id VARCHAR(50);
ALTER TABLE policy_detail 
MODIFY `Policy Start Date` DATE;
ALTER TABLE policy_detail 
MODIFY `Policy End Date` DATE;
SELECT 
    c.customer_id,
    c.Gender,
    p.policy_id
FROM policy_customers c
JOIN policy_detail p 
ON c.customer_id = p.customer_id
LIMIT 10;
SET SQL_SAFE_UPDATES = 0;
UPDATE policy_customers
SET Occupation = UPPER(TRIM(Occupation));
SELECT DISTINCT Occupation FROM policy_customers;
SELECT COUNT(*) 
FROM policy_claims
WHERE `Settlement Date` IS NULL 
   OR `Settlement Date` = '';
   SELECT * FROM policy_claims;
   
   -- KP1 - Total Policies
SELECT COUNT(policy_id) AS total_policies
FROM policy_detail;

-- KP2 - Total Customers
SELECT COUNT(DISTINCT customer_id) AS total_customers
FROM policy_customers;

-- KP3 -- Age Bucket Wise Policy Count
SELECT 
  CASE 
    WHEN Age BETWEEN 18 AND 25 THEN '18-25'
    WHEN Age BETWEEN 26 AND 35 THEN '26-35'
    WHEN Age BETWEEN 36 AND 45 THEN '36-45'
    WHEN Age BETWEEN 46 AND 60 THEN '46-60'
    ELSE '60+'
  END AS age_bucket,
  COUNT(p.policy_id) AS policy_count
FROM policy_customers c
JOIN policy_detail p 
ON c.customer_id = p.customer_id
GROUP BY age_bucket;

-- KP4 -- Gender Wise Policy Count
SELECT 
    c.Gender,
    COUNT(p.policy_id) AS policy_count
FROM policy_customers c
JOIN policy_detail p 
ON c.customer_id = p.customer_id
GROUP BY c.Gender;

-- KP5 --Policy Expire This Year
SELECT 
    COUNT(*) AS expiring_policies
FROM policy_detail
WHERE YEAR(`Policy End Date`) = YEAR(CURDATE());

-- KP6 --Premium Growth
SELECT 
(
 SUM(CASE WHEN YEAR(`Policy Start Date`) = 2024 THEN `Premium Amount` ELSE 0 END) -
 SUM(CASE WHEN YEAR(`Policy Start Date`) = 2023 THEN `Premium Amount` ELSE 0 END)
)
/
 NULLIF(SUM(CASE WHEN YEAR(`Policy Start Date`) = 2023 THEN `Premium Amount` ELSE 0 END),0)
* 100 AS growth_rate
FROM policy_detail;

-- KP7 Payment Status Wise Policy Count
SELECT 
    `Payment Status`,
    COUNT(*) AS count
FROM policy_data_payment_history
GROUP BY `Payment Status`;

-- KP8 --Total Claim Amount
SELECT 
    SUM(`Claim Amount`) AS total_claim_amount
FROM policy_claims;