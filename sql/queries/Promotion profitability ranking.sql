USE RetailProfitLeakageDB;
GO

SELECT
    s.Promo_ID,
    p.Promo_Type,
    COUNT(*) AS Total_Transactions,
    SUM(s.Quantity * s.Selling_Price) AS Gross_Sales,
    SUM(s.Discount_Amount) AS Total_Discount,
    SUM(
        (s.Quantity * s.Selling_Price)
        - s.Discount_Amount
    ) AS Net_Revenue,
    SUM(
        (s.Quantity * s.Selling_Price)
        - s.Discount_Amount
        - (s.Quantity * pm.Unit_Cost)
    ) AS Gross_Profit
FROM dbo.Sales_Transactions$ AS s
INNER JOIN dbo.Product_Master$ AS pm
    ON s.SKU_ID = pm.SKU_ID
LEFT JOIN dbo.Promotions$ AS p
    ON s.Promo_ID = p.Promo_ID
WHERE
    s.Order_Status = 'Delivered'
    AND s.Quantity > 0
    AND s.Selling_Price IS NOT NULL
    AND s.Discount_Amount IS NOT NULL
    AND pm.Unit_Cost IS NOT NULL
    AND s.Promo_ID IS NOT NULL
    AND s.Promo_ID NOT IN ('NO_PROMO', 'PROMO-9999')
GROUP BY
    s.Promo_ID,
    p.Promo_Type
ORDER BY
    Gross_Profit DESC