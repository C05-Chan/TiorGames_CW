

-- SELECT
--     md.MarketeerName,
--     COUNT(pd.PromotionID) AS TotalPromotions,
--     td.TicketType,

--     SUM(ef.TicketsSold) AS TotalTicketsSold,
--     -- average per promotion (MAIN KPI)
--     ROUND(SUM(ef.TicketsSold) * 1.0 
--         / NULLIF(COUNT(DISTINCT pd.PromotionID),0), 2) 
--         AS AvgTicketsPerPromotion,

--     -- overall average
--     ROUND(AVG(SUM(ef.TicketsSold) * 1.0 
--         / NULLIF(COUNT(DISTINCT pd.PromotionID),0)) 
--         OVER (), 2) 
--         AS OverallAvg,

--     -- performance vs average
--     ROUND(
--         (SUM(ef.TicketsSold) * 1.0 
--         / NULLIF(COUNT(DISTINCT pd.PromotionID),0))
--         /
--         NULLIF(AVG(SUM(ef.TicketsSold) * 1.0 
--         / NULLIF(COUNT(DISTINCT pd.PromotionID),0)) OVER (),0)
--     , 2) AS PerformanceRatio

-- FROM EventFact AS ef

-- JOIN PromotionDim AS pd ON ef.PromotionID = pd.PromotionID
-- JOIN MarketeerDim as md ON pd.MarketeerID = md.MarketeerID
-- JOIN TicketDim AS td ON ef.TicketID = td.TicketID

-- GROUP BY ROLLUP (md.MarketeerName, td.TicketType)
-- ORDER BY MarketeerName ASC, TotalPromotions DESC;


-- SELECT
--     md.MarketeerName,
--     COUNT(DISTINCT pd.PromotionID) AS TotalPromotions,
--     td.TicketType,

--     SUM(DISTINCT ef.TicketsSold) AS TotalTicketsSold,

--     -- average per promotion
--     CAST(ROUND(SUM(ef.TicketsSold) * 1.0 / COUNT(DISTINCT pd.PromotionID), 2) AS DECIMAL(10,2)) AS AvgTicketsPerPromotion,



--     ROUND((SUM(DISTINCT ef.TicketsSold) * 1.0 / COUNT(DISTINCT pd.PromotionID)) / AVG(SUM(DISTINCT ef.TicketsSold) * 1.0 / COUNT(DISTINCT pd.PromotionID)) OVER (PARTITION BY td.TicketType), 2) AS PerformanceRatio


-- FROM EventFact AS ef
-- JOIN PromotionDim AS pd ON ef.PromotionID = pd.PromotionID
-- JOIN MarketeerDim as md ON pd.MarketeerID = md.MarketeerID
-- JOIN TicketDim AS td ON ef.TicketID = td.TicketID

-- GROUP BY ROLLUP (md.MarketeerName, pd.promotionType, td.TicketType)
-- ORDER BY MarketeerName ASC, TotalPromotions DESC;


-- SELECT
--     md.MarketeerName AS "Marketeer Name",

--     COUNT(DISTINCT pl.PromotionID) AS "Total Promotions",

--     td.TicketType AS "Ticket Type",
--     pd.promotionType AS "Promotion Type",

--     SUM(pl.TicketsSold) AS "Total Tickets Sold",

--     CAST(ROUND(SUM(pl.TicketsSold) * 1.0 / COUNT(DISTINCT pl.PromotionID),2) AS DECIMAL(10,2)) AS "Average Tickets Per Promotion",

--     CAST(ROUND((SUM(pl.TicketsSold) * 1.0 / COUNT(DISTINCT pl.PromotionID)) / AVG(SUM(pl.TicketsSold) * 1.0 / COUNT(DISTINCT pl.PromotionID)) OVER (PARTITION BY td.TicketType), 2) AS DECIMAL(10,2)) AS "Performance Ratio"    

--     -- CAST(ROUND(
--     --     (SUM(pl.TicketsSold) * 1.0 / COUNT(DISTINCT pl.PromotionID))
--     --     /
--     --     AVG(SUM(pl.TicketsSold) * 1.0 / COUNT(DISTINCT pl.PromotionID)) 
--     --         OVER ( PARTITION BY 
--     --                 CASE 
--     --                     WHEN td.TicketType IS NOT NULL THEN td.TicketType
--     --                     WHEN pd.PromotionType IS NOT NULL THEN pd.PromotionType
--     --                     ELSE 'ALL'
--     --                 END
--     --         )
--     -- , 2) AS DECIMAL(10,2)) AS "Performance Ratio"

-- FROM (
--     SELECT 
--         PromotionID,
--         TicketID,
--         SUM(TicketsSold) AS TicketsSold
--     FROM EventFact
--     GROUP BY PromotionID, TicketID
-- ) AS pl -- sum of tickets sold per promotion and ticket type (aggrated to avoid inflation of ticket sales)

-- JOIN PromotionDim AS pd ON pl.PromotionID = pd.PromotionID
-- JOIN MarketeerDim AS md ON pd.MarketeerID = md.MarketeerID
-- JOIN TicketDim AS td ON pl.TicketID = td.TicketID

-- GROUP BY ROLLUP (md.MarketeerName, pd.promotionType, td.TicketType)
-- ORDER BY MarketeerName ASC, pd.PromotionType, td.TicketType;


-- Query 4: Compares Marketeer performance in driving ticket sales in terms of average tickets sold per promoptions, in the context of how many promotions they have done, and how their performance compares to the average marketeer performance based on the overall average, the ticket type and the promotion type. 

    -- This query can help identify which marketeers are most effective at driving ticket sales, and inform marketing strategies and promotional efforts. 

SELECT
    md.MarketeerName AS "Marketeer Name",

    COUNT(DISTINCT pd.PromotionID) AS "Total Promotions",

    td.TicketType AS "Ticket Type",
    pd.promotionType AS "Promotion Type",

    SUM(pl.TicketsSold) AS "Total Tickets Sold",

    CAST(ROUND((SUM(pl.TicketsSold) * 1.0) / COUNT(DISTINCT pd.PromotionID),2) AS DECIMAL(10,2)) AS "Average Tickets Per Promotion",


    CASE 
        WHEN md.MarketeerName IS  NULL THEN NULL
        WHEN td.TicketType IS NOT NULL THEN
        CAST(ROUND(((SUM(pl.TicketsSold) * 1.0) / COUNT(DISTINCT pd.PromotionID))/ AVG((SUM(pl.TicketsSold) * 1.0 )/ COUNT(DISTINCT pl.PromotionID)) OVER ( PARTITION BY td.TicketType), 2) AS DECIMAL(10,2)) -- partitioned by ticket type to compare marketeer performance within each ticket type category
    
        WHEN pd.PromotionType IS NOT NULL THEN 
        CAST(ROUND(((SUM(pl.TicketsSold) * 1.0) / COUNT(DISTINCT pd.PromotionID))/AVG((SUM(pl.TicketsSold) * 1.0) / COUNT(DISTINCT pd.PromotionID)) OVER ( PARTITION BY pd.PromotionType), 2) AS DECIMAL(10,2)) -- partitioned by promotion type to compare marketeer performance within each promotion type category

        ELSE
        CAST(ROUND(((SUM(pl.TicketsSold) * 1.0) / COUNT(DISTINCT pd.PromotionID))/AVG((SUM(pl.TicketsSold) * 1.0 )/ COUNT(DISTINCT pd.PromotionID)) OVER (), 2) AS DECIMAL(10,2))
        -- partitions by overall average to compare marketeer performance against all marketeers regardless of ticket or promotion type
    END AS "Performance Ratio"

FROM 
    promotionDim AS pd
    LEFT JOIN (
        SELECT 
            PromotionID,
            TicketID,
            SUM(TicketsSold) AS TicketsSold
        FROM 
            EventFact
        GROUP BY 
            PromotionID, TicketID
    ) AS pl ON pd.PromotionID = pl.PromotionID -- sum of tickets sold per promotion and ticket type (aggregated to avoid inflation of ticket sales)

    LEFT JOIN MarketeerDim AS md ON pd.MarketeerID = md.MarketeerID
    LEFT JOIN TicketDim AS td ON pl.TicketID = td.TicketID

GROUP BY ROLLUP 
    (md.MarketeerName, 
    pd.promotionType, 
    td.TicketType)

ORDER BY 
    "Marketeer Name" ASC, 
    "Promotion Type", 
    "Ticket Type";

