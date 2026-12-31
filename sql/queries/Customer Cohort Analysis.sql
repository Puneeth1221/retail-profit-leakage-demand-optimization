
USE RetailProfitLeakageDB;
GO

WITH Customer_First_Purchase AS
(
    SELECT
        Customer_ID,
        MIN(Order_Date) AS First_Purchase_Date
    FROM dbo.[Sales_Transactions$]
    WHERE LOWER(LTRIM(RTRIM(Order_Status))) = 'delivered'
      AND Quantity > 0
      AND Order_Date IS NOT NULL
      AND Customer_ID IS NOT NULL
    GROUP BY Customer_ID
),

Customer_Cohorts AS
(
    SELECT
        Customer_ID,
        DATEFROMPARTS(
            YEAR(First_Purchase_Date),
            MONTH(First_Purchase_Date),
            1
        ) AS Cohort_Month
    FROM Customer_First_Purchase
),

Customer_Monthly_Activity AS
(
    SELECT DISTINCT
        s.Customer_ID,
        c.Cohort_Month,
        DATEFROMPARTS(
            YEAR(s.Order_Date),
            MONTH(s.Order_Date),
            1
        ) AS Purchase_Month,
        DATEDIFF(
            MONTH,
            c.Cohort_Month,
            DATEFROMPARTS(
                YEAR(s.Order_Date),
                MONTH(s.Order_Date),
                1
            )
        ) AS Month_Number
    FROM dbo.[Sales_Transactions$] s
    INNER JOIN Customer_Cohorts c
        ON s.Customer_ID = c.Customer_ID
    WHERE LOWER(LTRIM(RTRIM(s.Order_Status))) = 'delivered'
      AND s.Quantity > 0
      AND s.Order_Date IS NOT NULL
),

Cohort_Summary AS
(
    SELECT
        Cohort_Month,
        COUNT(DISTINCT CASE
            WHEN Month_Number = 0 THEN Customer_ID
        END) AS Month_0_Customers,

        COUNT(DISTINCT CASE
            WHEN Month_Number = 1 THEN Customer_ID
        END) AS Month_1_Customers,

        COUNT(DISTINCT CASE
            WHEN Month_Number = 2 THEN Customer_ID
        END) AS Month_2_Customers

    FROM Customer_Monthly_Activity
    WHERE Month_Number BETWEEN 0 AND 2
    GROUP BY Cohort_Month
)

SELECT
    Cohort_Month,
    Month_0_Customers,
    Month_1_Customers,
    Month_2_Customers,

    CAST(
        100.0 * Month_1_Customers /
        NULLIF(Month_0_Customers, 0)
        AS DECIMAL(10,2)
    ) AS Month_1_Retention_Percentage,

    CAST(
        100.0 * Month_2_Customers /
        NULLIF(Month_0_Customers, 0)
        AS DECIMAL(10,2)
    ) AS Month_2_Retention_Percentage

FROM Cohort_Summary
ORDER BY Cohort_Month;
