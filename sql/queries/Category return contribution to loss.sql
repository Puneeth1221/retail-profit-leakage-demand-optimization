USE RetailProfitLeakageDB;
GO

SELECT
    p.Category,
    COUNT(*) AS Approved_Return_Count,
    SUM(r.Refund_Amount) AS Total_Approved_Refund
FROM dbo.Returns$ AS r
LEFT JOIN dbo.Product_Master$ AS p
    ON r.SKU_ID = p.SKU_ID
WHERE r.Return_Status = 'Approved'
GROUP BY p.Category
ORDER BY Total_Approved_Refund DESC;