
create database banking;
use banking;
show tables;
select* from transcationdbcb;


-- credit debit banking data kpi

-- 1.Total Credit Amount
SELECT SUM(amount) AS total_credit_amount
FROM transcationdbcb
WHERE Transaction_Type = 'Credit';

-- 2. Total Debit Amount
SELECT SUM(amount) AS total_debit_amount
FROM transcationdbcb
WHERE Transaction_Type = 'Debit';

-- 3. credit debit ratio
SELECT 
    (SUM(CASE WHEN Transaction_Type = 'Credit' THEN Amount ELSE 0 END) /
     SUM(CASE WHEN Transaction_Type = 'Debit' THEN Amount ELSE 0 END)) AS Credit_Debit_Ratio
FROM transcationdbcb;

-- 4.Net Transaction Amount (Credit - Debit)
SELECT 
  SUM(CASE 
        WHEN Transaction_Type = 'Credit' THEN amount 
        WHEN Transaction_Type = 'Debit' THEN -amount 
        ELSE 0 
      END) AS net_transaction_amount
FROM transcationdbcb;

-- 5. Account Activity Ratio
SELECT 
    Account_Number,
    COUNT(*) / MAX(Balance) AS Account_Activity_Ratio
FROM transcationdbcb
GROUP BY Account_Number;

-- 6. Transactions per Day / Week / Month
-- Daily
SELECT DATE(Transaction_Date) AS Day, COUNT(*) AS Transactions_Per_Day
FROM transcationdbcb
GROUP BY DATE(Transaction_Date);

-- Weekly
SELECT WEEK(Transaction_Date) AS Week, COUNT(*) AS Transactions_Per_Week
FROM transcationdbcb
GROUP BY WEEK(Transaction_Date);

-- Monthly
SELECT MONTH(Transaction_Date) AS Month, COUNT(*) AS Transactions_Per_Month
FROM transcationdbcb
GROUP BY MONTH(Transaction_Date);

-- 7. Total Transaction Amount by Branch
SELECT Branch, SUM(Amount) AS Total_Transaction_Amount
FROM transcationdbcb
GROUP BY Branch;

-- 8. Transaction Volume by Bank
SELECT Bank_Name, SUM(Amount) AS Total_Transaction_Amount
FROM transcationdbcb
GROUP BY Bank_Name;

-- 9. Transaction Method Distribution
SELECT Transaction_Method, COUNT(*) AS Transaction_Count,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS Percentage
FROM transcationdbcb
GROUP BY Transaction_Method;

-- 10. Branch Transcation Growth
SELECT Branch,
       MONTH(Transaction_Date) AS Month,
       SUM(Amount) AS Total_Transaction_Amount,
       (SUM(Amount) - LAG(SUM(Amount)) OVER (PARTITION BY Branch ORDER BY MONTH(Transaction_Date))) * 100 /
       NULLIF(LAG(SUM(Amount)) OVER (PARTITION BY Branch ORDER BY MONTH(Transaction_Date)), 0) AS Growth_Percentage
FROM transcationdbcb
GROUP BY Branch, MONTH(Transaction_Date);

-- 11. High-Risk Transaction Flag
SELECT *,
       CASE WHEN Amount > 100000 THEN 'High Risk' ELSE 'Normal' END AS Risk_Flag
FROM transcationdbcb;

-- 12. Suspicious Transaction Frequency
SELECT COUNT(*) AS Suspicious_Transaction_Count
FROM transcationdbcb
WHERE Amount > 100000;
