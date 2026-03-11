
-- Query 5: Which champion is featured the most in highlights in an average length match in the most recent event, and does this champion have a high pick rate in the competitve game rate as well as a high win rate, and what items are most commonly associated with this champion in highlights and in matches?


    -- This query identifies champions most featured in highlights, their pick and win rates, and associated items. Insights help improve game balance, maintain fair competitive play, allowing longer play time and high intensity and uncertainty in matches and increase player satisfaction and enhance player engagement.


SELECT
    ChampionName,
    COUNT(gf.HighlightID) AS "Champion in Highlight",
    COUNT(cd.ChampionID),
    COUNT(gf.GameID),
    ((COUNT(cd.ChampionID)/COUNT(gf.GameID) * 100)) AS "Pick Rate"
FROM
    GameFact gf
    JOIN PlayerInGameDim pigd ON gf.GameID = pigd.GameID
    JOIN ChampionDim cd ON pigd.ChampionID = cd.ChampionID
    JOIN HighlightDim hd ON gf.HighlightID = hd.HighlightID
GROUP BY
    cd.ChampionName;