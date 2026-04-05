-- DWHu1p4418

-- ENSURE YOU HAVE SELECTED THE CORRECT DATABASE (TiorGames) BEFORE RUNNING THESE QUERIES!

/* Question 1 Query the Data Warehouse */

-- Query 1: This query allows the business to identify which factors are most impactful in driving higher ticket sales, which can inform marketing strategies and promotional efforts. This shows their impact as a percentage of the total impact across all dimensions, which can help the business prioritize which areas to focus on to maximize revenue and attendance at events. By understanding which dimensions are most influential in driving ticket sales, the business can focus its resources on those areas to maximize revenue and attendance at events.

-- By understanding which dimensions are most influential in driving ticket sales, the business can focus its resources on those areas to maximize revenue and attendance at events.
-- Query 1: Which dimension (location, club, player, promotion or marketeer or event type) impacts ticket sales?
    -- This query allows the business to identify which factors are most strongly associated with higher ticket sales, which can inform marketing strategies and promotional efforts. By understanding which dimensions are most influential in driving ticket sales, the business can focus its resources on those areas to maximize revenue and attendance at events.
-- Query: Individual dimensions’ impact percent across all ticket sales

-- Query 1: Which dimension (location, club, player, promotion or marketeer or event type) impacts ticket sales?
    -- This query allows the business to identify which factors are most strongly associated with higher ticket sales, which can inform marketing strategies and promotional efforts. By understanding which dimensions are most influential in driving ticket sales, the business can focus its resources on those areas to maximize revenue and attendance at events.
-- Query: Individual dimensions’ impact percent across all ticket sales

SELECT 
    Dimension as "Dimension",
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
        PlayerInGameDim AS pigd
        LEFT JOIN PlayerDim AS pd ON pigd.PlayerID = pd.PlayerID
        INNER JOIN GameFact AS gf ON pigd.GameID = gf.GameID

        LEFT JOIN (
            SELECT 
                EventID, 
                SUM(TicketsSold) AS TicketsSold
            FROM 
                EventFact
            GROUP BY
                EventID
        ) tickets ON gf.EventID = tickets.EventID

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
        FROM 
            PlayerInGameDim AS pigd
            LEFT JOIN ClubDim  AS cd ON pigd.ClubID = cd.ClubID
            INNER JOIN GameFact AS gf ON pigd.GameID = gf.GameID

            LEFT JOIN (
                SELECT 
                    EventID, 
                    SUM(TicketsSold) AS TicketsSold
                FROM 
                    EventFact
                GROUP BY 
                    EventID
            ) tickets ON gf.EventID = tickets.EventID

            GROUP BY 
                cd.ClubName
    ) AS club

    UNION ALL

    SELECT 
        'Location' AS Dimension,
        MAX(AvgTicketsSold) - MIN(AvgTicketsSold) AS [Sales Difference]
    FROM (
        SELECT 
            ld.Country,
            AVG(tickets.TicketsSold) AS AvgTicketsSold
        FROM 
            GameFact AS gf
            LEFT JOIN StadiumDim AS sd ON gf.StadiumID = sd.StadiumID
            LEFT JOIN LocationDim AS ld ON sd.StadiumLocationID = ld.LocationID

            LEFT JOIN (
                SELECT 
                    EventID, 
                    SUM(TicketsSold) AS TicketsSold
                FROM 
                    EventFact
                GROUP BY 
                    EventID
            ) tickets ON gf.EventID = tickets.EventID
            GROUP BY 
                ld.Country
    ) AS location

    UNION ALL

    SELECT 
        'Event (MSI vs Worlds)' AS Dimension,
        MAX(AvgTicketsSold) - MIN(AvgTicketsSold) AS [Sales Difference]
    FROM (
        SELECT 
            ed.EventName,
            AVG(tickets.TicketsSold) AS AvgTicketsSold
        FROM 
            EventFact AS ef
            LEFT JOIN EventDim AS ed ON ef.EventID = ed.EventID

            LEFT JOIN (
                SELECT 
                    EventID, 
                    SUM(TicketsSold) AS TicketsSold
                FROM 
                    EventFact
                GROUP BY 
                    EventID
            ) tickets ON ef.EventID = tickets.EventID
            GROUP BY 
                ed.EventName
    ) AS event

    UNION ALL

    SELECT 
        'Promotion' AS Dimension,
        MAX(AvgTicketsSold) - MIN(AvgTicketsSold) AS [Sales Difference]
    FROM (
        SELECT 
            pr.PromotionID,
            AVG(tickets.TicketsSold) AS AvgTicketsSold
        FROM 
            EventFact AS ef
            LEFT JOIN PromotionDim AS pr ON ef.PromotionID = pr.PromotionID

            LEFT JOIN (
                SELECT
                    EventID, 
                    SUM(TicketsSold) AS TicketsSold
                FROM 
                    EventFact
                GROUP BY 
                    EventID
            ) tickets ON ef.EventID = tickets.EventID
            GROUP BY 
                pr.PromotionID
        ) AS promotion
) AS allDimensions
ORDER BY [Sales Difference] DESC;

-- Query 2: This query ranks the most sold merchandise and most refunded merchandise, separated by online vs store sales, and who provides the merchandise and where. This information can be used to inform inventory management, marketing strategies, and customer service efforts and Orders by the highest net revenue after refunds within each merchandise type, and then by merchandise type.

SELECT
    RANK() OVER (PARTITION BY md.MerchandiseType ORDER BY ((storeMerch.StoreSoldPND + onlineMerch.OnlineSoldPND)  - (refundMerch.StoreRefundedPND + refundMerch.OnlineRefundedPND)) DESC) AS "Sales Rank",

    md.MerchandiseType AS "Merchandise",
    pd.ProviderName AS "Provider",

    storeMerch.StoreSold + onlineMerch.OnlineSold AS "Total Merchandise Sold",

    refundMerch.StoreRefunded + refundMerch.OnlineRefunded AS "Total Merchandise Refunded",

    (storeMerch.StoreSold + onlineMerch.OnlineSold) - (refundMerch.StoreRefunded + refundMerch.OnlineRefunded) AS "Net Sold Merchandise After Refunds",

    (storeMerch.StoreSoldPND + onlineMerch.OnlineSoldPND)  - (refundMerch.StoreRefundedPND + refundMerch.OnlineRefundedPND) AS "Net Revenue After Refund (£)",

    CAST(
        (
            (refundMerch.StoreRefunded + refundMerch.OnlineRefunded) * 100.0 / (storeMerch.StoreSold + onlineMerch.OnlineSold)
        ) 
    AS DECIMAL(5,2)) AS "Total Sales Refunded (%)",

    CAST(
        (refundMerch.StoreRefunded * 100.0 / storeMerch.StoreSold) 
    AS DECIMAL(5,2)) AS "Store Sales Refunded (%)",

    CAST(
        (refundMerch.OnlineRefunded * 100.0 / onlineMerch.OnlineSold) AS DECIMAL(5,2)
    ) AS "Online Sales Refunded %"

FROM 
    MerchandiseDim AS md
    LEFT JOIN ProviderDim AS pd ON md.MerchandiseProviderID = pd.ProviderID

    LEFT JOIN (
        SELECT 
            MerchandiseID,
            SUM(MerchandiseSold) AS StoreSold,
            SUM(MerchandiseSoldPND) AS StoreSoldPND
        FROM 
            EventFact
        GROUP BY 
            MerchandiseID
    ) AS storeMerch ON md.MerchandiseID = storeMerch.MerchandiseID 


    LEFT JOIN (
        SELECT 
            MerchandiseID,
            SUM(MerchandiseSold) AS OnlineSold,
            SUM(MerchandiseSoldPND) AS OnlineSoldPND
        FROM 
            OnlineSalesFact
        GROUP BY 
            MerchandiseID
    ) AS onlineMerch ON md.MerchandiseID = onlineMerch.MerchandiseID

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
    ) AS refundMerch ON md.MerchandiseID = refundMerch.MerchandiseID

WHERE
    (storeMerch.StoreSold + onlineMerch.OnlineSold) > 0 

ORDER BY 
    md.MerchandiseType,
    "Sales Rank"

-- Query 3: Ranked the Stadiums based on sales as % of capacity efficiency per event, and display how many total pauses the stadium had for that event, and the % were due to connectivity or equipment failure, the avg of duration pause due to connectivity or equipment failure and impact on the audicence by amount by time = the severity of frequency.     

-- This query allows the business to identify which locations are most efficient at selling tickets relative to their capacity, which can inform decisions about where to host events, how to allocate resources for promotions qne which venues may be taking too much resources when they are underperforming. Additionally, understanding the frequency of interruptions or pauses at different locations can help the business identify potential issues with connectivity or equipment, and take steps to address these issues to improve the overall experience for attendees and players. This information can also be used to inform decisions about which venues to use for future events, and how to allocate resources for technical support and infrastructure improvements.

SELECT
    COALESCE(ld.Country, 'All Countries') AS "Country",

    CASE
        WHEN ld.Country IS NULL AND sd.StadiumName IS NULL THEN 'Grand Total'
        WHEN sd.StadiumName IS NULL THEN CONCAT(ld.Country, ' Total')
        ELSE sd.StadiumName
    END AS "Stadium",

    CONCAT_WS(' ', ed.EventName, ed.EventYear) AS "Event",

    RANK() OVER ( ORDER BY MAX(eventSpectators.SpectatorsNum) * 1.0 / NULLIF(MAX(sd.StadiumCapacity),0) DESC) AS "Efficiency Rank",

    CAST(
        MAX(eventSpectators.SpectatorsNum) * 1.0 / NULLIF(MAX(sd.StadiumCapacity),0) * 100 
    AS DECIMAL(6,2)) AS "Stadium Occupancy (%)",

    CONCAT(
        COUNT(gf.GameNumberOfPause), 
        '/', 
        COUNT(gf.GameID), 
        ' (', 
        CAST(COUNT(gf.GameNumberOfPause) * 100.0 / NULLIF(COUNT(gf.GameID),0) AS DECIMAL(6,2)),
        ')'
    )"Paused Games (%)",

    CONCAT(
        SUM(gf.GameNumberOfPause * pauseType.TechnicalIssue), 
        '/',
        SUM(gf.GameNumberOfPause), 
        ' (',
        CAST(SUM(gf.GameNumberOfPause * pauseType.TechnicalIssue) * 100.0 / NULLIF(SUM(gf.GameNumberOfPause),0) AS DECIMAL(6,2)),
        ')'
    ) AS "Technical Pauses/ Total Pauses (% Rate)",

    CAST(
        (COUNT(gf.GameNumberOfPause) * 1.0 / NULLIF(COUNT(gf.GameID),0) * SUM(gf.GameNumberOfPause * pauseType.TechnicalIssue)
        / NULLIF(SUM(gf.GameNumberOfPause),0)) * 100.0 
    AS DECIMAL(6,2)) AS "Technical Pause Rate (% Rate)",

    CAST(
        SUM(gf.GameDurationOfPause)* (SUM(gf.GameNumberOfPause * pauseType.TechnicalIssue) * 1.0 / NULLIF(SUM(gf.GameNumberOfPause),0))
        / NULLIF(SUM(gf.GameNumberOfPause * pauseType.TechnicalIssue),0) 
    AS DECIMAL(6,2)) AS "Avg. Duration perTech Pause (Mins)",

CAST(
    (
        ((COUNT(gf.GameNumberOfPause) * 1.0 / NULLIF(COUNT(gf.GameID),0))  
            
            * (SUM(gf.GameNumberOfPause * pauseType.TechnicalIssue) * 1.0 / NULLIF(SUM(gf.GameNumberOfPause),0))  

            *  (SUM(gf.GameDurationOfPause) * (SUM(gf.GameNumberOfPause * pauseType.TechnicalIssue) * 1.0 
                / NULLIF(SUM(gf.GameNumberOfPause),0)) / NULLIF(SUM(gf.GameNumberOfPause * pauseType.TechnicalIssue),0)))

        / (SUM(gf.GameDuration) * 1.0 / NULLIF(COUNT(gf.GameID),0))

        / (MAX(eventSpectators.SpectatorsNum) * 1.0 / NULLIF(MAX(sd.StadiumCapacity),0))
    ) * 100.0 
    AS DECIMAL (10,2)) AS "Technical Pause Impact (%)"

FROM 
    (
        SELECT 
            EventID, 
            MAX(SpectatorsNumber) AS SpectatorsNum
        FROM 
            EventFact
        GROUP BY 
            EventID
    ) AS eventSpectators

    LEFT JOIN EventDim AS ed ON ed.EventID = eventSpectators.EventID
    LEFT JOIN GameFact AS gf ON eventSpectators.EventID = gf.EventID
    LEFT JOIN StadiumDim AS sd ON gf.StadiumID = sd.StadiumID
    LEFT JOIN LocationDim AS ld ON sd.StadiumLocationID = ld.LocationID

    LEFT JOIN (
        SELECT 
            PauseID,
            CASE 
                WHEN PauseType IN ('Connectivity', 'Equipment Failure') THEN 1 
                ELSE 0 
            END AS TechnicalIssue
        FROM 
            PauseDim
    ) pauseType ON gf.PauseID = pauseType.PauseID

GROUP BY GROUPING SETS
    (
        (ed.EventName, ed.EventYear, ld.Country, sd.StadiumName),
        (ld.Country),
        ()
    )

HAVING 
    MAX(eventSpectators.SpectatorsNum) > 0

ORDER BY 
    "Country" ASC,
    "Efficiency Rank";


-- Query 4: Compares Marketeer performance in driving ticket sales in terms of average tickets sold per promoptions, in the context of how many promotions they have done, and how their performance compares to the average marketeer performance based on the overall average, the ticket type and the promotion type.

SELECT
    md.MarketeerName AS "Marketeer Name",

    COUNT(DISTINCT pd.PromotionID) AS "Total Promotions",

    td.TicketType AS "Ticket Type",
    pd.promotionType AS "Promotion Type",

    SUM(promotedTickets.TicketsSold) AS "Total Tickets Sold",

    CAST(ROUND((SUM(promotedTickets.TicketsSold) * 1.0) / COUNT(DISTINCT pd.PromotionID),2) AS DECIMAL(10,2)) AS "Average Tickets Per Promotion",


    CASE 
        WHEN md.MarketeerName IS  NULL THEN NULL

        WHEN td.TicketType IS NOT NULL THEN
            CAST(ROUND(
                ((SUM(promotedTickets.TicketsSold) * 1.0) / COUNT(DISTINCT pd.PromotionID))
                / AVG(
                    (SUM(promotedTickets.TicketsSold) * 1.0 )/ COUNT(DISTINCT promotedTickets.PromotionID)
                    ) 
            OVER ( PARTITION BY td.TicketType), 2) AS DECIMAL(10,2)) 

        WHEN pd.PromotionType IS NOT NULL THEN 
            CAST(ROUND(
                ((SUM(promotedTickets.TicketsSold) * 1.0) / COUNT(DISTINCT pd.PromotionID))
                / AVG(
                    (SUM(promotedTickets.TicketsSold) * 1.0) / COUNT(DISTINCT pd.PromotionID)
                    ) 
            OVER ( PARTITION BY pd.PromotionType), 2) AS DECIMAL(10,2)) 

        ELSE
            CAST(ROUND(
                ((SUM(promotedTickets.TicketsSold) * 1.0) / COUNT(DISTINCT pd.PromotionID))
                / AVG(
                    (SUM(promotedTickets.TicketsSold) * 1.0 )/ COUNT(DISTINCT pd.PromotionID)
                    ) 
            OVER (), 2) AS DECIMAL(10,2))
    END AS "Relative Performance"

FROM 
    PromotionDim AS pd

    LEFT JOIN (
        SELECT 
            PromotionID,
            TicketID,
            SUM(TicketsSold) AS TicketsSold
        FROM 
            EventFact
        GROUP BY 
            PromotionID, 
            TicketID
    ) AS promotedTickets ON pd.PromotionID = promotedTickets.PromotionID -- Aggregate tickets sold by promotion and ticket type to stop inflation of ticket sales

    LEFT JOIN MarketeerDim AS md ON pd.MarketeerID = md.MarketeerID
    LEFT JOIN TicketDim AS td ON promotedTickets.TicketID = td.TicketID

GROUP BY ROLLUP 
    (md.MarketeerName, 
    pd.promotionType, 
    td.TicketType)

ORDER BY 
    "Marketeer Name" ASC, 
    "Promotion Type", 
    "Ticket Type";

-- Query 5: Compares the distribution of champion types played across different player roles in the most recent year and the year before, and identifies the most popular items built for each champion type within each role during that period who was in hightlights or had game duration average or above, to understand meta trends and player preferences for different champion types in each role. This information can help the business make informed decisions about balance changes, champion releases, and marketing strategies to enhance player engagement and satisfaction. Additionally, this may indicate what casual players may be interested in purchasing for their own gameplay based on the most popular items built for each champion type in the most recent events, which can inform game balancing within the items or common champion types.

--Query 5A:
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
            ELSE 'Other'
        END AS [Champion Type]

    FROM 
        PlayerInGameDim AS pigd
        LEFT JOIN ChampionDim AS cd ON pigd.ChampionID = cd.ChampionID
        LEFT JOIN GameFact AS gf ON pigd.GameID = gf.GameID
        LEFT JOIN EventDim AS ed ON gf.EventID = ed.EventID

    WHERE
        ed.EventYear = (SELECT MAX(EventYear) FROM EventDim)
        OR 
        ed.EventYear = (SELECT MAX(EventYear) - 1 FROM EventDim)

) AS up

PIVOT (
    COUNT([Champion Type])

    FOR [Champion Type] IN (
        "Bruiser",
        "Healer",
        "Support",
        "Tank",
        "Melee Assassin",
        "Ranged Assassin",
        "Other"
    )
) AS pvt

ORDER BY 
    "Year", 
    "Role";

    -- Query 5B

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
    (
        ed.EventYear = (SELECT MAX(EventYear) FROM EventDim) 
        OR 
        ed.EventYear = (SELECT MAX(EventYear) - 1 FROM EventDim)
    )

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
    "Role",
    "Champion Type",
    "Item Count" DESC;


-- Query 6: This query gives insight on the average players kda based on the latest event and the coach statistics combined to see which teams have better chance of winning and which teams are more strong based on player mechanics and coaches insights.

-- Provides insight on how to organise upper and lower brackets so the players can have a more intese yet enjoyable expeierance and the views can have more intensive games

SELECT 
    cld.ClubName AS "Club",
    playersStats.[Average KDA] AS "Avg KDA per Club",
    coachesImpact.Impact AS "Coaches Impact on Team",

    CASE
        WHEN 
            ((0.7 * playersStats.[Average KDA])+(0.3 * ISNULL(coachesImpact.Impact, 0))) 
            >= 
            AVG(
                (0.7 * playersStats.[Average KDA]) + (0.3 * coachesImpact.Impact)
            ) 
            OVER () THEN 'Upper and Middle Bracket'
        ELSE 'Lower Bracket'
    END AS "Performance Category"

FROM 

    ClubDim AS cld

    LEFT JOIN (
        SELECT 
            pigd.ClubID AS ClubID,

            AVG(
                (prd.PRKills + prd.PRAssists) * 1.0 / NULLIF(prd.PRDeaths, 0)
            ) AS [Average KDA]

        FROM 
            GameFact AS gf
            LEFT JOIN PlayerInGameDim AS pigd ON gf.GameID = pigd.GameID
            LEFT JOIN PersonalRecordDim AS prd ON pigd.PRID = prd.PRID
            LEFT JOIN EventDim AS ed ON gf.EventID = ed.EventID
            LEFT JOIN DateDim AS dd ON ed.EventEndDateID = dd.DateID


        WHERE dd.DateValue = (
            SELECT 
                MAX(Date.DateValue) AS DateValue
            FROM 
                EventDim as Event 
                JOIN DateDim as Date ON Event.EventEndDateID = Date.DateID
        )
        
        GROUP BY 
            pigd.ClubID

    ) AS playersStats ON cld.ClubID = playersStats.ClubID

    LEFT JOIN (
        SELECT 
            ccd.ClubID AS ClubID,

            AVG(
                (CASE 
                    WHEN ccd.CoachPosition = 'head coach' THEN 3
                    WHEN ccd.CoachPosition = 'strategic coach' THEN 2
                    ELSE 1
                END)
                * cod.CoachYearsOfExperience
            ) AS Impact

        FROM 
            ClubCoachDim AS ccd
            JOIN CoachDim AS cod ON ccd.CoachID = cod.CoachID

        WHERE
            ccd.CoachEndDate IS NULL

        GROUP BY 
            ccd.ClubID
    ) AS coachesImpact ON cld.ClubID = coachesImpact.ClubID

    WHERE 
        playersStats.[Average KDA] IS NOT NULL;

