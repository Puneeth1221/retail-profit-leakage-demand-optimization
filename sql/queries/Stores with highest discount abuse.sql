SELECT
    Store_ID,
    COUNT(*) AS Total_Transactions,
    SUM(Discount_Amount) AS Total_Discount,
    SUM(Quantity * Selling_Price) AS Gross_Sales,
    CAST(
        100.0 * SUM(Discount_Amount) /
        NULLIF(SUM(Quantity * Selling_Price), 0)
        AS DECIMAL(10,2)
    ) AS Discount_Percentage
FROM dbo.[Sales_Transactions$]
WHERE
    LOWER(LTRIM(RTRIM(Order_Status))) = 'delivered'
    AND Quantity > 0
    AND Selling_Price IS NOT NULL
    AND Discount_Amount IS NOT NULL
GROUP BY Store_ID
ORDER BY Discount_Percentage DESC;