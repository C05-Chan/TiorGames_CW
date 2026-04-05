
-- QUERY 5: Which champions is the has the highest pickrate for their role (jgl, bot, mid,top and sup) their release date and type, how many times are they in highlights and the rate, type of highlight they're in the avg kda and the ka:d ratio in the most recent events in the most recent year and then using off_set fun, compare that to the previous events in the previous years.  - small sample size so pick rates are mining less

-- This query identifies champions most featured in highlights, their pick and win rates, and associated items. Insights help improve game balance, maintain fair competitive play, allowing longer play time and high intensity and uncertainty in matches and increase player satisfaction and enhance player engagement.

-- Select
--     ed.EventYear AS [Event],
--     pigd.PlayerInGamePositionInGame AS [Role],
--     cd.ChampionName,

--     FIRST_VALUE(cd.ChampionName) OVER (
--         PARTITION BY ed.EventYear, pigd.PlayerInGamePositionInGame
--         ORDER BY CAST(COUNT(DISTINCT pigd.GameID) * 100.0 / MAX(eg.TotalGames) AS DECIMAL(6,2)) DESC
--     ) AS [Rank],

--     COUNT(cd.championID) AS [Picked Count],

--     MAX(eg.TotalGames) AS TotalGames,

--     CAST(COUNT(cd.championID) * 100.0 / MAX(eg.TotalGames) AS DECIMAL(6,2)) AS [Pick Rate],

--     CASE
--         WHEN cd.ChampionType LIKE '%Bruiser%' THEN 'Bruiser'
--         WHEN cd.ChampionType LIKE '%Healer%' THEN 'Healer'
--         WHEN cd.ChampionType LIKE '%Support%' THEN 'Support'
--         WHEN cd.ChampionType LIKE '%Tank%' THEN 'Tank'
--         WHEN cd.ChampionType LIKE '%Melee Assassin%' THEN 'Melee Assassin'
--         WHEN cd.ChampionType LIKE '%Ranged Assassin%' THEN 'Ranged Assassin'
--     END AS [Champion Type],

--     cd.ChampionReleaseDate AS [Release Date],

--     COUNT(gf.HighlightID) AS [Highlight Appearance],
--     STRING_AGG(hd.HighlightType, ', ') AS [Highlight Types],
--     CAST(AVG(prd.PRKills) AS DECIMAL(6,2)) AS Avg_Kills,
--     CAST(AVG(prd.PRDeaths) AS DECIMAL(6,2)) AS Avg_Deaths,
--     CAST(AVG(prd.PRAssists) AS DECIMAL(6,2)) AS Avg_Assists,
--     CAST((AVG(prd.PRKills) + AVG(prd.PRAssists)) / NULLIF(AVG(prd.PRDeaths),0) AS DECIMAL(6,2)) AS KDA_Ratio

-- FROM
--     PlayerInGameDim pigd
-- JOIN ChampionDim cd ON pigd.ChampionID = cd.ChampionID
-- JOIN GameFact gf ON pigd.GameID = gf.GameID
-- JOIN EventDim ed ON gf.EventID = ed.EventID
-- JOIN (
--         SELECT 
--             ed.EventYear,
--             COUNT(DISTINCT gf.GameID) AS TotalGames
--         FROM GameFact gf
--         JOIN EventDim ed ON gf.EventID = ed.EventID
--         GROUP BY ed.EventYear
--     ) eg ON ed.EventYear = eg.EventYear
-- LEFT JOIN PersonalRecordDim AS prd ON pigd.PRID = prd.PRID
-- LEFT JOIN HighlightDim hd ON gf.HighlightID = hd.HighlightID

-- WHERE
-- ed.EventYear = (SELECT MAX(EventYear) FROM EventDim) OR ed.EventYear = (SELECT MAX(EventYear) - 1 FROM EventDim)


-- GROUP BY
--     pigd.PlayerInGamePositionInGame,
--     cd.ChampionName,
--     cd.ChampionType,
--     ed.EventYear,
--     cd.ChampionReleaseDate;


-- QUERY 5 new: This maps the distribution of champion types played in the most recent events, broken down by player role (jungle, bot, mid, top, support). This information can help the business understand current meta trends and player preferences for different champion types in each role. By analysing this data, the business can make informed decisions about balance changes ( as the data shows that healers and supports was not generally picked as support roles), champion releases, and marketing strategies to enhance player engagement and satisfaction. 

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
        END AS "Champion Type"

    FROM 
        PlayerInGameDim AS pigd
        JOIN ChampionDim AS cd ON pigd.ChampionID = cd.ChampionID
        JOIN GameFact AS gf ON pigd.GameID = gf.GameID
        JOIN EventDim AS ed ON gf.EventID = ed.EventID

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

FROM PlayerInGameDim AS pigd
JOIN ChampionDim AS cd ON pigd.ChampionID = cd.ChampionID
JOIN GameFact AS gf ON pigd.GameID = gf.GameID
JOIN ChampionInGameSpecDim AS cigsd ON pigd.PlayerInGameID = cigsd.PlayerInGameID
JOIN ChampionItemDim AS cid ON cigsd.ChampionItemID = cid.ChampionItemID
JOIN EventDim AS ed ON gf.EventID = ed.EventID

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
