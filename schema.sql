



/* THIS IS NOT TO BE RAN! THIS IS THE CODE TO CREATE THE SCHEMA OF THE DATA WAREHOUSE. IT IS PROVIDED FOR REFERENCE PURPOSES ONLY. */






-- =========================
-- DIMENSION TABLES
-- =========================

CREATE TABLE DateDim (
    DateID INT PRIMARY KEY,
    DateValue DATE,
    DateDay INT,
    DateMonth INT,
    DateYear INT
);

CREATE TABLE TimeDim (
    TimeID INT PRIMARY KEY,
    TimeValue TIME,
    TimeHour INT,
    TimeMinute INT,
    TimeSecond INT
);

CREATE TABLE LocationDim (
    LocationID INT PRIMARY KEY,
    LocationCity VARCHAR(100),
    LocationLatitude DECIMAL(9,6),
    LocationLongitude DECIMAL(9,6),
    Country VARCHAR(100)
);

CREATE TABLE StadiumDim (
    StadiumID INT PRIMARY KEY,
    StadiumLocationID INT,
    StadiumName VARCHAR(50),
    StadiumCapacity INT,
    StadiumOwner VARCHAR(100),
    FOREIGN KEY (StadiumLocationID) REFERENCES LocationDim(LocationID)
);

CREATE TABLE ClubDim (
    ClubID INT PRIMARY KEY,
    ClubLocation INT,
    ClubName VARCHAR(50),
    ClubEstDate DATE,
    FOREIGN KEY (ClubLocation) REFERENCES LocationDim(LocationID)
);

CREATE TABLE PlayerDim (
    PlayerID INT PRIMARY KEY,
    PlayerOriginID INT,
    PlayerDoB DATE,
    PlayerRealName VARCHAR(50),
    PlayerGender VARCHAR(20),
    PlayerFirstAppearance DATE,
    PlayerGameName VARCHAR(50),
    FOREIGN KEY (PlayerOriginID) REFERENCES LocationDim(LocationID)
);

CREATE TABLE CoachDim (
    CoachID INT PRIMARY KEY,
    CoachName VARCHAR(95),
    CoachYearsOfExperience SMALLINT,
    CoachIsExPlayer BOOLEAN,
    CoachHigherAwardID INT
);

CREATE TABLE RefereeDim (
    RefereeID INT PRIMARY KEY,
    RefereeOriginID INT,
    RefereeName VARCHAR(50),
    RefereeDoB DATE,
    RefereeYearsOfExperience INT,
    FOREIGN KEY (RefereeOriginID) REFERENCES LocationDim(LocationID)
);

CREATE TABLE ChampionDim (
    ChampionID INT PRIMARY KEY,
    ChampionName VARCHAR(55),
    ChampionType VARCHAR(75),
    ChampionReleaseDate DATE
);

CREATE TABLE ChampionItemDim (
    ChampionItemID INT PRIMARY KEY,
    ChampionItemName VARCHAR(55),
    ChampionItem1Perk VARCHAR(75),
    ChampionItem2Perk VARCHAR(75),
    ChampionItemPrice INT
);

CREATE TABLE ProviderDim (
    ProviderID INT PRIMARY KEY,
    ProviderLocation INT,
    ProviderName VARCHAR(50),
    FOREIGN KEY (ProviderLocation) REFERENCES LocationDim(LocationID)
);

CREATE TABLE MerchandiseDim (
    MerchandiseID INT PRIMARY KEY,
    MerchandiseProviderID INT,
    MerchandiseType VARCHAR(20),
    FOREIGN KEY (MerchandiseProviderID) REFERENCES ProviderDim(ProviderID)
);

CREATE TABLE TicketDim (
    TicketID INT PRIMARY KEY,
    TicketEvent VARCHAR(20),
    TicketType VARCHAR(10)
);

CREATE TABLE GameDim (
    GameID INT PRIMARY KEY,
    GameStage VARCHAR(20)
);

CREATE TABLE EventDim (
    EventID INT PRIMARY KEY,
    EventName VARCHAR(50),
    EventYear VARCHAR(4),
    EventStartDateID INT,
    EventEndDateID INT,
    FOREIGN KEY (EventStartDateID) REFERENCES DateDim(DateID),
    FOREIGN KEY (EventEndDateID) REFERENCES DateDim(DateID)
);

CREATE TABLE MarketeerDim (
    MarketeerID INT PRIMARY KEY,
    MarketeerName VARCHAR(50)
);

CREATE TABLE PromotionDim (
    PromotionID INT PRIMARY KEY,
    MarketeerID INT,
    PromotionEventID INT,
    PromotionType VARCHAR(30),
    PromotionDuration INT,
    FOREIGN KEY (MarketeerID) REFERENCES MarketeerDim(MarketeerID),
    FOREIGN KEY (PromotionEventID) REFERENCES EventDim(EventID)
);

CREATE TABLE PauseDim (
    PauseID INT PRIMARY KEY,
    PauseReason VARCHAR(50),
    PauseType VARCHAR(50)
);

CREATE TABLE HighlightDim (
    HighlightID INT PRIMARY KEY,
    HighlightType VARCHAR(30)
);

CREATE TABLE AwardDim (
    AwardID INT PRIMARY KEY,
    AwardEventID INT,
    AwardValueInPND SMALLINT,
    FOREIGN KEY (AwardEventID) REFERENCES EventDim(EventID)
);

CREATE TABLE RefundDim (
    RefundID INT PRIMARY KEY,
    RefundType VARCHAR(30),
    RefundProcessingTime VARCHAR(25)
);

CREATE TABLE PersonalRecordDim (
    PRID INT PRIMARY KEY,
    PRKills INT,
    PRAssists INT,
    PRDeaths INT
);

CREATE TABLE PlayerInGameDim (
    PlayerInGameID INT PRIMARY KEY,
    PRID INT,
    PlayerID INT,
    ChampionID INT,
    GameID INT,
    ClubID INT,
    PlayerPositionInGame VARCHAR(20),
    FOREIGN KEY (PRID) REFERENCES PersonalRecordDim(PRID),
    FOREIGN KEY (PlayerID) REFERENCES PlayerDim(PlayerID),
    FOREIGN KEY (ChampionID) REFERENCES ChampionDim(ChampionID),
    FOREIGN KEY (GameID) REFERENCES GameDim(GameID),
    FOREIGN KEY (ClubID) REFERENCES ClubDim(ClubID)
);

CREATE TABLE ChampionInGameSpecDim (
    ChampionInGameSpecID INT PRIMARY KEY,
    ChampionItemID INT,
    PlayerInGameID INT,
    FOREIGN KEY (ChampionItemID) REFERENCES ChampionItemDim(ChampionItemID),
    FOREIGN KEY (PlayerInGameID) REFERENCES PlayerInGameDim(PlayerInGameID)
);

CREATE TABLE ClubCoachDim (
    ClubCoachID INT PRIMARY KEY,
    CoachID INT,
    ClubID INT,
    CoachPosition VARCHAR(30),
    CoachStartDate DATE,
    CoachEndDate DATE,
    FOREIGN KEY (CoachID) REFERENCES CoachDim(CoachID),
    FOREIGN KEY (ClubID) REFERENCES ClubDim(ClubID)
);

-- =========================
-- FACT TABLES
-- =========================

CREATE TABLE GameFact (
    EventID INT,
    StadiumID INT,
    RefereeID INT,
    GameID INT,
    TimeID INT,
    DateID INT,
    PauseID INT,
    HighlightID INT,
    GameDuration INT,
    GameNumberOfPause INT,
    GameInterruption INT,
    GameMinuteOfPause INT,
    GameDurationOfPause INT,
    GameResult VARCHAR(15),
    PRIMARY KEY (EventID, StadiumID, RefereeID, GameID, TimeID, DateID),
    FOREIGN KEY (EventID) REFERENCES EventDim(EventID),
    FOREIGN KEY (StadiumID) REFERENCES StadiumDim(StadiumID),
    FOREIGN KEY (RefereeID) REFERENCES RefereeDim(RefereeID),
    FOREIGN KEY (GameID) REFERENCES GameDim(GameID),
    FOREIGN KEY (TimeID) REFERENCES TimeDim(TimeID),
    FOREIGN KEY (DateID) REFERENCES DateDim(DateID),
    FOREIGN KEY (PauseID) REFERENCES PauseDim(PauseID),
    FOREIGN KEY (HighlightID) REFERENCES HighlightDim(HighlightID)
);

CREATE TABLE EventFact (
    EventFactID INT PRIMARY KEY,
    TicketID INT,
    EventID INT,
    MerchandiseID INT,
    PromotionID INT,
    SpectatorsNumber INT,
    VIPSpectatorsNumber INT,
    MerchandiseStocked INT,
    MerchandiseSold INT,
    MerchandiseSoldPND INT,
    MerchandiseStockedPND INT,
    TicketsSold INT,
    TicketsSoldPND INT,
    PromotionCost DECIMAL(10,2),
    PromotionRevenue DECIMAL(10,2),
    PromotionDuration INT,
    FOREIGN KEY (TicketID) REFERENCES TicketDim(TicketID),
    FOREIGN KEY (EventID) REFERENCES EventDim(EventID),
    FOREIGN KEY (MerchandiseID) REFERENCES MerchandiseDim(MerchandiseID),
    FOREIGN KEY (PromotionID) REFERENCES PromotionDim(PromotionID)
);

CREATE TABLE RefundFact (
    RefundFactID INT PRIMARY KEY,
    DateID INT,
    TicketID INT,
    MerchandiseID INT,
    RefundID INT,
    TicketsRefunded INT,
    TicketsRefundedPND INT,
    MerchandiseRefunded INT,
    MerchandiseRefundedPND INT,
    OnlineMerchandiseRefunded INT,
    OnlineMerchandiseRefundedPND INT,
    FOREIGN KEY (DateID) REFERENCES DateDim(DateID),
    FOREIGN KEY (TicketID) REFERENCES TicketDim(TicketID),
    FOREIGN KEY (MerchandiseID) REFERENCES MerchandiseDim(MerchandiseID),
    FOREIGN KEY (RefundID) REFERENCES RefundDim(RefundID)
);

CREATE TABLE OnlineSalesFact (
    DateID INT,
    MerchandiseID INT,
    MerchandiseSold INT,
    MerchandiseStocked INT,
    MerchandiseSoldPND INT,
    MerchandiseStockedPND INT,
    PRIMARY KEY (DateID, MerchandiseID),
    FOREIGN KEY (DateID) REFERENCES DateDim(DateID),
    FOREIGN KEY (MerchandiseID) REFERENCES MerchandiseDim(MerchandiseID)
);