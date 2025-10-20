CREATE TABLE Customer (
    cid INT PRIMARY KEY,
    subscription VARCHAR(20),
    city VARCHAR(50),
    timeOfSubs DATE,
    name VARCHAR(50),
    goldCustomer BOOLEAN
);

CREATE TABLE "View" (
    viewID INT PRIMARY KEY,
    custID INT,
    seriesID VARCHAR(50),
    season INT,
    episode INT,
    startingTime VARCHAR(10),
    endingTime VARCHAR(10),
    FOREIGN KEY (custID) REFERENCES Customer(cid)
);
