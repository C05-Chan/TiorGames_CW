
-- Query 6: Rank clubs have the highest average player performance in terms of kills, assists, and deaths, and how does the experience level of their coaches relate to these performance metrics?

    -- This query allows the business to identify which clubs have the highest average player performance, and how the experience level of their coaches may be related to these performance metrics. This information can be used to inform decisions about balance brackets or tournament formats to maintain the competitive integrity of the game and ensure that players are matched against opponents of similar skill levels, which can increase player satisfaction and engagement. Also, this could be track the raising star plays or strong clubs to market on social media and increase the visibility of the game and its players, which can help attract new players and retain existing ones.

-- Could include the side win rate too.SELECT 

-- SELECT
--     cd.ClubName AS "Club Name",
--     AVG((prd.PRKills + prd.PRAssists) / NULLIF(prd.PRDeaths, 0)) AS "Average KA:D Ratio",
--     AVG(coach.CoachYearsOfExperience) AS "Average Coach Experience Level",

-- CASE
--     when RANK() OVER (ORDER BY AVG((prd.PRKills + prd.PRAssists) / NULLIF(prd.PRDeaths, 0)) + AVG(coach.CoachYearsOfExperience) DESC) <= COUNT(*) OVER () / 2
--         THEN 'High Performing Club'
--         ELSE 'Weak Club'
--     END AS "Club Performance Category"

-- FROM PlayerInGameDim pigd
-- JOIN PlayerDim pd ON pigd.PlayerID = pd.PlayerID
-- JOIN PersonalRecordDim prd ON pigd.PRID = prd.PRID
-- JOIN ClubDim cd ON pigd.ClubID = cd.ClubID
-- JOIN ClubCoachDim ccd ON cd.ClubID = ccd.ClubID
-- JOIN CoachDim coach ON ccd.CoachID = coach.CoachID
-- WHERE ccd.CoachEndDate is NULL
-- GROUP BY cd.ClubName;


SELECT 
    cld.ClubID AS "",
    cld.ClubName,

    playerStats.AvgKDA,
    coachStats.TeamCoachImpact,

    CASE
        WHEN 
            ((0.7 * playerStats.AvgKDA) +(0.3 * coachStats.TeamCoachImpact))>= AVG((0.7 * playerStats.AvgKDA) + (0.3 * coachStats.TeamCoachImpact)) OVER () THEN 'Upper Bracket'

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
                MAX(d2.DateValue)
            FROM 
                EventDim AS e2
                JOIN DateDim AS d2 ON e2.EventEndDateID = d2.DateID
        )
        
        GROUP BY 
            pigd.ClubID

    ) AS playerStats ON cld.ClubID = playerStats.ClubID

    LEFT JOIN (
        SELECT 
            ccd.ClubID AS ClubID,

            AVG(
                CASE 
                    WHEN ccd.CoachPosition = 'head coach' THEN 3
                    WHEN ccd.CoachPosition = 'strategic coach' THEN 2
                    ELSE 1
                END * cod.CoachYearsOfExperience
            ) AS TeamCoachImpact

        FROM 
            ClubCoachDim AS ccd
            JOIN CoachDim AS cod ON ccd.CoachID = cod.CoachID

        WHERE
            ccd.CoachEndDate IS NULL

        GROUP BY 
            ccd.ClubID
    ) AS coachStats ON cld.ClubID = coachStats.ClubID

    WHERE 
        playerStats.AvgKDA IS NOT NULL;


-- SELECT 
--     pigd.ClubID AS ClubID,
--     cd.ClubName AS "Club",
--     AVG((prd.PRKills + prd.PRAssists) * 1.0 / NULLIF(prd.PRDeaths, 0)) AS "Avg. KDA"

--     RANK() OVER ( PARTITION BY pigd.ClubID ORDER BY AVG((prd.PRKills + prd.PRAssists) * 1.0 / NULLIF(prd.PRDeaths, 0)) DESC) AS rnk

-- FROM 
--     EventDim AS ed
--     LEFT JOIN DateDim AS dd ON ed.EventEndDateID = dd.DateID
--     LEFT JOIN GameFact AS gf ON ed.EventID = gf.EventID
--     LEFT JOIN PlayerInGameDim AS pigd ON gf.GameID = pigd.GameID
--     LEFT JOIN PersonalRecordDim AS prd ON pigd.PRID = prd.PRID
--     LEFT JOIN ClubDim AS cd on pigd.ClubID = cd.ClubID

-- WHERE dd.DateValue = (
--     SELECT 
--         MAX(d2.DateValue)
--     FROM 
--         EventDim AS e2
--         JOIN DateDim AS d2 ON e2.EventEndDateID = d2.DateID
-- )

-- GROUP BY 
--     pigd.ClubID, cd.ClubName
-- ORDER BY
--     "Avg. KDA"  DESC;


SELECT 
    cd.ClubName,
    pigd.PlayerID,
    p
    AVG((prd.PRKills + prd.PRAssists) * 1.0 / NULLIF(prd.PRDeaths, 0)) AS 'Avg. KDA',

    FROM 
        EventDim ed
        JOIN DateDim AS Add ON ed.EventEndDateID = dd.DateID
        JOIN GameFact AS gf ON ed.EventID = gf.EventID
        JOIN PlayerInGameDim AS pigd ON gf.GameID = pigd.GameID
        JOIN PersonalRecordDim AS prd ON pigd.PRID = prd.PRID
        JOIN ClubDim AS cd ON pigd.ClubID = cd.ClubID
        JOIN PlayerDim AS pd

WHERE 
    dd.DateValue = (
        SELECT MAX(d2.DateValue)
        FROM EventDim e2
        JOIN DateDim d2 ON e2.EventEndDateID = d2.DateID
    )

GROUP BY GROUPING SETS (
    (pigd.ClubID, cd.ClubName, pigd.PlayerID),  -- player level
    (pigd.ClubID, cd.ClubName)                  -- club level
);