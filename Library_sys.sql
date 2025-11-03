CREATE DATABASE library_db;
USE library_db;
-- Members Table
CREATE TABLE Members (
    MemberID INT IDENTITY(1,1) PRIMARY KEY,
    Name VARCHAR(50) NOT NULL,
    Email VARCHAR(100) UNIQUE NOT NULL,
    Phone VARCHAR(20),
    Address VARCHAR(255),
    MembershipType VARCHAR(20) DEFAULT 'Standard',
    JoinDate DATE NOT NULL,
    ExpiryDate DATE,
    Status VARCHAR(20) DEFAULT 'Active',
    CHECK (Status IN ('Active', 'Expired', 'Suspended'))
	);
	-- Publishers Table
CREATE TABLE Publishers (
    PublisherID INT IDENTITY PRIMARY KEY,
    Name VARCHAR(50) NOT NULL,
    Country VARCHAR(50),
    ContactEmail VARCHAR(100),
    EstablishedYear INT
);

--Author table 
CREATE TABLE Authors(
   AuthorID INT IDENTITY PRIMARY KEY ,
   Name VARCHAR(50) NOT NULL ,
   Biography TEXT ,
   BirthYear INT ,
   Nationality VARCHAR(50)
   );
  --Categories Table 
  CREATE TABLE Categories (
  CategoryID INT IDENTITY PRIMARY KEY,
  CategoryName VARCHAR (50) NOT NULL,
  Description TEXT 
  );

  --Branches Table 
  CREATE TABLE Branches (
    BranchID INT IDENTITY PRIMARY KEY,
    BranchName VARCHAR(50) NOT NULL,
    Address VARCHAR(255),
    Phone VARCHAR(20),
    ManagerName VARCHAR(100),
    OpeningDate DATE
);
-- Books Table
CREATE TABLE Books (
    BookID INT IDENTITY PRIMARY KEY,
    ISBN VARCHAR(20) UNIQUE,
    Title VARCHAR(255) NOT NULL,
    Edition VARCHAR(50),
    Publication_Year INT,
    Total_Copies INT CHECK (Total_Copies >= 0),
    Available_Copies INT CHECK (Available_Copies >= 0),
    Shelf_Location VARCHAR(50),
    Book_Condition VARCHAR(20) DEFAULT 'Good',
    PublisherID INT,
    FOREIGN KEY (PublisherID) REFERENCES Publishers(PublisherID)
        ON DELETE SET NULL
        ON UPDATE CASCADE,
		 --  Table-level CHECK constraint
    CHECK (Available_Copies <= Total_Copies),
    CHECK (Book_Condition IN ('New', 'Good', 'Fair', 'Damaged'))

		);
-- BookAuthors (junction)
    CREATE TABLE BookAuthors (
     BookID INT NOT NULL,
     AuthorID INT NOT NULL,
     PRIMARY KEY (BookID, AuthorID),
    FOREIGN KEY (BookID) REFERENCES Books(BookID)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (AuthorID) REFERENCES Authors(AuthorID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);
-- BookCategories (junction)
CREATE TABLE BookCategories (
    BookID INT NOT NULL,
    CategoryID INT NOT NULL,
    PRIMARY KEY (BookID, CategoryID),
    FOREIGN KEY (BookID) REFERENCES Books(BookID)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);
-- Borrowing Table
CREATE TABLE Borrowing (
    BorrowID INT IDENTITY(1,1) PRIMARY KEY,
    MemberID INT NOT NULL,
    BookID INT NOT NULL,
    BranchID INT NOT NULL,
    BorrowDate DATE NOT NULL,
    DueDate DATE,
    ReturnDate DATE,
    Status VARCHAR(20) DEFAULT 'Borrowed',CHECK (Status IN ('Borrowed','Returned','Overdue')),
    FOREIGN KEY (MemberID) REFERENCES Members(MemberID)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (BookID) REFERENCES Books(BookID)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (BranchID) REFERENCES Branches(BranchID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);
-- Fines Table
CREATE TABLE Fines (
    FineID INT IDENTITY(1,1) PRIMARY KEY,
    BorrowID INT NOT NULL,
    FineAmount DECIMAL(8,2) DEFAULT 0.00,
    PaidAmount DECIMAL(8,2) DEFAULT 0.00,
    PaymentDate DATE,
    Status VARCHAR(20) DEFAULT 'Pending', CHECK (Status IN('Pending','Paid','Waived')),
    FOREIGN KEY (BorrowID) REFERENCES Borrowing(BorrowID)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CHECK (FineAmount >= PaidAmount)
);
-- Reservations Table
CREATE TABLE Reservations (
    ReservationID INT IDENTITY(1,1) PRIMARY KEY,
    MemberID INT NOT NULL,
    BookID INT NOT NULL,
    ReservationDate DATE NOT NULL,
    ExpiryDate DATE,
    Status VARCHAR(20) DEFAULT 'Active' CHECK (Status IN ('Active','Fulfilled','Expired')),
    FOREIGN KEY (MemberID) REFERENCES Members(MemberID)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (BookID) REFERENCES Books(BookID)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);
-- Create INDEXES ON FOREIGN KEYS
CREATE INDEX idx_books_publisher  ON Books(PublisherID);
CREATE INDEX idx_borrowing_member ON Borrowing(MemberID);
CREATE INDEX idx_borrowing_book ON Borrowing(BookID);
CREATE INDEX idx_borrowing_branch ON Borrowing(BranchID);
CREATE INDEX idx_Fines_Borrowing ON Fines(BorrowID);
CREATE INDEX idx_reservations_member ON Reservations(MemberID);
CREATE INDEX idx_reservations_book   ON Reservations(BookID);
--  INDEXES ON SEARCH FIELDS
CREATE INDEX idx_books_title   ON Books(Title);
CREATE INDEX idx_members_name  ON Members(Name);
--  INDEXES ON DATE FIELDS USED IN QUERIES
CREATE INDEX idx_borrow_date       ON Borrowing(BorrowDate);
CREATE INDEX idx_reservation_date  ON Reservations(ReservationDate);
CREATE INDEX idx_payment_date      ON Fines(PaymentDate);
--  ADD LAST_LOGIN TO MEMBERS
ALTER TABLE Members 
ADD last_login DATETIME NULL;

--ADD rating (1-5) to Books 
ALTER TABLE BOOKS 
ADD rating INT NULL 
CHECK(rating BETWEEN 1 AND 5);
--Populate Tables with Sample Data
INSERT INTO Members (Name, Email, Phone, Address, MembershipType, JoinDate, ExpiryDate, Status, last_login)
VALUES
('Maha', 'maha@example.com', '912345678', 'Muscat, Oman', 'Standard', '2025-01-01', '2026-01-01', 'Active', '2025-10-01 10:00'),
('Hanin', 'hanin@example.com', '912345679', 'Muscat, Oman', 'Premium', '2024-03-15', '2025-03-15', 'Active', '2025-09-20 09:30'),
('Noor', 'noor@example.com', '912345680', 'Salalah, Oman', 'Standard', '2023-05-10', '2024-05-10', 'Expired', '2024-12-01 12:00'),
('Lian', 'lian@example.com', '912345681', 'Sohar, Oman', 'Premium', '2025-06-01', '2026-06-01', 'Active', '2025-10-15 15:45'),
('Joud', 'joud@example.com', '912345682', 'Nizwa, Oman', 'Standard', '2022-08-12', '2023-08-12', 'Expired', '2023-09-10 08:20'),
('Adam', 'adam@example.com', '912345683', 'Muscat, Oman', 'Premium', '2024-07-20', '2025-07-20', 'Active', '2025-09-25 11:10'),
('Sara', 'sara@example.com', '912345684', 'Salalah, Oman', 'Standard', '2025-02-18', '2026-02-18', 'Active', '2025-10-10 16:00'),
('Fahd', 'fahd@example.com', '912345685', 'Sohar, Oman', 'Premium', '2023-09-01', '2024-09-01', 'Expired', '2024-01-05 09:00'),
('Lama', 'lama@example.com', '912345686', 'Nizwa, Oman', 'Standard', '2025-01-05', '2026-01-05', 'Active', '2025-10-20 14:30'),
('Rayan', 'rayan@example.com', '912345687', 'Muscat, Oman', 'Premium', '2024-12-12', '2025-12-12', 'Active', '2025-09-15 13:45'),
('Zaid', 'zaid@example.com', '912345688', 'Salalah, Oman', 'Standard', '2025-03-03', '2026-03-03', 'Active', '2025-10-05 10:30'),
('Maysa', 'maysa@example.com', '912345689', 'Sohar, Oman', 'Premium', '2023-10-10', '2024-10-10', 'Expired', '2024-02-12 12:15'),
('Tala', 'tala@example.com', '912345690', 'Nizwa, Oman', 'Standard', '2025-04-04', '2026-04-04', 'Active', '2025-09-30 09:50'),
('Karim', 'karim@example.com', '912345691', 'Muscat, Oman', 'Premium', '2024-09-09', '2025-09-09', 'Active', '2025-10-18 15:00'),
('Dana', 'dana@example.com', '912345692', 'Salalah, Oman', 'Standard', '2023-11-11', '2024-11-11', 'Expired', '2024-03-05 11:25'),
('Liam', 'liam@example.com', '912345693', 'Sohar, Oman', 'Premium', '2024-08-08', '2025-08-08', 'Active', '2025-09-28 14:10'),
('Nourin', 'nourin@example.com', '912345694', 'Nizwa, Oman', 'Standard', '2025-05-05', '2026-05-05', 'Active', '2025-10-12 10:50'),
('Jana', 'jana@example.com', '912345695', 'Muscat, Oman', 'Premium', '2024-06-06', '2025-06-06', 'Active', '2025-09-22 16:30'),
('Lina', 'lina@example.com', '912345696', 'Salalah, Oman', 'Standard', '2025-07-07', '2026-07-07', 'Active', '2025-10-25 09:40'),
('Rami', 'rami@example.com', '912345697', 'Sohar, Oman', 'Premium', '2023-12-12', '2024-12-12', 'Expired', '2024-01-20 08:55');
INSERT INTO Branches (BranchName, Address, Phone, ManagerName, OpeningDate) 
VALUES
('Central Library', 'Muscat, Oman', '912345600', 'Marwan Said', '2000-01-01'),
('East Branch', 'East City, Oman', '912345601', 'Laila Hassan', '2005-05-15'),
('West Branch', 'West City, Oman', '912345602', 'Salman Mahmoud', '2010-09-10'),
('North Branch', 'North City, Oman', '912345603', 'Noor Al-Huda', '2012-03-25'),
('South Branch', 'South City, Oman', '912345604', 'Hassan Al-Balushi', '2015-07-30');

INSERT INTO Publishers (Name, Country, ContactEmail, EstablishedYear) VALUES
('Sunrise Publishing', 'Oman', 'contact@sunrise.om', 1990),
('Oman Books', 'Oman', 'info@omanbooks.om', 1985),
('Modern Press', 'Oman', 'hello@modernpress.om', 2000),
('Al-Bayan Publishing', 'Oman', 'contact@albayan.om', 1995),
('Dawn Library', 'Oman', 'info@dawnlibrary.om', 2010);

INSERT INTO Authors (Name, Biography, BirthYear, Nationality) VALUES
('Ahmed Al-Rawi', 'Omani novelist and writer', 1975, 'Omani'),
('Laila Said', 'Children book author', 1980, 'USA'),
('Saeed Al-Manai', 'Historical novelist', 1965, 'USA'),
('Mariam Al-Alawi', 'Science fiction author', 1990, 'UK'),
('Khalid Al-Balushi', 'Poet and writer', 1972, 'Omani'),
('Huda Al-Farsi', 'Literature expert', 1985, 'Omani'),
('Omar Al-Kindi', 'Non-fiction author', 1970, 'Omani'),
('Rana Al-Harthy', 'Romance novelist', 1988, 'Omani'),
('Nasser Al-Maawali', 'Children literature', 1982, 'Omani'),
('Fatima Al-Shukri', 'Biographer and historian', 1978, 'Omani');
INSERT INTO Categories (CategoryName, Description) VALUES
('Fiction', 'Fictional stories and novels'),
('History', 'Historical books and events'),
('Children', 'Books for children'),
('Poetry', 'Collections of poems'),
('Science', 'Scientific books and studies'),
('Romance', 'Love and romance novels'),
('Biography', 'Life stories of famous people'),
('Fantasy', 'Fantasy novels and magical stories');
INSERT INTO Books (ISBN, Title, Edition, Publication_Year, Total_Copies, Available_Copies, Shelf_Location, Book_Condition, PublisherID, rating)
VALUES
('978-9958-01-001-1', 'Journey into the Unknown', '1st', 2018, 5, 3, 'A1', 'Good', 1, 5),
('978-9958-01-002-2', 'Omani Tales', '2nd', 2020, 3, 2, 'B2', 'New', 2, 4),
('978-9958-01-003-3', 'Secrets of History', '1st', 2015, 4, 1, 'C3', 'Fair', 3, 4),
('978-9958-01-004-4', 'Children Stories', '1st', 2019, 6, 5, 'D4', 'Good', 4, 5),
('978-9958-01-005-5', 'Omani Poetry', '3rd', 2017, 2, 0, 'E5', 'Good', 5, 3),
('978-9958-01-006-6', 'Science Wonders', '1st', 2018, 5, 5, 'A2', 'New', 1, 5),
('978-9958-01-007-7', 'Romantic Nights', '1st', 2021, 3, 1, 'B3', 'Good', 2, 4),
('978-9958-01-008-8', 'Life of Leaders', '2nd', 2016, 4, 2, 'C4', 'Fair', 3, 4),
('978-9958-01-009-9', 'Fantasy World', '1st', 2020, 6, 6, 'D5', 'New', 4, 5),
('978-9958-01-010-10', 'Historical Heroes', '1st', 2014, 2, 1, 'E1', 'Good', 5, 4),
('978-9958-01-011-11', 'Book 11', '1st', 2019, 3, 2, 'A3', 'Good', 1, 3),
('978-9958-01-012-12', 'Book 12', '2nd', 2018, 4, 1, 'B4', 'Fair', 2, 4),
('978-9958-01-013-13', 'Book 13', '1st', 2020, 5, 3, 'C5', 'Good', 3, 5),
('978-9958-01-014-14', 'Book 14', '1st', 2021, 2, 2, 'D1', 'New', 4, 5),
('978-9958-01-015-15', 'Book 15', '1st', 2017, 3, 0, 'E2', 'Fair', 5, 3),
('978-9958-01-016-16', 'Book 16', '2nd', 2016, 4, 2, 'A4', 'Good', 1, 4),
('978-9958-01-017-17', 'Book 17', '1st', 2018, 5, 3, 'B5', 'New', 2, 5),
('978-9958-01-018-18', 'Book 18', '1st', 2019, 6, 5, 'C1', 'Good', 3, 4),
('978-9958-01-019-19', 'Book 19', '2nd', 2015, 3, 0, 'D2', 'Fair', 4, 3),
('978-9958-01-020-20', 'Book 20', '1st', 2017, 4, 2, 'E3', 'Good', 5, 4),
('978-9958-01-021-21', 'Book 21', '1st', 2018, 2, 1, 'A5', 'New', 1, 5),
('978-9958-01-022-22', 'Book 22', '1st', 2020, 5, 4, 'B1', 'Good', 2, 4),
('978-9958-01-023-23', 'Book 23', '2nd', 2016, 3, 2, 'C2', 'Fair', 3, 3),
('978-9958-01-024-24', 'Book 24', '1st', 2019, 4, 4, 'D3', 'Good', 4, 5),
('978-9958-01-025-25', 'Book 25', '1st', 2015, 2, 0, 'E4', 'Fair', 5, 3),
('978-9958-01-026-26', 'Book 26', '1st', 2017, 3, 2, 'A1', 'Good', 1, 4),
('978-9958-01-027-27', 'Book 27', '1st', 2018, 4, 3, 'B2', 'New', 2, 5),
('978-9958-01-028-28', 'Book 28', '2nd', 2019, 5, 5, 'C3', 'Good', 3, 4),
('978-9958-01-029-29', 'Book 29', '1st', 2020, 3, 0, 'D4', 'Fair', 4, 3),
('978-9958-01-030-30', 'Book 30', '1st', 2016, 4, 2, 'E5', 'Good', 5, 5);
INSERT INTO BookAuthors (BookID, AuthorID) VALUES
(1, 1), (2, 2), (3, 3), (4, 4), (5, 5),
(1, 6), (2, 7), (6, 1), (7, 2), (8, 3), (9, 4),
(10, 5),(11, 6), (12, 7), (13, 8), (14, 9), (15, 10),
(16, 1), (17, 2), (18, 3), (19, 4), (20, 5),
(21, 6), (22, 7), (23, 8), (24, 9), (25, 10),
(26, 1), (27, 2), (28, 3), (29, 4), (30, 5);
INSERT INTO BookCategories (BookID, CategoryID) VALUES
(1, 8), (2, 1), (3, 2), (4, 3), (5, 4),
(6, 5), (7, 6), (8, 7), (9, 8), (10, 2),
(11, 1), (12, 3), (13, 4), (14, 5), (15, 6),
(16, 7), (17, 8), (18, 1), (19, 2), (20, 3),
(21, 4), (22, 5), (23, 6), (24, 7), (25, 8),
(26, 1), (27, 2), (28, 3), (29, 4), (30, 5);
INSERT INTO Borrowing (MemberID, BookID, BranchID, BorrowDate, DueDate, ReturnDate, Status) VALUES
(1,1,1,'2025-10-01','2025-10-15',NULL,'Borrowed'),
(2,2,2,'2025-09-01','2025-09-15','2025-09-14','Returned'),
(3,3,3,'2025-08-01','2025-08-15',NULL,'Overdue'),
(4,4,4,'2025-09-05','2025-09-20','2025-09-18','Returned'),
(5,5,5,'2025-09-10','2025-09-25',NULL,'Borrowed'),
(6,6,1,'2025-09-12','2025-09-27',NULL,'Borrowed'),
(7,7,2,'2025-09-15','2025-09-30','2025-09-28','Returned'),
(8,8,3,'2025-09-18','2025-10-03',NULL,'Borrowed'),
(9,9,4,'2025-09-20','2025-10-05','2025-10-04','Returned'),
(10,10,5,'2025-09-22','2025-10-07',NULL,'Overdue'),
(11,11,1,'2025-09-25','2025-10-10','2025-10-09','Returned'),
(12,12,2,'2025-09-28','2025-10-13',NULL,'Overdue'),
(13,13,3,'2025-09-30','2025-10-15','2025-10-14','Returned'),
(14,14,4,'2025-10-02','2025-10-17',NULL,'Borrowed'),
(15,15,5,'2025-10-04','2025-10-19',NULL,'Borrowed'),
(16,16,1,'2025-10-05','2025-10-20','2025-10-18','Returned'),
(17,17,2,'2025-10-06','2025-10-21',NULL,'Overdue'),
(18,18,3,'2025-10-07','2025-10-22',NULL,'Borrowed'),
(19,19,4,'2025-10-08','2025-10-23','2025-10-22','Returned'),
(20,20,5,'2025-10-09','2025-10-24',NULL,'Borrowed'),
(1,21,1,'2025-10-10','2025-10-25',NULL,'Borrowed'),
(2,22,2,'2025-10-11','2025-10-26','2025-10-24','Returned'),
(3,23,3,'2025-10-12','2025-10-27',NULL,'Overdue'),
(4,24,4,'2025-10-13','2025-10-28','2025-10-27','Returned'),
(5,25,5,'2025-10-14','2025-10-29',NULL,'Borrowed');
INSERT INTO Fines (BorrowID, FineAmount, PaidAmount, PaymentDate, Status) VALUES
(3,10.00,0.00,NULL,'Pending'),
(10,5.00,5.00,'2025-10-06','Paid'),
(1,2.00,0.00,NULL,'Pending'),
(5,3.00,3.00,'2025-10-20','Paid'),
(6,1.50,0.00,NULL,'Pending'),
(8,4.00,4.00,'2025-10-25','Paid'),
(9,6.00,0.00,NULL,'Pending'),
(2,0.00,0.00,'2025-09-14','Paid');
INSERT INTO Reservations (MemberID, BookID, ReservationDate, ExpiryDate, Status) VALUES
(1,4,'2025-10-01','2025-10-10','Expired'),
(2,5,'2025-09-20','2025-09-30','Active'),
(3,6,'2025-09-15','2025-09-25','Fulfilled'),
(4,7,'2025-09-18','2025-09-28','Active'),
(5,8,'2025-09-20','2025-09-30','Expired');
--Update memberShip 
UPDATE Members
SET MembershipType = 'Premium'
WHERE Name = 'Maha';
--Mark books as returned and update available copies
-- Example: Member returned BookID 1
UPDATE Borrowing 
SET Status ='Returned',ReturnDate = GETDATE()
WHERE BorrowID = 1;
-- update available copies

UPDATE Books 
SET Available_Copies=Available_Copies+1
WHERE BookID=1;

--Update fine status to “Paid” and set payment date
UPDATE Fines
SET Status ='Paid', PaymentDate=GETDATE(),PaidAmount=FineAmount
WHERE FineID=1;
--DELETE
DELETE FROM Reservations
WHERE Status = 'Expired';

DELETE FROM Members
WHERE MemberID = 1;
--Find the current constraint name
EXEC sp_fkeys 'Borrowing';
ALTER TABLE Borrowing
DROP CONSTRAINT FK_Borrowing_Members;
--Add a new one with restriction:
ALTER TABLE Borrowing
ADD CONSTRAINT FK_Borrowing_Members
FOREIGN KEY (MemberID)
REFERENCES Members(MemberID)
ON DELETE NO ACTION
ON UPDATE CASCADE;
--TEST DELETE AGAIN 
DELETE FROM Members WHERE MemberID = 2;
--List all books published after 2020
SELECT * 
FROM Books
WHERE Publication_Year > 2020;
--Find all members whose membership expires in the next 30 days
SELECT *
FROM Members
WHERE ExpiryDate BETWEEN GETDATE() AND DATEADD(DAY,30,GETDATE());
--Show all overdue borrowings
SELECT * 
FROM Borrowing
WHERE ReturnDate IS NULL
  AND DueDate < GETDATE();
  -- List books that have never been borrowed 
  --Give every book for which there isn’t a matching row in Borrowing
  SELECT *
  FROM Books b
  WHERE NOT EXISTS (
  SELECT 1
  FROM Borrowing br 
  WHERE br.BookID=b.BookID
  );
  --Find members with pending fines greater than $10
  SELECT m.* ,f.FineAmount
 FROM Members m
JOIN Borrowing br ON m.MemberID = br.MemberID
JOIN Fines f ON br.BorrowID = f.BorrowID
WHERE f.Status = 'Pending' 
  AND f.FineAmount > 10;
  --Show all books in 'Fiction' category 
  SELECT b.*
  FROM Books b
  JOIN BookCategories bc ON b.BookID=bc.BookID
  JOIN Categories c ON bc.CategoryID=c.CategoryID
  WHERE c.CategoryName='Fiction'

  --Display books with less than 2 available copies
  SELECT *
  FROM Books b
  WHERE b.Available_Copies <2 ;
  --List all authors from 'USA' or 'UK' 
  SELECT *
  FROM Authors a
  WHERE a.Nationality='USA' OR a.Nationality='UK';
  --Find books published by 'Penguin Random House'
  SELECT b.*
  FROM Books b 
  JOIN Publishers p ON b.PublisherID=p.PublisherID
  WHERE p.Name='Penguin Random House';
  --TRY TO FIND EXISTS BOOK 
   SELECT b.*
  FROM Books b 
  JOIN Publishers p ON b.PublisherID=p.PublisherID
  WHERE p.Name='Oman Books';
  --Show borrowings from last month using BETWEEN
  SELECT *
  FROM Borrowing
  WHERE BorrowDate BETWEEN DATEADD(MONTH,-1,GETDATE()) AND GETDATE();
  --List all borrowed books with member names and book titles
  SELECT 
    b.BookID,
    b.Title AS BookTitle,
    m.Name AS MemberName
FROM Borrowing br
INNER JOIN Members m ON br.MemberID = m.MemberID
INNER JOIN Books b ON br.BookID = b.BookID
WHERE br.Status='Borrowed';
--Show all books with their author
SELECT 
    b.Title AS BookTitle,
    a.Name AS AuthorName
FROM Books b
INNER JOIN BookAuthors ba ON b.BookID = ba.BookID
INNER JOIN Authors a ON ba.AuthorID = a.AuthorID;
--Display current borrowings with branch information
SELECT 
    m.Name AS MemberName,
    b.Title AS BookTitle,
    brn.BranchName AS Branch
FROM Borrowing br
INNER JOIN Members m ON br.MemberID = m.MemberID
INNER JOIN Books b ON br.BookID = b.BookID
INNER JOIN Branches brn ON br.BranchID = brn.BranchID
WHERE br.Status = 'Borrowed';
--LEFT JOIN List ALL books and show if they’re currently borrowed
SELECT 
    b.BookID,
    b.Title,
    br.Status AS BorrowStatus
FROM Books b
LEFT JOIN Borrowing br ON b.BookID = br.BookID 
    AND br.Status = 'Borrowed';
	--Show ALL members and their active borrowings
	SELECT 
    m.MemberID,
    m.Name AS MemberName,
    br.BookID,
    br.Status
FROM Members m
LEFT JOIN Borrowing br 
    ON m.MemberID = br.MemberID 
    AND br.Status = 'Borrowed';
	-- Show all categories and count of books
	SELECT 
    c.CategoryName,
    COUNT(bc.BookID) AS BookCount
FROM Categories c
LEFT JOIN BookCategories bc ON c.CategoryID = bc.CategoryID
GROUP BY c.CategoryName;

--Count Total number of borrowings per member
SELECT 
    m.Name AS MemberName,
    COUNT(bor.BorrowID) AS TotalBorrowings
FROM Borrowing bor
INNER JOIN Members m ON bor.MemberID = m.MemberID
GROUP BY m.Name;
--count Number of books per category
SELECT 
    c.CategoryName,
    COUNT(bc.BookID) AS NumberOfBooks
FROM BookCategories bc
INNER JOIN Categories c ON bc.CategoryID = c.CategoryID
GROUP BY c.CategoryName;
--Count of overdue books per branch
SELECT 
    br.BranchID,
    COUNT(bor.BorrowID) AS OverdueBooks
FROM Borrowing bor
INNER JOIN Branches br ON bor.BranchID = br.BranchID
WHERE bor.Status = 'Overdue'
GROUP BY br.BranchID;
--Sum Total fines collected per month
SELECT 
    MONTH(PaymentDate) AS MonthNumber,
    SUM(PaidAmount) AS TotalCollected
FROM Fines
WHERE Status = 'Paid'
GROUP BY MONTH(PaymentDate);
--sum Total pending fines per member
SELECT 
    m.Name AS MemberName,
    SUM(f.FineAmount - f.PaidAmount) AS PendingAmount
FROM Fines f
INNER JOIN Borrowing bor ON f.BorrowID = bor.BorrowID
INNER JOIN Members m ON bor.MemberID = m.MemberID
WHERE f.Status = 'Pending'
GROUP BY m.Name;
--Sum of available copies per publisher
SELECT 
    p.Name AS PublisherName,
    SUM(b.Available_Copies) AS TotalAvailableCopies
FROM Books b
INNER JOIN Publishers p ON b.PublisherID = p.PublisherID
GROUP BY p.Name;
--SUM Average number of days books are borrowed
SELECT 
    AVG(DATEDIFF(DAY, BorrowDate, ISNULL(ReturnDate, GETDATE()))) AS AvgBorrowDays
FROM Borrowing;
--Average fine amount per member
SELECT 
    m.Name AS MemberName,
    AVG(f.FineAmount) AS AvgFine
FROM Fines f
INNER JOIN Borrowing bor ON f.BorrowID = bor.BorrowID
INNER JOIN Members m ON bor.MemberID = m.MemberID
GROUP BY m.Name;
--SUM Average books borrowed per branch
SELECT 
    br.BranchName,
    AVG(BorrowCount) AS AvgBorrowed
FROM (
    SELECT BranchID, COUNT(BorrowID) AS BorrowCount
    FROM Borrowing
    GROUP BY BranchID
) AS temp
INNER JOIN Branches br ON temp.BranchID = br.BranchID
GROUP BY br.BranchName;
--Oldest and newest publications
SELECT 
    MIN(Publication_Year) AS OldestPublication,
    MAX(Publication_Year) AS NewestPublication
FROM Books;
--Member with max and min borrowings
SELECT TOP 1 m.Name AS MostActive, COUNT(bor.BorrowID) AS BorrowCount
FROM Borrowing bor
INNER JOIN Members m ON bor.MemberID = m.MemberID
GROUP BY m.Name
ORDER BY BorrowCount DESC;

SELECT TOP 1 m.Name AS LeastActive, COUNT(bor.BorrowID) AS BorrowCount
FROM Borrowing bor
INNER JOIN Members m ON bor.MemberID = m.MemberID
GROUP BY m.Name
ORDER BY BorrowCount ASC;
--Highest fine amount ever charged
SELECT MAX(FineAmount) AS HighestFine
FROM Fines;
--Categories with more than 5 books
SELECT 
    c.CategoryName,
    COUNT(bc.BookID) AS BookCount
FROM BookCategories bc
INNER JOIN Categories c ON bc.CategoryID = c.CategoryID
GROUP BY c.CategoryName
HAVING COUNT(bc.BookID) > 5;
--Members who borrowed more than 3 books last month
SELECT 
    m.Name,
    COUNT(bor.BorrowID) AS BorrowCount
FROM Borrowing bor
INNER JOIN Members m ON bor.MemberID = m.MemberID
WHERE MONTH(bor.BorrowDate) = MONTH(DATEADD(MONTH, -1, GETDATE()))
GROUP BY m.Name
HAVING COUNT(bor.BorrowID) > 3;
--Authors with more than 2 books
SELECT 
    a.Name,
    COUNT(ba.BookID) AS BookCount
FROM BookAuthors ba
INNER JOIN Authors a ON ba.AuthorID = a.AuthorID
GROUP BY a.Name
HAVING COUNT(ba.BookID) > 2;
--Branches with total pending fines > $100
SELECT 
    br.BranchName,
    SUM(f.FineAmount - f.PaidAmount) AS PendingTotal
FROM Fines f
INNER JOIN Borrowing bor ON f.BorrowID = bor.BorrowID
INNER JOIN Branches br ON bor.BranchID = br.BranchID
WHERE f.Status = 'Pending'
GROUP BY br.BranchName
HAVING SUM(f.FineAmount - f.PaidAmount) > 100;
--Total borrowings per branch per month
SELECT 
    br.BranchName,
    MONTH(bor.BorrowDate) AS MonthNumber,
    COUNT(bor.BorrowID) AS TotalBorrowings
FROM Borrowing bor
INNER JOIN Branches br ON bor.BranchID = br.BranchID
GROUP BY br.BranchName, MONTH(bor.BorrowDate);
--Fine collection per member per year
SELECT 
    m.Name,
    YEAR(f.PaymentDate) AS PaymentYear,
    SUM(f.PaidAmount) AS TotalCollected
FROM Fines f
INNER JOIN Borrowing bor ON f.BorrowID = bor.BorrowID
INNER JOIN Members m ON bor.MemberID = m.MemberID
GROUP BY m.Name, YEAR(f.PaymentDate);
--Subqueries with Aggregation/Books borrowed more times than average
SELECT b.Title, COUNT(bor.BorrowID) AS BorrowCount
FROM Borrowing bor
INNER JOIN Books b ON bor.BookID = b.BookID
GROUP BY b.Title
HAVING COUNT(bor.BorrowID) > (
    SELECT AVG(BorrowCount)
    FROM (
        SELECT COUNT(BorrowID) AS BorrowCount
        FROM Borrowing
        GROUP BY BookID
    ) AS sub
);
--Members who paid fines above average fine amount
SELECT m.Name, SUM(f.PaidAmount) AS TotalPaid
FROM Fines f
INNER JOIN Borrowing bor ON f.BorrowID = bor.BorrowID
INNER JOIN Members m ON bor.MemberID = m.MemberID
GROUP BY m.Name
HAVING SUM(f.PaidAmount) > (
    SELECT AVG(TotalPaid)
    FROM (
        SELECT SUM(PaidAmount) AS TotalPaid
        FROM Fines
        GROUP BY BorrowID
    ) AS sub
);


  
































































