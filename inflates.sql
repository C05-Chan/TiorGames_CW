

SELECT 
    "Dimension" as "Dimension",
    allDimensions.[Sales Difference] AS "Sales Difference",
    CAST(ROUND(allDimensions.[Sales Difference] * 100.0 / SUM(allDimensions.[Sales Difference]) OVER (), 2) AS decimal(10,2)) AS "Impact On Ticket Sales (%)"
FROM (
    SELECT 
        'Player' AS Dimension,
        MAX(AvgTicketsSold) - MIN(AvgTicketsSold) AS [Sales Difference]
    FROM (
        SELECT 
            pd.PlayerGameName AS Player,
            AVG(tickets.TicketsSold) AS AvgTicketsSold
        FROM 
            GameFact gf
            LEFT JOIN PlayerInGameDim AS pigd ON gf.GameID = pigd.GameID
            LEFT JOIN PlayerDim AS pd ON pigd.PlayerID = pd.PlayerID
            LEFT JOIN (
                SELECT 
                    EventID, 
                    SUM(TicketsSold) AS TicketsSold
                FROM 
                    EventFact
                GROUP BY 
                    EventID
            ) AS tickets ON gf.EventID = tickets.EventID

        GROUP BY 
            pd.PlayerGameName

        ) AS player

    UNION ALL

    SELECT 
        'Club' AS Dimension,
        MAX(AvgTicketsSold) - MIN(AvgTicketsSold) AS [Sales Difference]
    FROM (
        SELECT 
            cd.ClubName AS Club,
            AVG(tickets.TicketsSold) AS AvgTicketsSold
        FROM GameFact gf
        LEFT JOIN PlayerInGameDim pigd ON gf.GameID = pigd.GameID
        LEFT JOIN ClubDim cd ON pigd.ClubID = cd.ClubID
        LEFT JOIN (
            SELECT EventID, SUM(TicketsSold) AS TicketsSold
            FROM EventFact
            GROUP BY EventID
        ) tickets ON gf.EventID = tickets.EventID
        GROUP BY cd.ClubName
    ) AS club

    UNION ALL

    SELECT 
        'Location' AS Dimension,
        MAX(AvgTicketsSold) - MIN(AvgTicketsSold) AS [Sales Difference]
    FROM (
        SELECT 
            ld.Country,
            AVG(tickets.TicketsSold) AS AvgTicketsSold
        FROM GameFact gf
        LEFT JOIN StadiumDim sd ON gf.StadiumID = sd.StadiumID
        LEFT JOIN LocationDim ld ON sd.StadiumLocationID = ld.LocationID
        LEFT JOIN (
            SELECT EventID, SUM(TicketsSold) AS TicketsSold
            FROM EventFact
            GROUP BY EventID
        ) tickets ON gf.EventID = tickets.EventID
        GROUP BY ld.Country
    ) AS location

    UNION ALL

    SELECT 
        'Event (MSI vs Worlds)' AS Dimension,
        MAX(AvgTicketsSold) - MIN(AvgTicketsSold) AS [Sales Difference]
    FROM (
        SELECT 
            ed.EventName,
            AVG(tickets.TicketsSold) AS AvgTicketsSold
        FROM EventFact ef
        LEFT JOIN EventDim ed ON ef.EventID = ed.EventID
        LEFT JOIN (
            SELECT EventID, SUM(TicketsSold) AS TicketsSold
            FROM EventFact
            GROUP BY EventID
        ) tickets ON ef.EventID = tickets.EventID
        GROUP BY ed.EventName
    ) AS event

    UNION ALL

    SELECT 
        'Promotion' AS Dimension,
        MAX(AvgTicketsSold) - MIN(AvgTicketsSold) AS [Sales Difference]
    FROM (
        SELECT 
            pr.PromotionID,
            AVG(tickets.TicketsSold) AS AvgTicketsSold
        FROM EventFact ef
        LEFT JOIN PromotionDim pr ON ef.PromotionID = pr.PromotionID
        LEFT JOIN (
            SELECT EventID, SUM(TicketsSold) AS TicketsSold
            FROM EventFact
            GROUP BY EventID
        ) tickets ON ef.EventID = tickets.EventID
        GROUP BY pr.PromotionID
    ) AS promotion
) AS allDimensions
ORDER BY [Sales Difference] DESC;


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
    ) AS sm ON md.MerchandiseID = sm.MerchandiseID -- store merchandise


    LEFT JOIN (
        SELECT 
            MerchandiseID,
            SUM(MerchandiseSold) AS OnlineSold,
            SUM(MerchandiseSoldPND) AS OnlineSoldPND
        FROM 
            OnlineSalesFact
        GROUP BY 
            MerchandiseID
    ) AS om ON md.MerchandiseID = om.MerchandiseID -- online  merchandise 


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
    ) AS rm ON md.MerchandiseID = rm.MerchandiseID -- refund merchandise 

WHERE
    (sm.StoreSold + om.OnlineSold) > 0 

ORDER BY
    MAX((sm.StoreSoldPND + om.OnlineSoldPND) - (rm.StoreRefundedPND + rm.OnlineRefundedPND)) OVER (PARTITION BY md.MerchandiseType) DESC; 



SELECT
    COALESCE(ld.Country, 'All Countries') AS "Country",

    CASE
        WHEN ld.Country IS NULL AND sd.StadiumName IS NULL THEN 'Grand Total'
        WHEN sd.StadiumName IS NULL THEN CONCAT(ld.Country, ' Total')
        ELSE sd.StadiumName
    END AS "Stadium",

    CONCAT_WS(' ', ed.EventName, ed.EventYear) AS "Event",

    RANK() OVER ( ORDER BY MAX(es.NumSpectators) * 1.0 / NULLIF(MAX(sd.StadiumCapacity),0) DESC) AS "Efficiency Rank",

    CAST(MAX(es.NumSpectators) * 1.0 / NULLIF(MAX(sd.StadiumCapacity),0) * 100 AS DECIMAL(6,2)) AS "Stadium Occupancy (%)",

    CONCAT(COUNT(gf.GameNumberOfPause), '/', COUNT(gf.GameID), ' (',CAST(COUNT(gf.GameNumberOfPause) * 100.0 / NULLIF(COUNT(gf.GameID),0) AS DECIMAL(6,2)),')') AS "Paused Games (%)",

    CONCAT(SUM(gf.GameNumberOfPause * pd.TechnicalIssue), '/',SUM(gf.GameNumberOfPause), ' (',CAST(SUM(gf.GameNumberOfPause * pd.TechnicalIssue) * 100.0 / NULLIF(SUM(gf.GameNumberOfPause),0) AS DECIMAL(6,2)),')') AS "Technical Pauses/ Total Pauses (% Rate)",

    CAST((COUNT(gf.GameNumberOfPause) * 1.0 / NULLIF(COUNT(gf.GameID),0) * SUM(gf.GameNumberOfPause * pd.TechnicalIssue)/ NULLIF(SUM(gf.GameNumberOfPause),0)) * 100.0 AS DECIMAL(6,2)) AS "Technical Pause Rate (% Rate)",

    CAST(SUM(gf.GameDurationOfPause)* (SUM(gf.GameNumberOfPause * pd.TechnicalIssue) * 1.0 / NULLIF(SUM(gf.GameNumberOfPause),0))/ NULLIF(SUM(gf.GameNumberOfPause * pd.TechnicalIssue),0) AS DECIMAL(6,2)) AS "Avg. Duration perTech Pause (Mins)",

    CAST(((((COUNT(gf.GameNumberOfPause) * 1.0 / NULLIF(COUNT(gf.GameID),0)  -- Avg pauses per game 
    * 
    SUM(gf.GameNumberOfPause * pd.TechnicalIssue) / NULLIF(SUM(gf.GameNumberOfPause),0)) --tech pause ratio
    *  
    (SUM(gf.GameDurationOfPause) * (SUM(gf.GameNumberOfPause * pd.TechnicalIssue) * 1.0 / NULLIF(SUM(gf.GameNumberOfPause),0)) / NULLIF(SUM(gf.GameNumberOfPause * pd.TechnicalIssue),0))) -- avg tech pause duration
    / 
    (SUM(gf.GameDuration) / NULLIF(COUNT(gf.GameID),0)) * 100.0 --  avg game duration
    / 
    (MAX(es.NumSpectators) * 1.0 / NULLIF(MAX(sd.StadiumCapacity),0) * 100)) -- relative by stadium utilisation
    * 100.0) AS DECIMAL (10,2)) AS "Technical Pause Impact (%)"

FROM 
    GameFact AS gf
    LEFT JOIN StadiumDim AS sd ON gf.StadiumID = sd.StadiumID

    LEFT JOIN (
        SELECT 
            EventID, 
            MAX(SpectatorsNumber) AS NumSpectators
        FROM 
            EventFact
        GROUP BY 
            EventID
    ) AS es ON sd.StadiumID = es.EventID --Aggregate spectators by event to get the number of spectators for each stadium 

    LEFT JOIN EventDim AS ed ON ed.EventID = gf.EventID
    LEFT JOIN LocationDim AS ld ON sd.StadiumLocationID = ld.LocationID

    LEFT JOIN (
        SELECT 
            PauseID,
            CASE 
                WHEN PauseType IN ('Connectivity', 'Equipment Failure') THEN 1 
                ELSE 0 
            END AS TechnicalIssue
        FROM PauseDim
    ) pd ON gf.PauseID = pd.PauseID -- Identifies if the pauses was technical or not.

GROUP BY GROUPING SETS
    (
        (ed.EventName, ed.EventYear, ld.Country, sd.StadiumName),
        (ld.Country),
        ()
    )

HAVING 
    MAX(es.NumSpectators) > 0

ORDER BY 
    "Country" ASC,
    "Efficiency Rank";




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
        CAST(ROUND(((SUM(pl.TicketsSold) * 1.0) / COUNT(DISTINCT pd.PromotionID))/ AVG((SUM(pl.TicketsSold) * 1.0 )/ COUNT(DISTINCT pl.PromotionID)) OVER ( PARTITION BY td.TicketType), 2) AS DECIMAL(10,2)) 

        WHEN pd.PromotionType IS NOT NULL THEN 
        CAST(ROUND(((SUM(pl.TicketsSold) * 1.0) / COUNT(DISTINCT pd.PromotionID))/AVG((SUM(pl.TicketsSold) * 1.0) / COUNT(DISTINCT pd.PromotionID)) OVER ( PARTITION BY pd.PromotionType), 2) AS DECIMAL(10,2)) 

        ELSE
        CAST(ROUND(((SUM(pl.TicketsSold) * 1.0) / COUNT(DISTINCT pd.PromotionID))/AVG((SUM(pl.TicketsSold) * 1.0 )/ COUNT(DISTINCT pd.PromotionID)) OVER (), 2) AS DECIMAL(10,2))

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
    ) AS pl ON pd.PromotionID = pl.PromotionID -- Aggregate tickets sold by promotion and ticket type to stop inflation of ticket sales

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


SELECT 
    "Year",
    "Role",
    "Bruiser",
    "Healer",
    "Support",
    "Tank",
    "Melee Assassin",
    "Ranged Assassin"
FROM (
    SELECT
        ed.EventYear AS "Year",
        pigd.PlayerInGamePositionInGame AS "Role",

        CASE
            WHEN cd.ChampionType LIKE '%Bruiser%' THEN 'Bruiser'
            WHEN cd.ChampionType LIKE '%Healer%' THEN 'Healer'
            WHEN cd.ChampionType LIKE '%Support%' THEN 'Support'
            WHEN cd.ChampionType LIKE '%Tank%' THEN 'Tank'
            WHEN cd.ChampionType LIKE '%Melee Assassin%' THEN 'Melee Assassin'
            WHEN cd.ChampionType LIKE '%Ranged Assassin%' THEN 'Ranged Assassin'
        END AS "Champion Type"

    FROM 
        PlayerInGameDim AS pigd
        LEFT JOIN ChampionDim AS cd ON pigd.ChampionID = cd.ChampionID
        LEFT JOIN GameFact AS gf ON pigd.GameID = gf.GameID
        LEFT JOIN EventDim AS ed ON gf.EventID = ed.EventID

    WHERE
        ed.EventYear = (SELECT MAX(EventYear) FROM EventDim)
        OR ed.EventYear = (SELECT MAX(EventYear) - 1 FROM EventDim)

) AS up

PIVOT (
    COUNT("Champion Type")

    FOR "Champion Type" IN (
        "Bruiser",
        "Healer",
        "Support",
        "Tank",
        "Melee Assassin",
        "Ranged Assassin"
    )
) AS pvt

ORDER BY 
    "Year", 
    "Role";



SELECT 
    ed.EventYear AS "Year",
    pigd.PlayerInGamePositionInGame AS "Role",

    CASE
        WHEN cd.ChampionType LIKE '%Bruiser%' THEN 'Bruiser'
        WHEN cd.ChampionType LIKE '%Healer%' THEN 'Healer'
        WHEN cd.ChampionType LIKE '%Support%' THEN 'Support'
        WHEN cd.ChampionType LIKE '%Tank%' THEN 'Tank'
        WHEN cd.ChampionType LIKE '%Melee Assassin%' THEN 'Melee Assassin'
        WHEN cd.ChampionType LIKE '%Ranged Assassin%' THEN 'Ranged Assassin'
    END AS "Champion Type",
    
    cid.ChampionItemName AS "Item Name",
    COUNT(cid.ChampionItemID) AS "Item Count"

FROM 
    PlayerInGameDim AS pigd
    LEFT JOIN ChampionDim AS cd ON pigd.ChampionID = cd.ChampionID
    LEFT JOIN GameFact AS gf ON pigd.GameID = gf.GameID
    LEFT JOIN ChampionInGameSpecDim AS cigsd ON pigd.PlayerInGameID = cigsd.PlayerInGameID
    INNER JOIN ChampionItemDim AS cid ON cigsd.ChampionItemID = cid.ChampionItemID
    LEFT JOIN EventDim AS ed ON gf.EventID = ed.EventID

WHERE
    (ed.EventYear = (SELECT MAX(EventYear) FROM EventDim) OR ed.EventYear = (SELECT MAX(EventYear) - 1 FROM EventDim))
    AND
    gf.HighlightID IS NOT NULL 
    AND 
    gf.gameDuration >= (SELECT AVG(gameDuration) FROM GameFact)

GROUP BY 
    pigd.PlayerInGamePositionInGame,
    cd.ChampionType,
    ed.EventYear,
    cid.ChampionItemName

ORDER BY
    pigd.PlayerInGamePositionInGame,
    cd.ChampionType,
    "Item Count" DESC;


SELECT 
    cld.ClubName AS "Club",
    PlayersStats.AvgKDA AS "Avg KDA per Club",
    CoachesImpact.Impact AS "Coaches Impact on Team",

    CASE
        WHEN 
            ((0.7 * PlayersStats.AvgKDA) +(0.3 * CoachesImpact.Impact))> AVG((0.7 * PlayersStats.AvgKDA) + (0.3 * CoachesImpact.Impact)) OVER () THEN 'Upper Bracket'
        ELSE 'Lower Bracket'
    END AS "Performance Category"

FROM 

    ClubDim AS cld

    LEFT JOIN (
        SELECT 
            pigd.ClubID AS ClubID,
            AVG((prd.PRKills + prd.PRAssists) * 1.0 / NULLIF(prd.PRDeaths, 0)) AS AvgKDA

        FROM 
            EventDim AS ed
            LEFT JOIN DateDim AS dd ON ed.EventEndDateID = dd.DateID
            LEFT JOIN GameFact AS gf ON ed.EventID = gf.EventID
            LEFT JOIN PlayerInGameDim AS pigd ON gf.GameID = pigd.GameID
            LEFT JOIN PersonalRecordDim AS prd ON pigd.PRID = prd.PRID

        WHERE dd.DateValue = (
            SELECT 
                MAX(Date.DateValue) AS DateValue
            FROM 
                EventDim as Event 
                JOIN DateDim as Date ON Event.EventEndDateID = Date.DateID
        )
        
        GROUP BY 
            pigd.ClubID

    ) AS PlayersStats ON cld.ClubID = PlayersStats.ClubID

    LEFT JOIN (
        SELECT 
            ccd.ClubID AS ClubID,

            AVG(
                CASE 
                    WHEN ccd.CoachPosition = 'head coach' THEN 3
                    WHEN ccd.CoachPosition = 'strategic coach' THEN 2
                    ELSE 1
                END * cod.CoachYearsOfExperience
            ) AS Impact

        FROM 
            ClubCoachDim AS ccd
            JOIN CoachDim AS cod ON ccd.CoachID = cod.CoachID

        WHERE
            ccd.CoachEndDate IS NULL

        GROUP BY 
            ccd.ClubID
    ) AS CoachesImpact ON cld.ClubID = CoachesImpact.ClubID

    WHERE 

        PlayersStats.AvgKDA IS NOT NULL;













-----------------------------------------



SELECT 
    Dimension,
    SalesDifference,
    CAST(ROUND(SalesDifference * 100.0 / SUM(SalesDifference) OVER (), 2) AS DECIMAL(10,2)) AS ImpactPercentage
FROM
(
    -- Player
    SELECT 
        'Player' AS Dimension,
        MAX(AvgTickets) - MIN(AvgTickets) AS SalesDifference
    FROM
    (
        SELECT 
            pd.PlayerGameName,
            AVG(t.TicketsSold) AS AvgTickets
        FROM GameFact gf
        LEFT JOIN PlayerInGameDim pigd ON gf.GameID = pigd.GameID
        LEFT JOIN PlayerDim pd ON pigd.PlayerID = pd.PlayerID
        LEFT JOIN EventFact t ON gf.EventID = t.EventID
        GROUP BY pd.PlayerGameName
    ) p

    UNION ALL

    -- Club
    SELECT 
        'Club',
        MAX(AvgTickets) - MIN(AvgTickets)
    FROM
    (
        SELECT 
            cd.ClubName,
            AVG(t.TicketsSold) AS AvgTickets
        FROM GameFact gf
        LEFT JOIN PlayerInGameDim pigd ON gf.GameID = pigd.GameID
        LEFT JOIN ClubDim cd ON pigd.ClubID = cd.ClubID
        LEFT JOIN EventFact t ON gf.EventID = t.EventID
        GROUP BY cd.ClubName
    ) c

    UNION ALL

    -- Location
    SELECT 
        'Location',
        MAX(AvgTickets) - MIN(AvgTickets)
    FROM
    (
        SELECT 
            ld.Country,
            AVG(t.TicketsSold) AS AvgTickets
        FROM GameFact gf
        LEFT JOIN StadiumDim sd ON gf.StadiumID = sd.StadiumID
        LEFT JOIN LocationDim ld ON sd.StadiumLocationID = ld.LocationID
        LEFT JOIN EventFact t ON gf.EventID = t.EventID
        GROUP BY ld.Country
    ) l

) x
ORDER BY SalesDifference DESC;

