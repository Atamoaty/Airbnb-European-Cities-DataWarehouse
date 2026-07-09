-- إنشاء الجدول
CREATE TABLE master_dataset (
    realSum FLOAT NOT NULL,
    room_type NVARCHAR(50) NOT NULL,
    room_shared BIT NOT NULL,
    room_private BIT NOT NULL,
    person_capacity INT NOT NULL,
    host_is_superhost BIT NOT NULL,
    multi BIT NOT NULL,
    biz BIT NOT NULL,
    cleanliness_rating FLOAT NOT NULL,
    guest_satisfaction_overall FLOAT NOT NULL,
    bedrooms INT NOT NULL,
    dist FLOAT NOT NULL,
    metro_dist FLOAT NOT NULL,
    attr_index FLOAT NOT NULL,
    attr_index_norm FLOAT NOT NULL,
    rest_index FLOAT NOT NULL,
    rest_index_norm FLOAT NOT NULL,
    lng FLOAT NOT NULL,
    lat FLOAT NOT NULL,
    City NVARCHAR(50) NOT NULL,
    Week_Type NVARCHAR(20) NOT NULL
);
GO

-- استيراد البيانات
BULK INSERT master_dataset
FROM 'E:\[I]nstant Training\Sprint 1\silver_layer\master_dataset.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0A',
    CODEPAGE = '65001',
    TABLOCK,
    MAXERRORS = 1000
);
GO

CREATE TABLE Dim_City(
    City_Key INT IDENTITY(1,1) PRIMARY KEY,
    City NVARCHAR(50),
    lat FLOAT,
    lng FLOAT
);
GO 

INSERT INTO Dim_City (City, lat, lng)
SELECT DISTINCT City, lat, lng
FROM master_dataset;

-----------------
CREATE TABLE Dim_Room(
    Room_Key INT IDENTITY(1,1) PRIMARY KEY,
    room_type NVARCHAR(50),
    room_shared BIT,
    room_private BIT,
    bedrooms INT,
    person_capacity INT
);

INSERT INTO Dim_Room
(room_type, room_shared, room_private, bedrooms, person_capacity)

SELECT DISTINCT
room_type,
room_shared,
room_private,
bedrooms,
person_capacity

FROM master_dataset;

-----------------
CREATE TABLE Dim_Host(
    Host_Key INT IDENTITY(1,1) PRIMARY KEY,
    host_is_superhost BIT,
    multi BIT,
    biz BIT
);

INSERT INTO Dim_Host (host_is_superhost, multi, biz)
SELECT DISTINCT
    host_is_superhost,
    multi,
    biz
FROM master_dataset;

------------------
CREATE TABLE Dim_Rating(
    Rating_Key INT IDENTITY(1,1) PRIMARY KEY,
    cleanliness_rating FLOAT,
    guest_satisfaction_overall FLOAT
);

INSERT INTO Dim_Rating (cleanliness_rating, guest_satisfaction_overall)
SELECT DISTINCT
    cleanliness_rating,
    guest_satisfaction_overall
FROM master_dataset;

------------------
CREATE TABLE Dim_Week(
    Week_Key INT IDENTITY(1,1) PRIMARY KEY,
    Week_Type NVARCHAR(20)
);

INSERT INTO Dim_Week (Week_Type)
SELECT DISTINCT
    Week_Type
FROM master_dataset;


---------------------
CREATE TABLE Fact_Airbnb (

    Fact_Key INT IDENTITY(1,1) PRIMARY KEY,

    City_Key INT NOT NULL,
    Room_Key INT NOT NULL,
    Host_Key INT NOT NULL,
    Rating_Key INT NOT NULL,
    Week_Key INT NOT NULL,

    realSum FLOAT,
    dist FLOAT,
    metro_dist FLOAT,
    attr_index FLOAT,
    attr_index_norm FLOAT,
    rest_index FLOAT,
    rest_index_norm FLOAT,

    FOREIGN KEY (City_Key) REFERENCES Dim_City(City_Key),
    FOREIGN KEY (Room_Key) REFERENCES Dim_Room(Room_Key),
    FOREIGN KEY (Host_Key) REFERENCES Dim_Host(Host_Key),
    FOREIGN KEY (Rating_Key) REFERENCES Dim_Rating(Rating_Key),
    FOREIGN KEY (Week_Key) REFERENCES Dim_Week(Week_Key)
);
-----
INSERT INTO Fact_Airbnb (

    City_Key,
    Room_Key,
    Host_Key,
    Rating_Key,
    Week_Key,

    realSum,
    dist,
    metro_dist,
    attr_index,
    attr_index_norm,
    rest_index,
    rest_index_norm

)

SELECT

    c.City_Key,
    r.Room_Key,
    h.Host_Key,
    rt.Rating_Key,
    w.Week_Key,

    m.realSum,
    m.dist,
    m.metro_dist,
    m.attr_index,
    m.attr_index_norm,
    m.rest_index,
    m.rest_index_norm

FROM master_dataset m

JOIN Dim_City c
ON m.City = c.City
AND m.lat = c.lat
AND m.lng = c.lng

JOIN Dim_Room r
ON m.room_type = r.room_type
AND m.room_shared = r.room_shared
AND m.room_private = r.room_private
AND m.bedrooms = r.bedrooms
AND m.person_capacity = r.person_capacity

JOIN Dim_Host h
ON m.host_is_superhost = h.host_is_superhost
AND m.multi = h.multi
AND m.biz = h.biz

JOIN Dim_Rating rt
ON m.cleanliness_rating = rt.cleanliness_rating
AND m.guest_satisfaction_overall = rt.guest_satisfaction_overall

JOIN Dim_Week w
ON m.Week_Type = w.Week_Type;

SELECT COUNT(*) AS City_Count FROM Dim_City;
SELECT COUNT(*) AS Room_Count FROM Dim_Room;
SELECT COUNT(*) AS Host_Count FROM Dim_Host;
SELECT COUNT(*) AS Rating_Count FROM Dim_Rating;
SELECT COUNT(*) AS Week_Count FROM Dim_Week;

SELECT COUNT(*) AS TotalRows
FROM Fact_Airbnb;

SELECT TOP 10
    f.Fact_Key,
    c.City,
    r.room_type,
    h.host_is_superhost,
    rt.cleanliness_rating,
    w.Week_Type,
    f.realSum
FROM Fact_Airbnb f
JOIN Dim_City c
    ON f.City_Key = c.City_Key
JOIN Dim_Room r
    ON f.Room_Key = r.Room_Key
JOIN Dim_Host h
    ON f.Host_Key = h.Host_Key
JOIN Dim_Rating rt
    ON f.Rating_Key = rt.Rating_Key
JOIN Dim_Week w
    ON f.Week_Key = w.Week_Key;