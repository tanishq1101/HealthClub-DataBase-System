/* ============================================================================
   LSBU HEALTH CLUB DATABASE  -  Task 3: Schema Creation (MS SQL Server / T-SQL)
   CSI_5_BDD Resit Coursework
   ----------------------------------------------------------------------------
   Run order: this file (01) creates the schema. Then run 02_InsertData.sql.
   Design notes:
     * PERSON is a supertype; MEMBER and INSTRUCTOR are subtypes sharing PersonID
       (the brief asks for common attributes in one structure, specifics separate).
     * MEMBER_ACCOUNT is a bridge for the many-to-many between Member and Account.
     * CLASS_QUALIFICATION (who CAN teach) is deliberately separate from
       CLASS_SCHEDULE.InstructorID (who WAS scheduled) so Task 4c is answerable.
     * CHECK + UNIQUE + FK constraints throughout (prior feedback praised these).
   ============================================================================ */

USE HealthClub;
GO

/* Drop in reverse-dependency order so the script is re-runnable ------------- */
IF OBJECT_ID('dbo.Payment','U')            IS NOT NULL DROP TABLE dbo.Payment;
IF OBJECT_ID('dbo.MemberHealthData','U')   IS NOT NULL DROP TABLE dbo.MemberHealthData;
IF OBJECT_ID('dbo.PTContract','U')         IS NOT NULL DROP TABLE dbo.PTContract;
IF OBJECT_ID('dbo.EquipmentUsage','U')     IS NOT NULL DROP TABLE dbo.EquipmentUsage;
IF OBJECT_ID('dbo.Equipment','U')          IS NOT NULL DROP TABLE dbo.Equipment;
IF OBJECT_ID('dbo.Attendance','U')         IS NOT NULL DROP TABLE dbo.Attendance;
IF OBJECT_ID('dbo.Booking','U')            IS NOT NULL DROP TABLE dbo.Booking;
IF OBJECT_ID('dbo.ClassQualification','U') IS NOT NULL DROP TABLE dbo.ClassQualification;
IF OBJECT_ID('dbo.ClassSchedule','U')      IS NOT NULL DROP TABLE dbo.ClassSchedule;
IF OBJECT_ID('dbo.Class','U')              IS NOT NULL DROP TABLE dbo.Class;
IF OBJECT_ID('dbo.BuildingAccess','U')     IS NOT NULL DROP TABLE dbo.BuildingAccess;
IF OBJECT_ID('dbo.Wristband','U')          IS NOT NULL DROP TABLE dbo.Wristband;
IF OBJECT_ID('dbo.MemberAccount','U')      IS NOT NULL DROP TABLE dbo.MemberAccount;
IF OBJECT_ID('dbo.Account','U')            IS NOT NULL DROP TABLE dbo.Account;
IF OBJECT_ID('dbo.Instructor','U')         IS NOT NULL DROP TABLE dbo.Instructor;
IF OBJECT_ID('dbo.Member','U')             IS NOT NULL DROP TABLE dbo.Member;
IF OBJECT_ID('dbo.Person','U')             IS NOT NULL DROP TABLE dbo.Person;
GO

/* ----- Supertype --------------------------------------------------------- */
CREATE TABLE dbo.Person (
    PersonID      INT          NOT NULL PRIMARY KEY,
    FirstName     VARCHAR(50)  NOT NULL,
    LastName      VARCHAR(50)  NOT NULL,
    DateOfBirth   DATE         NOT NULL,
    AddressLine1  VARCHAR(100) NOT NULL,
    City          VARCHAR(50)  NOT NULL,
    Postcode      VARCHAR(10)  NOT NULL,
    Phone         VARCHAR(20)  NOT NULL,
    CONSTRAINT CK_Person_DOB CHECK (DateOfBirth < CAST(GETDATE() AS DATE))
);
GO

/* ----- Subtype: MEMBER  (MemberID = PersonID; first = student ID) --------- */
CREATE TABLE dbo.Member (
    MemberID     INT           NOT NULL PRIMARY KEY,
    RenewalDate  DATE          NOT NULL,
    MonthlyFee   DECIMAL(6,2)  NOT NULL DEFAULT 0.00,
    PaymentType  VARCHAR(10)   NOT NULL DEFAULT 'monthly',
    CONSTRAINT FK_Member_Person  FOREIGN KEY (MemberID) REFERENCES dbo.Person(PersonID),
    CONSTRAINT CK_Member_PayType CHECK (PaymentType IN ('monthly','payg')),
    CONSTRAINT CK_Member_Fee     CHECK (MonthlyFee >= 0)
);
GO

/* ----- Subtype: INSTRUCTOR ----------------------------------------------- */
CREATE TABLE dbo.Instructor (
    InstructorID INT          NOT NULL PRIMARY KEY,
    JobTitle     VARCHAR(50)  NOT NULL,
    PayGrade     VARCHAR(10)  NOT NULL,
    HireDate     DATE         NOT NULL,
    CONSTRAINT FK_Instructor_Person FOREIGN KEY (InstructorID) REFERENCES dbo.Person(PersonID)
);
GO

/* ----- ACCOUNT  and  MEMBER_ACCOUNT (M:N bridge) ------------------------- */
CREATE TABLE dbo.Account (
    AccountID       INT          NOT NULL PRIMARY KEY,
    DateOpened      DATE         NOT NULL,
    DiscountPercent DECIMAL(5,2) NOT NULL DEFAULT 0.00,
    CONSTRAINT CK_Account_Discount CHECK (DiscountPercent BETWEEN 0 AND 100)
);
GO

CREATE TABLE dbo.MemberAccount (
    MemberID  INT NOT NULL,
    AccountID INT NOT NULL,
    CONSTRAINT PK_MemberAccount PRIMARY KEY (MemberID, AccountID),
    CONSTRAINT FK_MA_Member  FOREIGN KEY (MemberID)  REFERENCES dbo.Member(MemberID),
    CONSTRAINT FK_MA_Account FOREIGN KEY (AccountID) REFERENCES dbo.Account(AccountID)
);
GO

/* ----- WRISTBAND  and  BUILDING_ACCESS (needed by the Task 4d trigger) --- */
CREATE TABLE dbo.Wristband (
    WristbandID INT  NOT NULL PRIMARY KEY,
    MemberID    INT  NOT NULL,
    IssueDate   DATE NOT NULL,
    IsActive    BIT  NOT NULL DEFAULT 1,
    CONSTRAINT FK_Wristband_Member FOREIGN KEY (MemberID) REFERENCES dbo.Member(MemberID),
    CONSTRAINT UQ_Wristband_Member UNIQUE (MemberID)   -- one active band per member
);
GO

CREATE TABLE dbo.BuildingAccess (
    AccessID    INT      NOT NULL PRIMARY KEY,
    WristbandID INT      NOT NULL,
    ScanTime    DATETIME NOT NULL,
    Direction   VARCHAR(3) NOT NULL,
    CONSTRAINT FK_BA_Wristband FOREIGN KEY (WristbandID) REFERENCES dbo.Wristband(WristbandID),
    CONSTRAINT CK_BA_Direction CHECK (Direction IN ('in','out'))
);
GO

/* ----- CLASS / SCHEDULE / QUALIFICATION ---------------------------------- */
CREATE TABLE dbo.Class (
    ClassID     INT          NOT NULL PRIMARY KEY,
    ClassName   VARCHAR(50)  NOT NULL,
    ClassPrice  DECIMAL(6,2) NOT NULL,
    Description  VARCHAR(200) NULL,
    CONSTRAINT CK_Class_Price CHECK (ClassPrice >= 0)
);
GO

CREATE TABLE dbo.ClassSchedule (
    ScheduleID   INT  NOT NULL PRIMARY KEY,
    ClassID      INT  NOT NULL,
    InstructorID INT  NOT NULL,
    SessionDate  DATE NOT NULL,
    StartTime    TIME NOT NULL,
    DurationMins INT  NOT NULL,
    MaxCapacity  INT  NOT NULL,
    CONSTRAINT FK_CS_Class      FOREIGN KEY (ClassID)      REFERENCES dbo.Class(ClassID),
    CONSTRAINT FK_CS_Instructor FOREIGN KEY (InstructorID) REFERENCES dbo.Instructor(InstructorID),
    CONSTRAINT CK_CS_Duration   CHECK (DurationMins > 0),
    CONSTRAINT CK_CS_Capacity   CHECK (MaxCapacity > 0)
);
GO

CREATE TABLE dbo.ClassQualification (
    InstructorID  INT  NOT NULL,
    ClassID       INT  NOT NULL,
    CertifiedDate DATE NOT NULL,
    CONSTRAINT PK_ClassQual PRIMARY KEY (InstructorID, ClassID),
    CONSTRAINT FK_CQ_Instructor FOREIGN KEY (InstructorID) REFERENCES dbo.Instructor(InstructorID),
    CONSTRAINT FK_CQ_Class      FOREIGN KEY (ClassID)      REFERENCES dbo.Class(ClassID)
);
GO

/* ----- BOOKING / ATTENDANCE ---------------------------------------------- */
CREATE TABLE dbo.Booking (
    BookingID       INT       NOT NULL PRIMARY KEY,
    ScheduleID      INT       NOT NULL,
    MemberID        INT       NOT NULL,
    BookingDateTime DATETIME  NOT NULL,
    Status          VARCHAR(10) NOT NULL DEFAULT 'booked',
    CONSTRAINT FK_Booking_Schedule FOREIGN KEY (ScheduleID) REFERENCES dbo.ClassSchedule(ScheduleID),
    CONSTRAINT FK_Booking_Member   FOREIGN KEY (MemberID)   REFERENCES dbo.Member(MemberID),
    CONSTRAINT CK_Booking_Status   CHECK (Status IN ('booked','cancelled')),
    CONSTRAINT UQ_Booking_Once     UNIQUE (ScheduleID, MemberID)  -- no double booking
);
GO

CREATE TABLE dbo.Attendance (
    AttendanceID INT      NOT NULL PRIMARY KEY,
    BookingID    INT      NOT NULL,
    Attended     BIT      NOT NULL DEFAULT 0,
    CheckInTime  DATETIME NULL,
    CONSTRAINT FK_Att_Booking FOREIGN KEY (BookingID) REFERENCES dbo.Booking(BookingID),
    CONSTRAINT UQ_Att_Booking UNIQUE (BookingID)
);
GO

/* ----- EQUIPMENT / USAGE (needed by Task 4d trigger) --------------------- */
CREATE TABLE dbo.Equipment (
    EquipmentID   INT          NOT NULL PRIMARY KEY,
    EquipmentName VARCHAR(50)  NOT NULL,
    EquipmentType VARCHAR(30)  NOT NULL,
    RatePerMinute DECIMAL(5,2) NOT NULL DEFAULT 0.00,
    CONSTRAINT CK_Equip_Rate CHECK (RatePerMinute >= 0)
);
GO

CREATE TABLE dbo.EquipmentUsage (
    UsageID      INT          NOT NULL PRIMARY KEY,
    WristbandID  INT          NOT NULL,
    EquipmentID  INT          NOT NULL,
    StartTime    DATETIME     NOT NULL,
    DurationMins INT          NOT NULL,
    Charge       DECIMAL(7,2) NOT NULL DEFAULT 0.00,
    CONSTRAINT FK_EU_Wristband FOREIGN KEY (WristbandID) REFERENCES dbo.Wristband(WristbandID),
    CONSTRAINT FK_EU_Equipment FOREIGN KEY (EquipmentID) REFERENCES dbo.Equipment(EquipmentID),
    CONSTRAINT CK_EU_Duration  CHECK (DurationMins > 0)
);
GO

/* ----- PERSONAL TRAINING / HEALTH / PAYMENT ------------------------------ */
CREATE TABLE dbo.PTContract (
    ContractID     INT          NOT NULL PRIMARY KEY,
    InstructorID   INT          NOT NULL,
    MemberID       INT          NOT NULL,
    StartDate      DATE         NOT NULL,
    DurationMonths INT          NOT NULL,
    Fee            DECIMAL(7,2) NOT NULL,
    CONSTRAINT FK_PT_Instructor FOREIGN KEY (InstructorID) REFERENCES dbo.Instructor(InstructorID),
    CONSTRAINT FK_PT_Member     FOREIGN KEY (MemberID)     REFERENCES dbo.Member(MemberID),
    CONSTRAINT CK_PT_Duration   CHECK (DurationMonths IN (1,3,6)),
    CONSTRAINT CK_PT_Fee        CHECK (Fee >= 0)
);
GO

CREATE TABLE dbo.MemberHealthData (
    HealthDataID INT          NOT NULL PRIMARY KEY,
    MemberID     INT          NOT NULL,
    RecordedDate DATE         NOT NULL,
    WeightKg     DECIMAL(5,2) NULL,
    HeightCm     DECIMAL(5,2) NULL,
    Notes        VARCHAR(200) NULL,
    CONSTRAINT FK_MHD_Member FOREIGN KEY (MemberID) REFERENCES dbo.Member(MemberID),
    CONSTRAINT CK_MHD_Weight CHECK (WeightKg IS NULL OR WeightKg > 0),
    CONSTRAINT CK_MHD_Height CHECK (HeightCm IS NULL OR HeightCm > 0)
);
GO

CREATE TABLE dbo.Payment (
    PaymentID       INT          NOT NULL PRIMARY KEY,
    AccountID       INT          NOT NULL,
    PaymentDateTime DATETIME     NOT NULL,
    Amount          DECIMAL(8,2) NOT NULL,
    PaymentMethod   VARCHAR(20)  NOT NULL,
    CONSTRAINT FK_Payment_Account FOREIGN KEY (AccountID) REFERENCES dbo.Account(AccountID),
    CONSTRAINT CK_Payment_Amount  CHECK (Amount >= 0)
);
GO

PRINT 'Schema created: 17 tables with PK/FK/CHECK/UNIQUE/DEFAULT constraints.';
GO
