
USE RetailProfitLeakageDB;
GO

WITH Customer_RFM AS
(
    SELECT
        Customer_ID,
        DATEDIFF(
            DAY,
            MAX(Order_Date),
            '2025-12-07'
        ) AS Recency_Days,

        COUNT(DISTINCT Order_ID) AS Frequency,

        SUM(
            Quantity * Selling_Price - Discount_Amount
        ) AS Monetary

    FROM dbo.[Sales_Transactions$]

    WHERE LOWER(LTRIM(RTRIM(Order_Status))) = 'delivered'
      AND Quantity > 0
      AND Order_Date IS NOT NULL
      AND Customer_ID IS NOT NULL
      AND Selling_Price IS NOT NULL
      AND Discount_Amount IS NOT NULL

    GROUP BY Customer_ID
),

RFM_Scores AS
(
    SELECT
        Customer_ID,
        Recency_Days,
        Frequency,
        Monetary,

        NTILE(5) OVER (
            ORDER BY Recency_Days DESC
        ) AS R_Score,

        NTILE(5) OVER (
            ORDER BY Frequency ASC
        ) AS F_Score,

        NTILE(5) OVER (
            ORDER BY Monetary ASC
        ) AS M_Score

    FROM Customer_RFM
)

SELECT
    Customer_ID,
    Recency_Days,
    Frequency,
    Monetary,
    R_Score,
    F_Score,
    M_Score,

    CONCAT(
        R_Score,
        F_Score,
        M_Score
    ) AS RFM_Score,

    CASE
        WHEN R_Score >= 4 AND F_Score >= 4 AND M_Score >= 4
            THEN 'Champions'

        WHEN R_Score >= 3 AND F_Score >= 4
            THEN 'Loyal Customers'

        WHEN R_Score >= 4 AND F_Score BETWEEN 2 AND 3
            THEN 'Potential Loyalists'

        WHEN R_Score <= 2 AND F_Score >= 3
            THEN 'At Risk'

        WHEN R_Score <= 2 AND F_Score <= 2
            THEN 'Lost / Hibernating'

        ELSE 'Regular Customers'
    END AS Customer_Segment

FROM RFM_Scores
ORDER BY
    R_Score DESC,
    F_Score DESC,
    M_Score DESC;
