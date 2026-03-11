-- Query 2: Rank the most sold merchandise and most refunded merchandise, separated by online vs store sales  and who provides the merchandise and where?
    -- This query allows the business to identify which merchandise items are most popular and which are most frequently refunded, as well as where they are being sold and who is providing them. This information can be used to inform inventory management, marketing strategies, and customer service efforts.

SELECT
    RANK() OVER (ORDER BY SUM(ef.MerchandiseSold) + SUM(osf.MerchandiseSold) DESC) AS "Sales Rank",
    md.MerchandiseType AS "Merchandise",
    pd.ProviderName AS "Provider",


    SUM(ef.MerchandiseSold) AS "Store Merchandise Sold",
    SUM(osf.MerchandiseSold) AS "Online Merchandise Sold", 
    SUM(ef.MerchandiseSold) + SUM(osf.MerchandiseSold) AS "Total Merchandise Refunded",


    RANK() OVER (
        ORDER BY 
        (SUM(rf.MerchandiseRefunded) + SUM(rf.OnlineMerchandiseRefunded)) * 100.0 /
        NULLIF(SUM(ef.MerchandiseSold) + SUM(osf.MerchandiseSold), 0) DESC
    ) AS "Refund Rank",

    SUM(rf.MerchandiseRefunded) + SUM(rf.OnlineMerchandiseRefunded) AS "Total Merchandise Refunded",

    CAST(
        (SUM(rf.MerchandiseRefunded) + SUM(rf.OnlineMerchandiseRefunded)) * 100.0 /
        NULLIF(SUM(ef.MerchandiseSold) + SUM(osf.MerchandiseSold), 0) AS DECIMAL(5,2)
    ) AS "Percentage Of Total Sales Refunded",

    CAST(
        SUM(rf.MerchandiseRefunded) * 100.0 / NULLIF(SUM(ef.MerchandiseSold), 0) AS DECIMAL(5,2)
    ) AS "Store Sales Refunded %",

    CAST(
        SUM(rf.OnlineMerchandiseRefunded) * 100.0 / NULLIF(SUM(osf.MerchandiseSold), 0) AS DECIMAL(5,2)
    ) AS "Online Sales Refunded %"

FROM 
    MerchandiseDim AS md
    LEFT JOIN ProviderDim AS pd ON md.MerchandiseProviderID = pd.ProviderID
    LEFT JOIN EventFact AS ef ON ef.MerchandiseID = md.MerchandiseID
    LEFT JOIN OnlineSalesFact AS osf ON osf.MerchandiseID = md.MerchandiseID
    LEFT JOIN RefundFact AS rf ON rf.MerchandiseID = md.MerchandiseID

GROUP BY
    pd.ProviderName, 
    md.MerchandiseType

HAVING
    SUM(ef.MerchandiseSold) > 0
    OR SUM(osf.MerchandiseSold) > 0

ORDER BY
    "Percentage Of Total Sales Refunded" DESC;