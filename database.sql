-- ------------------------- TABLES -------------------------

-- VENUE (strong entity)
CREATE TABLE VENUE (
    Venue_id        INT NOT NULL,
    Name            VARCHAR(100) NOT NULL,
    Street          VARCHAR(100),
    City            VARCHAR(50) NOT NULL,
    Zip             VARCHAR(10),
    Total_capacity  INT,
    PRIMARY KEY (Venue_id)
);

-- VENUE_HALL (Complex of VENUE)
CREATE TABLE VENUE_HALL (
    Venue_id   INT NOT NULL,
    Hall_no    INT NOT NULL,
    Hall_name  VARCHAR(50),
    Capacity   INT NOT NULL,
    PRIMARY KEY (Venue_id, Hall_no),
    CONSTRAINT FK_VENUE_HALL_VENUE FOREIGN KEY (Venue_id) REFERENCES VENUE (Venue_id)  -- Complex
);

-- EVENT (strong entity, superclass)
CREATE TABLE EVENT (
    Event_id        INT NOT NULL,
    Title           VARCHAR(100) NOT NULL,
    Event_type      VARCHAR(20) NOT NULL,
    Start_datetime  DATETIME NOT NULL,
    End_datetime    DATETIME NOT NULL,
    Venue_id        INT NOT NULL,
    Hall_no         INT NOT NULL,
    PRIMARY KEY (Event_id),
    CONSTRAINT FK_EVENT_VENUE FOREIGN KEY (Venue_id) REFERENCES VENUE (Venue_id),  -- 1:N HOSTS
    CONSTRAINT FK_EVENT_VENUE_HALL FOREIGN KEY (Venue_id, Hall_no) REFERENCES VENUE_HALL (Venue_id, Hall_no)  -- the event's hall must exist in VENUE_HALL
);

-- EVENT_TICKET_TYPE (Complex of EVENT)
CREATE TABLE EVENT_TICKET_TYPE (
    Event_id  INT NOT NULL,
    Tier      VARCHAR(20) NOT NULL,
    Price     DECIMAL(10,2) NOT NULL,
    Quantity  INT NOT NULL,
    PRIMARY KEY (Event_id, Tier),
    CONSTRAINT FK_TICKET_TYPE_EVENT FOREIGN KEY (Event_id) REFERENCES EVENT (Event_id)  -- Complex
);

-- EMPLOYEE (strong entity)
CREATE TABLE EMPLOYEE (
    Employee_id  INT NOT NULL,
    Fname        VARCHAR(30) NOT NULL,
    Lname        VARCHAR(30) NOT NULL,
    Job_title    VARCHAR(50),
    Hire_date    DATE NOT NULL,
    Salary       DECIMAL(10,2),
    PRIMARY KEY (Employee_id)
);

-- SPEAKER (strong entity)
CREATE TABLE SPEAKER (
    Speaker_id    INT NOT NULL,
    Fname         VARCHAR(30) NOT NULL,
    Lname         VARCHAR(30) NOT NULL,
    Bio           VARCHAR(300),
    Organization  VARCHAR(100),
    Career_start  INT,
    PRIMARY KEY (Speaker_id)
);

-- BAND (strong entity)
CREATE TABLE BAND (
    Band_id        INT NOT NULL,
    Band_name      VARCHAR(60) NOT NULL,
    Genre          VARCHAR(30),
    Formed_year    INT,
    Manager_name   VARCHAR(60),
    Manager_phone  VARCHAR(20),
    PRIMARY KEY (Band_id)
);

-- SPONSOR (strong entity)
CREATE TABLE SPONSOR (
    Sponsor_id     INT NOT NULL,
    Company_name   VARCHAR(100) NOT NULL,
    Industry       VARCHAR(50),
    Contact_name   VARCHAR(60),
    Contact_phone  VARCHAR(20),
    Website        VARCHAR(150),
    Logo_url       VARCHAR(200),
    PRIMARY KEY (Sponsor_id)
);

-- ATTENDEE (strong entity)
CREATE TABLE ATTENDEE (
    Attendee_id   INT NOT NULL,
    Fname         VARCHAR(30) NOT NULL,
    Lname         VARCHAR(30) NOT NULL,
    Email         VARCHAR(100) NOT NULL UNIQUE,
    Birth_date    DATE,
    Badge_no      VARCHAR(20) NOT NULL UNIQUE,
    QR_code       VARCHAR(100),
    Access_level  VARCHAR(20),
    PRIMARY KEY (Attendee_id)
);

-- BOOKING (strong entity)
CREATE TABLE BOOKING (
    Booking_id      INT NOT NULL,
    Booking_date    DATETIME NOT NULL,
    Tier            VARCHAR(20) NOT NULL,
    Quantity        INT NOT NULL,
    Unit_price      DECIMAL(10,2) NOT NULL,
    Payment_method  VARCHAR(20),
    Status          VARCHAR(20) NOT NULL,
    Attendee_id     INT NOT NULL,
    Event_id        INT NOT NULL,
    PRIMARY KEY (Booking_id),
    CONSTRAINT FK_BOOKING_ATTENDEE FOREIGN KEY (Attendee_id) REFERENCES ATTENDEE (Attendee_id),  -- 1:N MAKES
    CONSTRAINT FK_BOOKING_EVENT FOREIGN KEY (Event_id) REFERENCES EVENT (Event_id),  -- 1:N BOOKED_FOR
    CONSTRAINT FK_BOOKING_TICKET_TYPE FOREIGN KEY (Event_id, Tier) REFERENCES EVENT_TICKET_TYPE (Event_id, Tier)  -- the booked tier must exist for that event
);

-- VENDOR (strong entity, superclass)
CREATE TABLE VENDOR (
    Vendor_id      INT NOT NULL,
    Company_name   VARCHAR(100) NOT NULL,
    Contact_name   VARCHAR(60),
    Contact_phone  VARCHAR(20),
    License_no     VARCHAR(30) NOT NULL UNIQUE,
    Rating         DECIMAL(2,1),
    PRIMARY KEY (Vendor_id)
);

-- CONCERT (subclass of EVENT)
CREATE TABLE CONCERT (
    Event_id          INT NOT NULL,
    Headliner         VARCHAR(60),
    Genre             VARCHAR(30),
    Is_standing       BIT,
    Sound_check_time  DATETIME,
    PRIMARY KEY (Event_id),
    CONSTRAINT FK_CONCERT_EVENT FOREIGN KEY (Event_id) REFERENCES EVENT (Event_id)  -- subclass -> superclass
);

-- CONFERENCE (subclass of EVENT)
CREATE TABLE CONFERENCE (
    Event_id         INT NOT NULL,
    Theme            VARCHAR(100),
    Track_count      INT,
    Has_livestream   BIT,
    Proceedings_url  VARCHAR(200),
    Language         VARCHAR(30),
    PRIMARY KEY (Event_id),
    CONSTRAINT FK_CONFERENCE_EVENT FOREIGN KEY (Event_id) REFERENCES EVENT (Event_id)  -- subclass -> superclass
);

-- WORKSHOP (subclass of EVENT)
CREATE TABLE WORKSHOP (
    Event_id           INT NOT NULL,
    Skill_level        VARCHAR(20),
    Max_participants   INT NOT NULL,
    Instructor_name    VARCHAR(60),
    Gives_certificate  BIT,
    PRIMARY KEY (Event_id),
    CONSTRAINT FK_WORKSHOP_EVENT FOREIGN KEY (Event_id) REFERENCES EVENT (Event_id)  -- subclass -> superclass
);

-- FOOD_VENDOR (subclass of VENDOR)
CREATE TABLE FOOD_VENDOR (
    Vendor_id       INT NOT NULL,
    Cuisine         VARCHAR(50),
    Health_cert_no  VARCHAR(30) NOT NULL,
    Has_seating     BIT,
    Avg_meal_price  DECIMAL(8,2),
    PRIMARY KEY (Vendor_id),
    CONSTRAINT FK_FOOD_VENDOR_VENDOR FOREIGN KEY (Vendor_id) REFERENCES VENDOR (Vendor_id)  -- subclass -> superclass
);

-- MERCH_VENDOR (subclass of VENDOR)
CREATE TABLE MERCH_VENDOR (
    Vendor_id          INT NOT NULL,
    Accepts_returns    BIT,
    Avg_item_price     DECIMAL(8,2),
    Is_official_merch  BIT,
    Stock_units        INT,
    PRIMARY KEY (Vendor_id),
    CONSTRAINT FK_MERCH_VENDOR_VENDOR FOREIGN KEY (Vendor_id) REFERENCES VENDOR (Vendor_id)  -- subclass -> superclass
);

-- FEEDBACK (weak entity, owner ATTENDEE)
CREATE TABLE FEEDBACK (
    Attendee_id      INT NOT NULL,
    Feedback_no      INT NOT NULL,
    Event_title      VARCHAR(100) NOT NULL,
    Rating           INT NOT NULL,
    Comment          VARCHAR(500),
    Submitted_at     DATETIME NOT NULL,
    Would_recommend  BIT,
    PRIMARY KEY (Attendee_id, Feedback_no),
    CONSTRAINT FK_FEEDBACK_ATTENDEE FOREIGN KEY (Attendee_id) REFERENCES ATTENDEE (Attendee_id)
        ON DELETE CASCADE  -- weak entity, identifying relationship GIVES
);

-- WORKS_AT (junction: EMPLOYEE - EVENT)
CREATE TABLE WORKS_AT (
    Employee_id  INT NOT NULL,
    Event_id     INT NOT NULL,
    Role         VARCHAR(50) NOT NULL,
    Shift_hours  DECIMAL(4,1),
    PRIMARY KEY (Employee_id, Event_id),
    CONSTRAINT FK_WORKS_AT_EMPLOYEE FOREIGN KEY (Employee_id) REFERENCES EMPLOYEE (Employee_id),  -- junction WORKS_AT
    CONSTRAINT FK_WORKS_AT_EVENT FOREIGN KEY (Event_id) REFERENCES EVENT (Event_id)  -- junction WORKS_AT
);

-- FEATURES (junction: CONFERENCE - SPEAKER)
CREATE TABLE FEATURES (
    Conference_id  INT NOT NULL,
    Speaker_id     INT NOT NULL,
    Talk_title     VARCHAR(150) NOT NULL,
    Slot_time      DATETIME NOT NULL,
    PRIMARY KEY (Conference_id, Speaker_id),
    CONSTRAINT FK_FEATURES_CONFERENCE FOREIGN KEY (Conference_id) REFERENCES CONFERENCE (Event_id),  -- junction FEATURES
    CONSTRAINT FK_FEATURES_SPEAKER FOREIGN KEY (Speaker_id) REFERENCES SPEAKER (Speaker_id)  -- junction FEATURES
);

-- PERFORMS (junction: CONCERT - BAND)
CREATE TABLE PERFORMS (
    Concert_id  INT NOT NULL,
    Band_id     INT NOT NULL,
    Set_order   INT NOT NULL,
    Set_time    DATETIME,
    PRIMARY KEY (Concert_id, Band_id),
    CONSTRAINT FK_PERFORMS_CONCERT FOREIGN KEY (Concert_id) REFERENCES CONCERT (Event_id),  -- junction PERFORMS
    CONSTRAINT FK_PERFORMS_BAND FOREIGN KEY (Band_id) REFERENCES BAND (Band_id)  -- junction PERFORMS
);

-- SPONSORS (junction: SPONSOR - EVENT)
CREATE TABLE SPONSORS (
    Sponsor_id  INT NOT NULL,
    Event_id    INT NOT NULL,
    Package     VARCHAR(20) NOT NULL,
    Amount      DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (Sponsor_id, Event_id),
    CONSTRAINT FK_SPONSORS_SPONSOR FOREIGN KEY (Sponsor_id) REFERENCES SPONSOR (Sponsor_id),  -- junction SPONSORS
    CONSTRAINT FK_SPONSORS_EVENT FOREIGN KEY (Event_id) REFERENCES EVENT (Event_id)  -- junction SPONSORS
);

-- RENTS_STALL (junction: VENDOR - EVENT)
CREATE TABLE RENTS_STALL (
    Vendor_id  INT NOT NULL,
    Event_id   INT NOT NULL,
    Stall_no   VARCHAR(10) NOT NULL,
    Fee        DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (Vendor_id, Event_id),
    CONSTRAINT FK_RENTS_STALL_VENDOR FOREIGN KEY (Vendor_id) REFERENCES VENDOR (Vendor_id),  -- junction RENTS_STALL
    CONSTRAINT FK_RENTS_STALL_EVENT FOREIGN KEY (Event_id) REFERENCES EVENT (Event_id)  -- junction RENTS_STALL
);

-- VENUE_PHONE (multivalued of VENUE)
CREATE TABLE VENUE_PHONE (
    Venue_id  INT NOT NULL,
    Phone     VARCHAR(20) NOT NULL,
    PRIMARY KEY (Venue_id, Phone),
    CONSTRAINT FK_VENUE_PHONE_VENUE FOREIGN KEY (Venue_id) REFERENCES VENUE (Venue_id)  -- multivalued
);

-- EVENT_TAG (multivalued of EVENT)
CREATE TABLE EVENT_TAG (
    Event_id  INT NOT NULL,
    Tag       VARCHAR(30) NOT NULL,
    PRIMARY KEY (Event_id, Tag),
    CONSTRAINT FK_EVENT_TAG_EVENT FOREIGN KEY (Event_id) REFERENCES EVENT (Event_id)  -- multivalued
);

-- EMPLOYEE_PHONE (multivalued of EMPLOYEE)
CREATE TABLE EMPLOYEE_PHONE (
    Employee_id  INT NOT NULL,
    Phone        VARCHAR(20) NOT NULL,
    PRIMARY KEY (Employee_id, Phone),
    CONSTRAINT FK_EMPLOYEE_PHONE_EMPLOYEE FOREIGN KEY (Employee_id) REFERENCES EMPLOYEE (Employee_id)  -- multivalued
);

-- SPEAKER_EXPERTISE (multivalued of SPEAKER)
CREATE TABLE SPEAKER_EXPERTISE (
    Speaker_id  INT NOT NULL,
    Expertise   VARCHAR(50) NOT NULL,
    PRIMARY KEY (Speaker_id, Expertise),
    CONSTRAINT FK_EXPERTISE_SPEAKER FOREIGN KEY (Speaker_id) REFERENCES SPEAKER (Speaker_id)  -- multivalued
);

-- BAND_MEMBER (multivalued of BAND)
CREATE TABLE BAND_MEMBER (
    Band_id      INT NOT NULL,
    Member_name  VARCHAR(60) NOT NULL,
    PRIMARY KEY (Band_id, Member_name),
    CONSTRAINT FK_MEMBER_BAND FOREIGN KEY (Band_id) REFERENCES BAND (Band_id)  -- multivalued
);

-- SPONSOR_SOCIAL_LINK (multivalued of SPONSOR)
CREATE TABLE SPONSOR_SOCIAL_LINK (
    Sponsor_id   INT NOT NULL,
    Social_link  VARCHAR(150) NOT NULL,
    PRIMARY KEY (Sponsor_id, Social_link),
    CONSTRAINT FK_SOCIAL_LINK_SPONSOR FOREIGN KEY (Sponsor_id) REFERENCES SPONSOR (Sponsor_id)  -- multivalued
);

-- ATTENDEE_PHONE (multivalued of ATTENDEE)
CREATE TABLE ATTENDEE_PHONE (
    Attendee_id  INT NOT NULL,
    Phone        VARCHAR(20) NOT NULL,
    PRIMARY KEY (Attendee_id, Phone),
    CONSTRAINT FK_ATTENDEE_PHONE_ATTENDEE FOREIGN KEY (Attendee_id) REFERENCES ATTENDEE (Attendee_id)  -- multivalued
);

-- ATTENDEE_PAST_EVENT (Complex of ATTENDEE)
CREATE TABLE ATTENDEE_PAST_EVENT (
    Attendee_id  INT NOT NULL,
    Event_name   VARCHAR(100) NOT NULL,
    Year         INT NOT NULL,
    Rating       INT,
    PRIMARY KEY (Attendee_id, Event_name, Year),
    CONSTRAINT FK_PAST_EVENT_ATTENDEE FOREIGN KEY (Attendee_id) REFERENCES ATTENDEE (Attendee_id)  -- Complex
);

-- VENDOR_PAYMENT_METHOD (multivalued of VENDOR)
CREATE TABLE VENDOR_PAYMENT_METHOD (
    Vendor_id       INT NOT NULL,
    Payment_method  VARCHAR(20) NOT NULL,
    PRIMARY KEY (Vendor_id, Payment_method),
    CONSTRAINT FK_PAYMENT_METHOD_VENDOR FOREIGN KEY (Vendor_id) REFERENCES VENDOR (Vendor_id)  -- multivalued
);

-- CONCERT_OPENING_ACT (multivalued of CONCERT)
CREATE TABLE CONCERT_OPENING_ACT (
    Event_id     INT NOT NULL,
    Opening_act  VARCHAR(60) NOT NULL,
    PRIMARY KEY (Event_id, Opening_act),
    CONSTRAINT FK_OPENING_ACT_CONCERT FOREIGN KEY (Event_id) REFERENCES CONCERT (Event_id)  -- multivalued
);

-- WORKSHOP_MATERIAL (multivalued of WORKSHOP)
CREATE TABLE WORKSHOP_MATERIAL (
    Event_id  INT NOT NULL,
    Material  VARCHAR(50) NOT NULL,
    PRIMARY KEY (Event_id, Material),
    CONSTRAINT FK_MATERIAL_WORKSHOP FOREIGN KEY (Event_id) REFERENCES WORKSHOP (Event_id)  -- multivalued
);

-- FOOD_VENDOR_DIETARY_OPTION (multivalued of FOOD_VENDOR)
CREATE TABLE FOOD_VENDOR_DIETARY_OPTION (
    Vendor_id       INT NOT NULL,
    Dietary_option  VARCHAR(30) NOT NULL,
    PRIMARY KEY (Vendor_id, Dietary_option),
    CONSTRAINT FK_DIETARY_FOOD_VENDOR FOREIGN KEY (Vendor_id) REFERENCES FOOD_VENDOR (Vendor_id)  -- multivalued
);

-- MERCH_VENDOR_PRODUCT_TYPE (multivalued of MERCH_VENDOR)
CREATE TABLE MERCH_VENDOR_PRODUCT_TYPE (
    Vendor_id     INT NOT NULL,
    Product_type  VARCHAR(30) NOT NULL,
    PRIMARY KEY (Vendor_id, Product_type),
    CONSTRAINT FK_PRODUCT_TYPE_MERCH_VENDOR FOREIGN KEY (Vendor_id) REFERENCES MERCH_VENDOR (Vendor_id)  -- multivalued
);

-- FEEDBACK_HIGHLIGHT (multivalued of FEEDBACK)
CREATE TABLE FEEDBACK_HIGHLIGHT (
    Attendee_id  INT NOT NULL,
    Feedback_no  INT NOT NULL,
    Highlight    VARCHAR(60) NOT NULL,
    PRIMARY KEY (Attendee_id, Feedback_no, Highlight),
    CONSTRAINT FK_HIGHLIGHT_FEEDBACK FOREIGN KEY (Attendee_id, Feedback_no) REFERENCES FEEDBACK (Attendee_id, Feedback_no)
        ON DELETE CASCADE  -- multivalued
);

-- -------------------------- DATA --------------------------

-- VENUE (strong entity)
INSERT INTO VENUE VALUES
    (1, 'cairo hall', 'tahrir st', 'cairo', '11511', 5000),
    (2, 'nile center', 'nile st', 'giza', '12511', 1200),
    (3, 'alex arena', 'corniche st', 'alexandria', '21511', 3000),
    (4, 'tech hub', 'main st', 'giza', '12512', 800),
    (5, 'city stage', 'ramses st', 'cairo', '11512', 2500),
    (6, 'capital arena', 'central st', 'new capital', '11513', 4000);

-- VENUE_HALL (multivalued of VENUE)
INSERT INTO VENUE_HALL VALUES
    (1, 1, 'main hall', 3000),
    (1, 2, 'small hall', 1500),
    (2, 1, 'main hall', 1200),
    (3, 1, 'main hall', 3000),
    (4, 1, 'main hall', 500),
    (5, 1, 'main hall', 2000);

-- EVENT (strong entity, superclass)
INSERT INTO EVENT VALUES
    (101, 'summer night', 'concert', '20270110 20:00', '20270110 23:00', 1, 1),
    (102, 'rock night', 'concert', '20270117 20:00', '20270117 23:00', 3, 1),
    (103, 'jazz night', 'concert', '20270205 20:00', '20270205 23:00', 5, 1),
    (104, 'pop night', 'concert', '20270220 20:00', '20270220 23:00', 1, 2),
    (105, 'music fest', 'concert', '20270303 20:00', '20270303 23:00', 2, 1),
    (106, 'old songs night', 'concert', '20270315 20:00', '20270315 23:00', 5, 1),
    (107, 'tech summit', 'conference', '20270110 09:00', '20270110 17:00', 4, 1),
    (108, 'ai forum', 'conference', '20270117 09:00', '20270117 17:00', 2, 1),
    (109, 'health tech day', 'conference', '20270205 09:00', '20270205 17:00', 1, 2),
    (110, 'fintech day', 'conference', '20270220 09:00', '20270220 17:00', 4, 1),
    (111, 'green energy talks', 'conference', '20270303 09:00', '20270303 17:00', 2, 1),
    (112, 'startup day', 'conference', '20270315 09:00', '20270315 17:00', 1, 1),
    (113, 'react basics', 'workshop', '20270110 10:00', '20270110 13:00', 3, 1),
    (114, 'sql bootcamp', 'workshop', '20270117 10:00', '20270117 13:00', 5, 1),
    (115, 'photography 101', 'workshop', '20270205 10:00', '20270205 13:00', 3, 1),
    (116, 'public speaking', 'workshop', '20270220 10:00', '20270220 13:00', 2, 1),
    (117, 'ui design', 'workshop', '20270303 10:00', '20270303 13:00', 4, 1),
    (118, 'python basics', 'workshop', '20270315 10:00', '20270315 13:00', 1, 2);

-- EVENT_TICKET_TYPE (multivalued of EVENT)
INSERT INTO EVENT_TICKET_TYPE VALUES
    (101, 'regular', 350, 500),
    (102, 'regular', 300, 400),
    (103, 'vip', 900, 50),
    (107, 'vip', 1200, 30),
    (108, 'regular', 250, 200),
    (113, 'regular', 150, 30);

-- EMPLOYEE (strong entity)
INSERT INTO EMPLOYEE VALUES
    (1, 'ahmed', 'ali', 'event manager', '20220301', 25000),
    (2, 'mona', 'hassan', 'ticket officer', '20230615', 14000),
    (3, 'omar', 'khaled', 'security lead', '20210910', 16000),
    (4, 'sara', 'mahmoud', 'stage technician', '20240120', 13000),
    (5, 'youssef', 'adel', 'logistics', '20221105', 15000),
    (6, 'nour', 'samir', 'receptionist', '20250201', 11000);

-- SPEAKER (strong entity)
INSERT INTO SPEAKER VALUES
    (1, 'karim', 'fathy', 'software engineer', 'google', 2010),
    (2, 'hana', 'sayed', 'ai researcher', 'bue', 2015),
    (3, 'tamer', 'nabil', 'doctor', 'cairo university', 2008),
    (4, 'rana', 'fouad', 'bank manager', 'cib', 2012),
    (5, 'ali', 'hamdy', 'engineer', 'siemens', 2005),
    (6, 'dina', 'magdy', 'startup founder', 'swvl', 2017);

-- BAND (strong entity)
INSERT INTO BAND VALUES
    (1, 'nile beats', 'rock', 2012, 'hesham ali', '01300000001'),
    (2, 'cairo sound', 'indie', 2015, 'mahmoud radwan', '01300000002'),
    (3, 'red sea crew', 'pop', 2010, 'hany adel', '01300000003'),
    (4, 'desert wind', 'indie', 2018, 'ali fahmy', '01300000004'),
    (5, 'blue notes', 'jazz', 2008, 'amir salah', '01300000005'),
    (6, 'night owls', 'soul', 2016, 'sherif nour', '01300000006');

-- SPONSOR (strong entity)
INSERT INTO SPONSOR VALUES
    (1, 'vodafone', 'telecom', 'rana ali', '01500000001', 'www.vodafone.com', 'vodafone.png'),
    (2, 'pepsi', 'drinks', 'karim nour', '01500000002', 'www.pepsi.com', 'pepsi.png'),
    (3, 'cib', 'banking', 'heba samy', '01500000003', 'www.cib.com', 'cib.png'),
    (4, 'valu', 'fintech', 'amr galal', '01500000004', 'www.valu.com', 'valu.png'),
    (5, 'orange', 'telecom', 'noha fathy', '01500000005', 'www.orange.com', 'orange.png'),
    (6, 'juhayna', 'food', 'tarek said', '01500000006', 'www.juhayna.com', 'juhayna.png');

-- ATTENDEE (strong entity)
INSERT INTO ATTENDEE VALUES
    (1, 'ali', 'mostafa', 'ali@gmail.com', '20030512', 'b1001', 'qr1001', 'general'),
    (2, 'mariam', 'tamer', 'mariam@gmail.com', '20010930', 'b1002', 'qr1002', 'vip'),
    (3, 'hassan', 'adel', 'hassan@gmail.com', '19980217', 'b1003', 'qr1003', 'general'),
    (4, 'salma', 'yasser', 'salma@gmail.com', '20041108', 'b1004', 'qr1004', 'press'),
    (5, 'mohamed', 'reda', 'mohamed@gmail.com', '19950722', 'b1005', 'qr1005', 'vip'),
    (6, 'laila', 'samy', 'laila@gmail.com', '20020115', 'b1006', 'qr1006', 'general');

-- BOOKING (strong entity)
INSERT INTO BOOKING VALUES
    (1, '20261201 14:00', 'regular', 2, 350, 'card', 'paid', 1, 101),
    (2, '20261202 10:00', 'vip', 1, 1200, 'wallet', 'paid', 2, 107),
    (3, '20261203 18:00', 'regular', 1, 300, 'cash', 'pending', 3, 102),
    (4, '20261204 09:00', 'regular', 3, 150, 'card', 'paid', 4, 113),
    (5, '20261205 21:00', 'vip', 2, 900, 'card', 'paid', 5, 103),
    (6, '20261206 12:00', 'regular', 1, 250, 'wallet', 'cancelled', 6, 108);

-- VENDOR (strong entity, superclass)
INSERT INTO VENDOR VALUES
    (1, 'koshary house', 'tarek youssef', '01400000001', 'lic1001', 4.7),
    (2, 'falafel corner', 'mona kamal', '01400000002', 'lic1002', 4.5),
    (3, 'snack stop', 'sherif amin', '01400000003', 'lic1003', 4.1),
    (4, 'fan shop', 'yara hany', '01400000004', 'lic1004', 4.3),
    (5, 'grill place', 'adham samir', '01400000005', 'lic1005', 3.9),
    (6, 'merch hub', 'rami aziz', '01400000006', 'lic1006', 4.6),
    (7, 'poster house', 'lina gamal', '01400000007', 'lic1007', 4.0);

-- CONCERT (subclass of EVENT)
INSERT INTO CONCERT VALUES
    (101, 'nile beats', 'rock', 1, '20270110 16:00'),
    (102, 'red sea crew', 'rock', 1, '20270117 16:00'),
    (103, 'blue notes', 'jazz', 0, '20270205 16:00'),
    (104, 'cairo sound', 'pop', 1, '20270220 16:00'),
    (105, 'desert wind', 'indie', 1, '20270303 16:00'),
    (106, 'night owls', 'soul', 0, '20270315 16:00');

-- CONFERENCE (subclass of EVENT)
INSERT INTO CONFERENCE VALUES
    (107, 'software', 4, 1, 'www.techsummit.com', 'english'),
    (108, 'ai', 3, 1, 'www.aiforum.com', 'english'),
    (109, 'health', 2, 0, NULL, 'arabic'),
    (110, 'finance', 3, 1, 'www.fintechday.com', 'english'),
    (111, 'energy', 2, 0, NULL, 'arabic'),
    (112, 'startups', 2, 1, 'www.startupday.com', 'english');

-- WORKSHOP (subclass of EVENT)
INSERT INTO WORKSHOP VALUES
    (113, 'beginner', 30, 'ahmed samir', 1),
    (114, 'intermediate', 25, 'mona adel', 1),
    (115, 'beginner', 20, 'karim fouad', 0),
    (116, 'beginner', 40, 'nour hassan', 1),
    (117, 'advanced', 15, 'laila mostafa', 1),
    (118, 'beginner', 30, 'omar ali', 1);

-- FOOD_VENDOR (subclass of VENDOR)
INSERT INTO FOOD_VENDOR VALUES
    (1, 'egyptian', 'hc2001', 1, 80),
    (2, 'egyptian', 'hc2002', 1, 60),
    (3, 'fast food', 'hc2003', 0, 90),
    (4, 'snacks', 'hc2004', 0, 50),
    (5, 'grill', 'hc2005', 1, 150),
    (6, 'desserts', 'hc2006', 0, 70);

-- MERCH_VENDOR (subclass of VENDOR)
INSERT INTO MERCH_VENDOR VALUES
    (2, 0, 150, 0, 100),
    (3, 1, 200, 0, 120),
    (4, 1, 180, 0, 150),
    (5, 0, 220, 0, 80),
    (6, 1, 450, 1, 500),
    (7, 0, 120, 0, 800);

-- FEEDBACK (weak entity, owner ATTENDEE)
INSERT INTO FEEDBACK VALUES
    (1, 1, 'summer night', 5, 'great night', '20270111 10:00', 1),
    (1, 2, 'summer night', 4, 'sound was loud', '20270112 09:00', 1),
    (2, 1, 'tech summit', 3, 'too crowded', '20270111 09:00', 0),
    (3, 1, 'rock night', 4, 'good band', '20270118 10:00', 1),
    (4, 1, 'react basics', 5, 'very useful', '20270111 08:00', 1),
    (5, 1, 'jazz night', 4, 'nice music', '20270206 11:00', 1);

-- WORKS_AT (junction: EMPLOYEE - EVENT)
INSERT INTO WORKS_AT VALUES
    (1, 101, 'manager', 8),
    (2, 101, 'tickets', 6),
    (3, 102, 'security', 8),
    (4, 103, 'stage', 5),
    (5, 107, 'logistics', 9),
    (6, 113, 'reception', 4);

-- FEATURES (junction: CONFERENCE - SPEAKER)
INSERT INTO FEATURES VALUES
    (107, 1, 'future of software', '20270110 10:00'),
    (107, 6, 'building a startup', '20270110 14:00'),
    (108, 2, 'ai in daily life', '20270117 11:00'),
    (109, 3, 'health apps', '20270205 10:00'),
    (110, 4, 'digital payments', '20270220 12:00'),
    (111, 5, 'solar energy', '20270303 10:00');

-- PERFORMS (junction: CONCERT - BAND)
INSERT INTO PERFORMS VALUES
    (101, 2, 1, '20270110 20:00'),
    (101, 1, 2, '20270110 21:30'),
    (102, 3, 1, '20270117 20:00'),
    (103, 5, 1, '20270205 20:00'),
    (105, 4, 1, '20270303 20:00'),
    (106, 6, 1, '20270315 20:00');

-- SPONSORS (junction: SPONSOR - EVENT)
INSERT INTO SPONSORS VALUES
    (1, 101, 'gold', 50000),
    (2, 102, 'silver', 20000),
    (3, 107, 'platinum', 100000),
    (4, 110, 'gold', 40000),
    (5, 108, 'bronze', 10000),
    (6, 105, 'silver', 15000);

-- RENTS_STALL (junction: VENDOR - EVENT)
INSERT INTO RENTS_STALL VALUES
    (1, 101, 'a1', 2000),
    (2, 101, 'a2', 1500),
    (3, 102, 'b1', 1800),
    (4, 103, 'c1', 1200),
    (5, 105, 'd1', 2500),
    (6, 101, 'a3', 3000),
    (7, 104, 'e1', 1000);

-- VENUE_PHONE (multivalued of VENUE)
INSERT INTO VENUE_PHONE VALUES
    (1, '01011111111'),
    (1, '01011111112'),
    (2, '01022222222'),
    (3, '01033333333'),
    (5, '01055555555'),
    (6, '01066666666');

-- EVENT_TAG (multivalued of EVENT)
INSERT INTO EVENT_TAG VALUES
    (101, 'music'),
    (101, 'outdoor'),
    (102, 'music'),
    (107, 'tech'),
    (108, 'ai'),
    (113, 'coding');

-- EMPLOYEE_PHONE (multivalued of EMPLOYEE)
INSERT INTO EMPLOYEE_PHONE VALUES
    (1, '01200000001'),
    (1, '01200000011'),
    (2, '01200000002'),
    (3, '01200000003'),
    (4, '01200000004'),
    (6, '01200000006');

-- SPEAKER_EXPERTISE (multivalued of SPEAKER)
INSERT INTO SPEAKER_EXPERTISE VALUES
    (1, 'software'),
    (1, 'cloud'),
    (2, 'ai'),
    (3, 'health'),
    (4, 'finance'),
    (6, 'startups');

-- BAND_MEMBER (multivalued of BAND)
INSERT INTO BAND_MEMBER VALUES
    (1, 'hesham ali'),
    (1, 'kareem adel'),
    (2, 'mahmoud radwan'),
    (3, 'hany adel'),
    (5, 'amir salah'),
    (6, 'sherif nour');

-- SPONSOR_SOCIAL_LINK (multivalued of SPONSOR)
INSERT INTO SPONSOR_SOCIAL_LINK VALUES
    (1, 'facebook.com/vodafone'),
    (1, 'instagram.com/vodafone'),
    (2, 'facebook.com/pepsi'),
    (3, 'facebook.com/cib'),
    (5, 'facebook.com/orange'),
    (6, 'facebook.com/juhayna');

-- ATTENDEE_PHONE (multivalued of ATTENDEE)
INSERT INTO ATTENDEE_PHONE VALUES
    (1, '01100000001'),
    (1, '01100000011'),
    (2, '01100000002'),
    (3, '01100000003'),
    (4, '01100000004'),
    (6, '01100000006');

-- ATTENDEE_PAST_EVENT (multivalued of ATTENDEE)
INSERT INTO ATTENDEE_PAST_EVENT VALUES
    (1, 'cairo jazz fest', 2024, 5),
    (1, 'tech week', 2025, 4),
    (2, 'rock night', 2025, 3),
    (3, 'book fair', 2024, 4),
    (5, 'movie night', 2025, 5),
    (6, 'food fest', 2025, 4);

-- VENDOR_PAYMENT_METHOD (multivalued of VENDOR)
INSERT INTO VENDOR_PAYMENT_METHOD VALUES
    (1, 'cash'),
    (1, 'card'),
    (2, 'cash'),
    (3, 'card'),
    (6, 'wallet'),
    (7, 'cash');

-- CONCERT_OPENING_ACT (multivalued of CONCERT)
INSERT INTO CONCERT_OPENING_ACT VALUES
    (101, 'dj ahmed'),
    (101, 'young voices'),
    (102, 'metal kids'),
    (103, 'sax duo'),
    (105, 'street band'),
    (106, 'soul sisters');

-- WORKSHOP_MATERIAL (multivalued of WORKSHOP)
INSERT INTO WORKSHOP_MATERIAL VALUES
    (113, 'laptop'),
    (113, 'notebook'),
    (114, 'laptop'),
    (115, 'camera'),
    (117, 'sketchbook'),
    (118, 'laptop');

-- FOOD_VENDOR_DIETARY_OPTION (multivalued of FOOD_VENDOR)
INSERT INTO FOOD_VENDOR_DIETARY_OPTION VALUES
    (1, 'vegan'),
    (1, 'halal'),
    (2, 'vegan'),
    (3, 'halal'),
    (5, 'halal'),
    (6, 'gluten free');

-- MERCH_VENDOR_PRODUCT_TYPE (multivalued of MERCH_VENDOR)
INSERT INTO MERCH_VENDOR_PRODUCT_TYPE VALUES
    (2, 'stickers'),
    (3, 't shirts'),
    (4, 'posters'),
    (6, 't shirts'),
    (6, 'caps'),
    (7, 'posters');

-- FEEDBACK_HIGHLIGHT (multivalued of FEEDBACK)
INSERT INTO FEEDBACK_HIGHLIGHT VALUES
    (1, 1, 'music'),
    (1, 1, 'lights'),
    (1, 2, 'speakers'),
    (2, 1, 'food'),
    (4, 1, 'instructor'),
    (5, 1, 'band');