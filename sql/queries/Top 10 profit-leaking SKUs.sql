USE RetailProfitLeakageDB;
GO

SELECT TOP 10
    P.SKU_ID,
    P.SKU_Name,
    P.Category,
    SUM(S.Quantity) AS Units_Sold,
    SUM(S.Quantity * S.Selling_Price) AS Gross_Sales,
    SUM(S.Discount_Amount) AS Total_Discount,
    SUM(S.Quantity * S.Selling_Price - S.Discount_Amount) AS Net_Revenue,
    SUM(S.Quantity * P.Unit_Cost) AS Cost_of_Goods,
    SUM(
        S.Quantity * S.Selling_Price
        - S.Discount_Amount
        - S.Quantity * P.Unit_Cost
    ) AS Gross_Profit
FROM dbo.[Sales_Transactions$] S
INNER JOIN dbo.[Product_Master$] P
    ON S.SKU_ID = P.SKU_ID
WHERE
    LOWER(LTRIM(RTRIM(S.Order_Status))) = 'delivered'
    AND S.Quantity > 0
    AND S.Selling_Price IS NOT NULL
    AND S.Discount_Amount IS NOT NULL
    AND P.Unit_Cost IS NOT NULL
GROUP BY
    P.SKU_ID,
    P.SKU_Name,
    P.Category
HAVING
    SUM(
        S.Quantity * S.Selling_Price
        - S.Discount_Amount
        - S.Quantity * P.Unit_Cost
    ) < 0
ORDER BY Gross_Profit ASC;
