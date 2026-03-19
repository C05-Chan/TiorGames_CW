

-- SELECT
--     pigd.PlayerInGamePositionInGame AS [Role],
--     cd.ChampionName,
--     cd.ChampionReleaseDate,
--     CASE
--         WHEN cd.ChampionType LIKE '%Bruiser%' THEN 'Bruiser'
--         WHEN cd.ChampionType LIKE '%Healer%' THEN 'Healer'
--         WHEN cd.ChampionType LIKE '%Support%' THEN 'Support'
--         WHEN cd.ChampionType LIKE '%Tank%' THEN 'Tank'
--         WHEN cd.ChampionType LIKE '%Melee Assassin%' THEN 'Melee Assassin'
--         WHEN cd.ChampionType LIKE '%Ranged Assassin%' THEN 'Ranged Assassin'
--     END AS [Champion Type],

--     COUNT(*) AS [Pick Count],
--     CAST(
--         COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (PARTITION BY pigd.PlayerInGamePositionInGame)
--         AS DECIMAL(6,2)
--     ) AS [Pick Rate],

--     ph.HighlightCount AS [Highlight Appearance],
--     ph.HighlightTypes AS [Highlights Type],

--     CAST(AVG(prd.PRKills) AS DECIMAL(6,2)) AS Avg_Kills,
--     CAST(AVG(prd.PRDeaths) AS DECIMAL(6,2)) AS Avg_Deaths,
--     CAST(AVG(prd.PRAssists) AS DECIMAL(6,2)) AS Avg_Assists,
--     CAST(
--         (AVG(prd.PRKills) + AVG(prd.PRAssists)) / NULLIF(AVG(prd.PRDeaths),0)
--         AS DECIMAL(6,2)
--     ) AS KDA_Ratio

-- FROM PlayerInGameDim pigd
-- JOIN ChampionDim cd ON pigd.ChampionID = cd.ChampionID
-- JOIN GameFact gf ON pigd.GameID = gf.GameID
-- LEFT JOIN PersonalRecordDim prd ON pigd.PRID = prd.PRID

-- -- Aggregate highlights per champion+role
-- LEFT JOIN (
--     SELECT 
--         pigd2.ChampionID,
--         pigd2.PlayerInGamePositionInGame,
--         COUNT(DISTINCT gf2.HighlightID) AS HighlightCount,
--         STRING_AGG(hd.HighlightType, ', ') AS HighlightTypes
--     FROM PlayerInGameDim pigd2
--     JOIN GameFact gf2 ON pigd2.GameID = gf2.GameID
--     LEFT JOIN HighlightDim hd ON gf2.HighlightID = hd.HighlightID
--     GROUP BY pigd2.ChampionID, pigd2.PlayerInGamePositionInGame
-- ) ph ON ph.ChampionID = pigd.ChampionID 
--     AND ph.PlayerInGamePositionInGame = pigd.PlayerInGamePositionInGame

-- GROUP BY 
--     pigd.PlayerInGamePositionInGame,
--     cd.ChampionName,
--     cd.ChampionReleaseDate,
--     cd.ChampionType,
--     ph.HighlightCount,
--     ph.HighlightTypes
-- ORDER BY pigd.PlayerInGamePositionInGame, cd.ChampionName;

-- SELECT
--     cd.ChampionName AS "Champion",
--     cd.ChampionReleaseDate AS "Release Date",
--     CAST((COUNT(pigd.ChampionID)* 1.0/COUNT(DISTINCT gf.GameID)) AS DECIMAL(6,2)) AS PickRate,
--     COUNT(gf.HighlightID) AS "Champion in Highlight",

--     (
--     SELECT STRING_AGG(ht.HighlightType, ', ')
--     FROM (
--         SELECT DISTINCT hd2.HighlightType
--         FROM GameFact gf2
--         JOIN HighlightDim hd2 ON gf2.HighlightID = hd2.HighlightID
--         JOIN PlayerInGameDim pigd2 ON gf2.GameID = pigd2.GameID
--         WHERE pigd2.ChampionID = pigd.ChampionID
--     ) ht
-- ) AS [Highlights Type],

-- (
--     SELECT STRING_AGG(ci.ChampionItemName, ', ')
--     FROM (
--         SELECT TOP 10
--             cid2.ChampionItemName
--         FROM PlayerInGameDim pigd3
--         JOIN ChampionInGameSpecDim cigsd2
--             ON pigd3.PlayerInGameID = cigsd2.PlayerInGameID
--         JOIN ChampionItemDim cid2
--             ON cigsd2.ChampionItemID = cid2.ChampionItemID
--         WHERE pigd3.ChampionID = pigd.ChampionID
--         GROUP BY cid2.ChampionItemName
--         ORDER BY COUNT(*) DESC
--     ) ci
-- ) AS [Highlight Items],

--     CAST(AVG(PRKills) AS DECIMAL(6,2)) AS Avg_Kills,
--     CAST(AVG(PRDeaths) AS DECIMAL(6,2)) AS Avg_Deaths,
--     CAST(AVG(PRAssists) AS DECIMAL(6,2)) AS Avg_Assists,
--     CAST((AVG(PRKills) + AVG(PRAssists)) / NULLIF(AVG(PRDeaths),0) AS DECIMAL(6,2)) AS KDA_Ratio
-- FROM
--     GameFact AS gf
--     LEFT JOIN PlayerInGameDim AS pigd ON gf.GameID = pigd.GameID
--     LEFT JOIN ChampionDim AS cd ON pigd.ChampionID = cd.ChampionID
--     JOIN HighlightDim AS hd ON gf.HighlightID = hd.HighlightID
--     LEFT JOIN PersonalRecordDim AS prd ON pigd.PRID = prd.PRID
--     LEFT JOIN ChampionInGameSpecDim AS cigsd ON pigd.PlayerInGameID = cigsd.PlayerInGameID
--     LEFT JOIN ChampionItemDim AS cid ON cigsd.ChampionItemID = cid.ChampionItemID
--     LEFT JOIN EventDim AS ed ON gf.EventID = ed.EventID
--     LEFT JOIN DateDim AS dd ON ed.EventStartDateID = dd.DateID
-- WHERE
--     dd.DateValue <= CAST(GETDATE() AS DATE)
-- GROUP BY
--     cd.ChampionName,
--     pigd.ChampionID,
--     cd.ChampionReleaseDate;




-- QUERY 5: Which champions is the has the highest pickrate for their role (jgl, bot, mid,top and sup) their release rate and type, how many times are they in highlights and the rate, type of highlight they're in the avg kda and the ka:d ratio in the most recent event and then using off_set fun, compare that to the previous event. 

-- This query identifies champions most featured in highlights, their pick and win rates, and associated items. Insights help improve game balance, maintain fair competitive play, allowing longer play time and high intensity and uncertainty in matches and increase player satisfaction and enhance player engagement.

SELECT
    pigd.PlayerInGamePositionInGame AS "Position",
    cd.ChampionName AS "Champion",
    cd.ChampionReleaseDate AS "Release Date",
    COUNT(*) AS "Times in Lane",
    CASE
        WHEN cd.ChampionType LIKE '%Bruiser%' THEN 'Bruiser'
        WHEN cd.ChampionType LIKE '%Healer%' THEN 'Healer'
        WHEN cd.ChampionType LIKE '%Support%' THEN 'Support'
        WHEN cd.ChampionType LIKE '%Tank%' THEN 'Tank'
        WHEN cd.ChampionType LIKE '%Melee Assassin%' THEN 'Melee Assassin'
        WHEN cd.ChampionType LIKE '%Ranged Assassin%' THEN 'Ranged Assassin'
    END AS "Champion Type",

    CAST((COUNT(*)/COUNT(gf.GameID)) AS DECIMAL (6,2)) AS "Pick Rate"

FROM
    (SELECT DISTINCT GameID FROM GameFact) AS gf
    JOIN PlayerInGameDim pigd ON gf.GameID = pigd.GameID
    JOIN ChampionDim cd ON cd.ChampionID = pigd.ChampionID
GROUP BY
        cd.ChampionName,
        pigd.ChampionID,
        cd.ChampionReleaseDate,
        cd.ChampionType,
        pigd.PlayerInGamePositionInGame;

