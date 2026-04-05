-- Query 2: Rank the most sold merchandise and most refunded merchandise, separated by online vs store sales  and who provides the merchandise and where?
    -- This query allows the business to identify which merchandise items are most popular and which are most frequently refunded, as well as where they are being sold and who is providing them. This information can be used to inform inventory management, marketing strategies, and customer service efforts.


-- SELECT
--     RANK() OVER (ORDER BY ((SUM(rf.MerchandiseRefunded) + SUM(rf.OnlineMerchandiseRefunded)) * 100.0 / (SUM(ef.MerchandiseSold) + SUM(osf.MerchandiseSold))) DESC) AS "Sales Rank",

--     md.MerchandiseType AS "Merchandise",
--     pd.ProviderName AS "Provider",

--     -- SUM(ef.MerchandiseSold) AS "Store Merchandise Sold",
--     -- SUM(osf.MerchandiseSold) AS "Online Merchandise Sold", 
--     SUM(ef.MerchandiseSold) + SUM(osf.MerchandiseSold) AS "Total Merchandise Sold",

--     -- RANK() OVER ( ORDER BY (SUM(rf.MerchandiseRefunded) + SUM(rf.OnlineMerchandiseRefunded)) * 100.0 / (SUM(ef.MerchandiseSold) + SUM(osf.MerchandiseSold)) DESC ) AS "Refund Rank",

--     SUM(rf.MerchandiseRefunded) + SUM(rf.OnlineMerchandiseRefunded) AS "Total Merchandise Refunded",

--     ((SUM(ef.MerchandiseSold) + SUM(osf.MerchandiseSold)) - (SUM(rf.MerchandiseRefunded) + SUM(rf.OnlineMerchandiseRefunded))) 
--     AS "Actual Sold Merchandise (After Refunds)",

--     ((SUM(ef.MerchandiseSoldPND) + SUM(osf.MerchandiseSoldPND)) - (SUM(rf.MerchandiseRefundedPND) + SUM(rf.OnlineMerchantiseRefundedPND))) 
--     AS "Revenue After Refund (£)",


--     CAST((SUM(rf.MerchandiseRefunded) + SUM(rf.OnlineMerchandiseRefunded)) * 100.0 / (SUM(ef.MerchandiseSold) + SUM(osf.MerchandiseSold)) AS DECIMAL(5,2)) AS "Percentage Of Total Sales Refunded",

--     CAST( SUM(rf.MerchandiseRefunded) * 100.0 / SUM(ef.MerchandiseSold) AS DECIMAL(5,2)) AS "Store Sales Refunded %",

--     CAST(SUM(rf.OnlineMerchandiseRefunded) * 100.0 / SUM(osf.MerchandiseSold) AS DECIMAL(5,2)) AS "Online Sales Refunded %"

-- FROM 
--  MerchandiseDim md
-- LEFT JOIN ProviderDim as pd ON md.MerchandiseProviderID = pd.ProviderID


--     LEFT JOIN (
--     SELECT 
--         MerchandiseID,
--         SUM(MerchandiseSold) AS StoreSold,
--         SUM(MerchandiseSoldPND) AS StoreRevenue
--     FROM EventFact
--     GROUP BY MerchandiseID
-- ) AS sm ON md.MerchandiseID = sm.MerchandiseID

-- LEFT JOIN (
--     SELECT 
--         MerchandiseID,
--         SUM(MerchandiseSold) AS OnlineSold,
--         SUM(MerchandiseSoldPND) AS OnlineRevenue
--     FROM OnlineSalesFact
--     GROUP BY MerchandiseID
-- ) AS om ON md.MerchandiseID = om.MerchandiseID

-- LEFT JOIN (
--     SELECT 
--         MerchandiseID,
--         SUM(MerchandiseRefunded) AS StoreRefunded,
--         SUM(OnlineMerchandiseRefunded) AS OnlineRefunded,
--         SUM(MerchandiseRefundedPND) AS StoreRefundedPND,
--         SUM(OnlineMerchantiseRefundedPND) AS OnlineRefundedPND
--     FROM RefundFact
--     GROUP BY MerchandiseID
-- ) AS rm ON md.MerchandiseID = rm.MerchandiseID

-- ORDER BY
--     "Sales Rank" DESC;


SELECT
    RANK() OVER (PARTITION BY md.MerchandiseType ORDER BY ((sm.StoreSoldPND + om.OnlineSoldPND)  - (rm.StoreRefundedPND + rm.OnlineRefundedPND)) DESC) AS "Sales Rank",

    md.MerchandiseType AS "Merchandise",
    pd.ProviderName AS "Provider",

    (sm.StoreSold + om.OnlineSold) AS "Total Merchandise Sold",

    (rm.StoreRefunded + rm.OnlineRefunded) AS "Total Merchandise Refunded",

    ((sm.StoreSold + om.OnlineSold) - (rm.StoreRefunded + rm.OnlineRefunded)) AS "Net Sold Merchandise After Refunds",

    ((sm.StoreSoldPND + om.OnlineSoldPND)  - (rm.StoreRefundedPND + rm.OnlineRefundedPND)) AS "Net Revenue After Refund (£)",

    CAST((rm.StoreRefunded + rm.OnlineRefunded) * 100.0 / (sm.StoreSold + om.OnlineSold) AS DECIMAL(5,2)) AS "Total Sales Refunded (%)",

    CAST(rm.StoreRefunded * 100.0 / sm.StoreSold AS DECIMAL(5,2)) AS "Store Sales Refunded (%)",

    CAST(rm.OnlineRefunded * 100.0 / om.OnlineSold AS DECIMAL(5,2)) AS "Online Sales Refunded %"
FROM 
    MerchandiseDim md
    LEFT JOIN ProviderDim pd ON md.MerchandiseProviderID = pd.ProviderID

    LEFT JOIN (
        SELECT 
            MerchandiseID,
            SUM(MerchandiseSold) AS StoreSold,
            SUM(MerchandiseSoldPND) AS StoreSoldPND
        FROM 
            EventFact
        GROUP BY 
            MerchandiseID
    ) AS sm ON md.MerchandiseID = sm.MerchandiseID


    LEFT JOIN (
        SELECT 
            MerchandiseID,
            SUM(MerchandiseSold) AS OnlineSold,
            SUM(MerchandiseSoldPND) AS OnlineSoldPND
        FROM 
            OnlineSalesFact
        GROUP BY 
            MerchandiseID
    ) AS om ON md.MerchandiseID = om.MerchandiseID


    LEFT JOIN (
        SELECT 
            MerchandiseID,
            SUM(MerchandiseRefunded) AS StoreRefunded,
            SUM(OnlineMerchandiseRefunded) AS OnlineRefunded,
            SUM(MerchandiseRefundedPND) AS StoreRefundedPND,
            SUM(OnlineMerchantiseRefundedPND) AS OnlineRefundedPND
        FROM 
            RefundFact
        GROUP BY 
            MerchandiseID
    ) AS rm ON md.MerchandiseID = rm.MerchandiseID

WHERE
    (sm.StoreSold + om.OnlineSold) > 0 

ORDER BY
    MAX((sm.StoreSoldPND + om.OnlineSoldPND) - (rm.StoreRefundedPND + rm.OnlineRefundedPND)) OVER (PARTITION BY md.MerchandiseType) DESC; 