CREATE TABLE STG_GUEST_MASTER (
    GuestID            VARCHAR2(50),
    FirstName          VARCHAR2(100),
    LastName           VARCHAR2(100),
    Gender             VARCHAR2(20),
    DateOfBirth        VARCHAR2(50),
    Email              VARCHAR2(150),
    PhoneNumber        VARCHAR2(50),
    AddressLine1       VARCHAR2(200),
    AddressLine2       VARCHAR2(200),
    City               VARCHAR2(100),
    State              VARCHAR2(100),
    Country            VARCHAR2(100),
    IDProofType        VARCHAR2(50),
    IDProofNumber      VARCHAR2(50),
    RegistrationDate   VARCHAR2(50)
);

CREATE TABLE STG_ROOM_MASTER (
    RoomID            VARCHAR2(50),
    RoomType          VARCHAR2(50),
    FloorNumber       VARCHAR2(10),
    BedType           VARCHAR2(50),
    BaseRate          VARCHAR2(50),
    RoomStatus        VARCHAR2(50),
    MaxOccupancy      VARCHAR2(10),
    Amenities         VARCHAR2(200),
    LastCleanedDate   VARCHAR2(50)
);

CREATE TABLE STG_CHECKIN_CHECKOUT (
    StayID             VARCHAR2(50),
    GuestID            VARCHAR2(50),
    RoomID             VARCHAR2(50),
    CheckinDateTime    VARCHAR2(50),
    CheckoutDateTime   VARCHAR2(50),
    BookingSource      VARCHAR2(50),
    NumberOfGuests     VARCHAR2(10),
    RoomRate           VARCHAR2(50),
    ExtraCharges       VARCHAR2(50),
    DiscountAmount     VARCHAR2(50),
    TotalAmount        VARCHAR2(50),
    PaymentMode        VARCHAR2(50),
    Status             VARCHAR2(50),
    LastUpdated        VARCHAR2(50)
);

CREATE TABLE STG_GUEST_STAY (
    StayID NUMBER Primary Key,
    GuestID NUMBER,
    GuestName VARCHAR2(200),
    RoomID NUMBER,
    RoomType VARCHAR2(50),
    CheckinDate DATE,
    CheckoutDate DATE,
    StayDuration NUMBER,
    RoomRate NUMBER,
    ExtraCharges NUMBER,
    DiscountAmount NUMBER,
    TotalAmount NUMBER,
    BookingSource VARCHAR2(50),
    PaymentMode VARCHAR2(50),
    Status VARCHAR2(50),
    LastUpdated DATE
);

CREATE TABLE AUDIT_LOG_TABLE (
    AuditID NUMBER GENERATED ALWAYS AS IDENTITY,
    StayID NUMBER,
    ActionType VARCHAR2(50),
    ActionDate DATE,
    ActionBy VARCHAR2(50)
);

CREATE TABLE DAILY_REPORT_TABLE (
    ReportDate DATE,
    TotalRoomsOccupied NUMBER,
    TotalRevenue NUMBER
);


CREATE OR REPLACE PROCEDURE DAILY_REPORT_PROC AS
    v_rooms NUMBER;
    v_revenue NUMBER;
BEGIN
    SELECT COUNT(DISTINCT ROOM_ID), SUM(TOTAL_AMOUNT)
    INTO v_rooms, v_revenue
    FROM STG_GUEST_STAY
    WHERE TRUNC(CHECKIN_DATE) = TRUNC(SYSDATE);

    INSERT INTO DAILY_REPORT_TABLE
    VALUES (SYSDATE, v_rooms, v_revenue);

    COMMIT;
END;
/

BEGIN
    DAILY_REPORT_PROC;
END;
/

CREATE OR REPLACE TRIGGER AUDIT_TRIGGER
AFTER INSERT OR UPDATE ON STG_GUEST_STAY
FOR EACH ROW
BEGIN
    INSERT INTO AUDIT_LOG_TABLE
    VALUES (
        :NEW.STAY_ID,
        SYSDATE,
        USER,
        'Record Inserted or Updated'
    );
END;
/