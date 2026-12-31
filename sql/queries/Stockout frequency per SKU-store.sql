USE RetailProfitLeakageDB;
GO

SELECT
    Store_ID,
    SKU_ID,
    COUNT(*) AS Total_Inventory_Days,
    SUM(CASE
        WHEN Closing_Stock = 0 THEN 1
        ELSE 0
    END) AS Stockout_Days,
    CAST(
        100.0 * SUM(CASE
            WHEN Closing_Stock = 0 THEN 1
            ELSE 0
        END) / NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS Stockout_Percentage
FROM dbo.[Inventory_Daily$]
WHERE Closing_Stock IS NOT NULL
GROUP BY
    Store_ID,
    SKU_ID
ORDER BY
    Stockout_Days DESC,
    Stockout_Percentage DESC;