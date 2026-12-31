USE RetailProfitLeakageDB;
GO

SELECT
    Vendor_ID,
    COUNT(*) AS Total_Orders,
    SUM(CASE WHEN Delivery_Delay_Days > 0 THEN 1 ELSE 0 END) AS Late_Orders,
    SUM(CASE WHEN Delivery_Delay_Days <= 0 THEN 1 ELSE 0 END) AS On_Time_Or_Early_Orders,
    CAST(
        100.0 * SUM(CASE WHEN Delivery_Delay_Days > 0 THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS Late_Delivery_Percentage,
    AVG(CAST(Delivery_Delay_Days AS DECIMAL(10,2))) AS Average_Delay_Days
FROM dbo.[Vendor_Supply$]
WHERE Delivery_Delay_Days IS NOT NULL
GROUP BY Vendor_ID
ORDER BY Late_Delivery_Percentage DESC;