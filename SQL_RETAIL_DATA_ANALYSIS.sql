USE basic_sql_case_study;

--DATA PREPARATION AND UNDERSTANDING
--------------------------------------------------------------------------------------------
--1. What is the total number of rows in each of the 3 tables in the database?

SELECT 'CUSTOMER' AS CUSTOMER_TABLE, COUNT(*) as total_rows
FROM CUSTOMER
UNION ALL
SELECT 'PROD_CAT_INFO' AS PROD_CAT_INFO_TBL, COUNT(*)
FROM PROD_CAT_INFO
UNION ALL
SELECT 'TRANSACTIONS'AS TRANSACTION_TABLE, COUNT(*) AS ROW_COUNT 
FROM TRANSACTIONS

--2. What is the total number of transactions that have a return? 

SELECT COUNT(TRANSACTION_ID) AS TOTAL_RETURN FROM dbo. TRANSACTIONS
WHERE QTY <0;

--3. As you would have noticed, the dates provided across the datasets are not in a 
--correct format. As first steps, pls convert the date variables into valid date formats 
--before proceeding ahead. 

SELECT CONVERT(DATE, DOB, 103) AS DATES FROM CUSTOMER 
SELECT CONVERT(DATE, TRAN_DATE, 103) FROM TRANSACTIONS

--4. What is the time range of the transaction data available for analysis? Show the 
--output in number of days, months and years simultaneously in different columns. 

SELECT DATEDIFF(DAY, MIN(CONVERT(DATE, TRAN_DATE, 105)), MAX(CONVERT(DATE, TRAN_DATE, 105))) AS DATE, 
DATEDIFF(MONTH, MIN(CONVERT(DATE, TRAN_DATE, 105)), MAX(CONVERT(DATE, TRAN_DATE, 105))) AS MONTH,  
DATEDIFF(YEAR, MIN(CONVERT(DATE, TRAN_DATE, 105)), MAX(CONVERT(DATE, TRAN_DATE, 105))) AS YEAR
FROM TRANSACTIONS

--5. Which product category does the sub-category “DIY” belong to?
SELECT PROD_CAT
FROM dbo.PROD_CAT_INFO
WHERE PROD_SUBCAT = 'DIY'

with cte as(
select cust_id, rank() over (partition by cust_id order by total_amt) as rank from transactions)
select * from cte 
where rank in(1,2)



--DATA ANALYSIS
--------------------------------------------------------------------------------------------------------
--1. Which channel is most frequently used for transactions?

SELECT TOP 1 STORE_TYPE, COUNT(TRANSACTION_ID) AS CNT FROM TRANSACTIONS
GROUP BY STORE_TYPE
ORDER BY COUNT(TRANSACTION_ID) DESC 



--2. What is the count of Male and Female customers in the database?

SELECT GENDER, COUNT(CUSTOMER_ID) FROM CUSTOMER
WHERE GENDER IN ('M','F')
GROUP BY GENDER


--3. From which city do we have the maximum number of customers and how many?

SELECT TOP 1 CITY_CODE, COUNT(CUSTOMER_ID) AS CNT_CUST FROM CUSTOMER
GROUP BY CITY_CODE
ORDER BY COUNT(CUSTOMER_ID) DESC



----4.	How many sub-categories are there under the Books category?
SELECT PROD_CAT, COUNT(PROD_SUBCAT)AS SUB_CAT_CNT FROM PROD_CAT_INFO
WHERE PROD_CAT='BOOKS'
GROUP BY PROD_CAT

--5. What is the maximum quantity of products ever ordered?
SELECT TOP 1 PROD_CAT, COUNT(PROD_CAT_CODE)
FROM PROD_CAT_INFO
GROUP BY PROD_CAT
ORDER BY COUNT(PROD_CAT_CODE)  DESC 


--6. What is the net total revenue generated in categories Electronics and Books?

SELECT SUM(TOTAL_AMT) as AMT
FROM TRANSACTIONS T1
INNER JOIN PROD_CAT_INFO T2 ON T2.PROD_CAT_CODE = T1.PROD_CAT_CODE 
AND T2.PROD_SUB_CAT_CODE = T1.PROD_SUBCAT_CODE
WHERE PROD_CAT IN ('BOOKS' , 'ELECTRONICS')


--7. How many customers have >10 transactions with us, excluding returns?
--select * from TRANSACTIONS

SELECT COUNT(CUSTOMER_ID) AS CUSTOMER_COUNT
FROM CUSTOMER WHERE CUSTOMER_ID IN 
(
SELECT CUST_ID
FROM TRANSACTIONS
LEFT JOIN CUSTOMER ON CUSTOMER_ID = CUST_ID
WHERE TOTAL_AMT NOT LIKE '-%'
GROUP BY CUST_ID
HAVING 
COUNT(TRANSACTION_ID) > 10
)

--8. What is the combined revenue earned from the “Electronics” & “Clothing”
--categories, from “Flagship stores”?

SELECT SUM(TOTAL_AMT) AS AMOUNT FROM TRANSACTIONS T1
INNER JOIN PROD_CAT_INFO T2 ON T2.PROD_CAT_CODE = T1.PROD_CAT_CODE 
	  AND T2.PROD_SUB_CAT_CODE = T1.PROD_SUBCAT_CODE
WHERE PROD_CAT IN ('CLOTHING','ELECTRONICS') AND STORE_TYPE = 'FLAGSHIP STORE'


--9. What is the total revenue generated from “Male” customers 
--in “Electronics” category? Output should display total revenue by 
--prod sub-cat.

SELECT PROD_SUBCAT, SUM(TOTAL_AMT) REVENUE
FROM TRANSACTIONS
LEFT JOIN CUSTOMER ON CUST_ID=CUSTOMER_ID
LEFT JOIN PROD_CAT_INFO ON PROD_SUB_CAT_CODE = PROD_SUBCAT_CODE AND PROD_CAT_INFO.PROD_CAT_CODE =TRANSACTIONS.PROD_CAT_CODE 
WHERE TRANSACTIONS.PROD_CAT_CODE= '3' AND GENDER = 'M'
GROUP BY PROD_SUBCAT_CODE, PROD_SUBCAT


--10. What is percentage of sales and returns by product sub category; 
--display only top 5 sub categories in terms of sales?


SELECT TOP 5 
PROD_SUBCAT_CODE, (SUM(TOTAL_AMT)/(SELECT SUM(TOTAL_AMT) FROM TRANSACTIONS))*100 AS PERCANTAGE_OF_SALES, 
(COUNT(CASE WHEN QTY< 0 THEN QTY ELSE NULL END)/SUM(QTY))*100 AS PERCENTAGE_OF_RETURN
FROM TRANSACTIONS
INNER JOIN PROD_CAT_INFO ON PROD_CAT_INFO.PROD_CAT_CODE = TRANSACTIONS.PROD_CAT_CODE AND PROD_CAT_INFO.PROD_SUB_CAT_CODE= TRANSACTIONS.PROD_SUBCAT_CODE
GROUP BY PROD_SUBCAT, TRANSACTIONS.PROD_SUBCAT_CODE
ORDER BY SUM(TOTAL_AMT) DESC



--11. For all customers aged between 25 to 35 years find what is the 
--net total revenue generated by these consumers in last 30 days of transactions
--from max transaction date available in the data?

SELECT CUST_ID,SUM(TOTAL_AMT) AS REVENUE FROM TRANSACTIONS
WHERE CUST_ID IN 
	(SELECT CUSTOMER_ID
	 FROM CUSTOMER
     WHERE DATEDIFF(YEAR,CONVERT(DATE,DOB,103),GETDATE()) BETWEEN 25 AND 35)
     AND CONVERT(DATE,TRAN_DATE,103) BETWEEN DATEADD(DAY,-30,(SELECT MAX(CONVERT(DATE,TRAN_DATE,103)) FROM TRANSACTIONS)) 
	 AND (SELECT MAX(CONVERT(DATE,TRAN_DATE,103)) FROM TRANSACTIONS)
GROUP BY CUST_ID

--12. Which product category has seen the max value of returns in the last 3 
--months of transactions?

SELECT TOP 1 PROD_CAT, SUM(TOTAL_AMT) FROM TRANSACTIONS T1
INNER JOIN PROD_CAT_INFO T2 ON T1.PROD_CAT_CODE = T2.PROD_CAT_CODE AND 
										T1.PROD_SUBCAT_CODE = T2.PROD_SUB_CAT_CODE
WHERE TOTAL_AMT < 0 AND 
CONVERT(date, TRAN_DATE, 103) BETWEEN DATEADD(MONTH,-3,(SELECT MAX(CONVERT(DATE,TRAN_DATE,103)) FROM TRANSACTIONS)) 
	 AND (SELECT MAX(CONVERT(DATE,TRAN_DATE,103)) FROM TRANSACTIONS)
GROUP BY PROD_CAT
ORDER BY 2 DESC

--13. Which store-type sells the maximum products; by value of sales amount and
--by quantity sold?

SELECT  STORE_TYPE, SUM(TOTAL_AMT) TOT_SALES, SUM(QTY) TOT_QUANTIY
FROM TRANSACTIONS
GROUP BY STORE_TYPE
--order by SUM(TOTAL_AMT) desc
HAVING SUM(TOTAL_AMT) >=ALL (SELECT SUM(TOTAL_AMT) FROM TRANSACTIONS GROUP BY STORE_TYPE)
AND SUM(QTY) >=ALL (SELECT SUM(QTY) FROM TRANSACTIONS GROUP BY STORE_TYPE)
 

--14. What are the categories for which average revenue is above the overall average.

SELECT PROD_CAT, AVG(TOTAL_AMT) AS AVERAGE
FROM TRANSACTIONS T1
INNER JOIN PROD_CAT_INFO T2 ON T2.PROD_CAT_CODE=T1.PROD_CAT_CODE AND T2.PROD_SUB_CAT_CODE=T1.PROD_SUBCAT_CODE
GROUP BY PROD_CAT
HAVING AVG(TOTAL_AMT)> (SELECT AVG(TOTAL_AMT) FROM TRANSACTIONS) 


--15. Find the average and total revenue by each subcategory for the categories 
--which are among top 5 categories in terms of quantity sold.

SELECT PROD_CAT, PROD_SUBCAT, AVG(TOTAL_AMT) AS AVERAGE_REV, SUM(TOTAL_AMT) AS REVENUE
FROM TRANSACTIONS T1
INNER JOIN PROD_CAT_INFO T2 ON T2.PROD_CAT_CODE=T1.PROD_CAT_CODE AND T2.PROD_SUB_CAT_CODE=T1.PROD_SUBCAT_CODE
WHERE PROD_CAT IN
(
SELECT TOP 5 
PROD_CAT
FROM TRANSACTIONS T3
INNER JOIN PROD_CAT_INFO T4 ON T4.PROD_CAT_CODE= T3.PROD_CAT_CODE AND T4.PROD_SUB_CAT_CODE = T3.PROD_SUBCAT_CODE
GROUP BY PROD_CAT
ORDER BY SUM(QTY) DESC
)
GROUP BY PROD_CAT, PROD_SUBCAT 






