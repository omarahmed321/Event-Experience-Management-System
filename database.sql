create database EEMS;

-- ------------------------- TABLES -------------------------

-- venue (strong entity)
CREATE TABLE venue (
    venueId        INT NOT NULL,
    name            VARCHAR(100) NOT NULL,
    street          VARCHAR(100),
    city            VARCHAR(50) NOT NULL,
    zip             VARCHAR(10),
    totalCapacity  INT,
    PRIMARY KEY (venueId)
);

-- venueHall (multivalud of venue)
CREATE TABLE venueHall (
    venueId   INT NOT NULL,
    hallNo    INT NOT NULL,
    hallName  VARCHAR(50),
    capacity   INT NOT NULL,
    PRIMARY KEY (venueId, hallNo),
    CONSTRAINT fkVenueHallVenue FOREIGN KEY (venueId) REFERENCES venue (venueId)  -- multivalued
);

-- event (strong entity, superclas)
CREATE TABLE event (
    eventId        INT NOT NULL,
    title           VARCHAR(100) NOT NULL,
    eventType      VARCHAR(20) NOT NULL,
    startDatetime  DATETIME NOT NULL,
    endDatetime    DATETIME NOT NULL,
    venueId        INT NOT NULL,
    hallNo         INT NOT NULL,
    PRIMARY KEY (eventId),
    CONSTRAINT fkEventVenue FOREIGN KEY (venueId) REFERENCES venue (venueId),  -- 1:N HOSTS
    CONSTRAINT fkEventVenueHall FOREIGN KEY (venueId, hallNo) REFERENCES venueHall (venueId, hallNo)  -- the event's hall must exist in venueHall
);

-- eventTicketType (multivalued of event)
create table eventTicketType (
    eventId  int not null,
    tier      varchar(20) not null,
    price     decimal(10,2) not null,
    quantity  int not null,
    primary key (eventId, tier),
    constraint fkTicketTypeEvent foreign key (eventId) references event (eventId)  -- multivalued
);

-- employee (strong entity)
create table employee (
    employeeId int not null,
    fname varchar(30) not null,
    lname varchar(30) not null,
    jobTitle varchar(50),
    hireDate date not null,
    salary decimal(10,2),
    primary key (employeeId)
);

-- speaker (strong entity)
create table speaker (
    speakerId    int not null,
    fname         varchar(30) not null,
    lname         varchar(30) not null,
    bio           varchar(300),
    organization  varchar(100),
    careerStart  int,
    primary key (speakerId)
);

-- band (strong entity)
create table band (
	bandId int not null,
	bandName varchar(60) not null,
	genre varchar(30),
	formedYear int,
	managerName varchar(60),
	managerPhone varchar(20),
	primary key (bandId)
);

-- sponsor (strong entity)
create table sponsor (
    sponsorId int not null,
    companyName varchar(100) not null,
    industry varchar(50),
    contactName varchar(60),
    contactPhone varchar(20),
    website varchar(150),
    logoUrl varchar(200),
    primary key (sponsorId)
);

-- attendee (strong entity)
create table attendee (
    attendeeId   int not null,
    fname         varchar(30) not null,
    lname         varchar(30) not null,
    email         varchar(100) not null unique,
    birthDate    date,
    badgeNo      varchar(20) not null unique,
    qrCode       varchar(100),
    accessLevel  varchar(20),
    primary key (attendeeId)
);

-- booking (strong entity)
create table booking (
    bookingId      int not null,
    bookingDate    datetime not null,
    tier            varchar(20) not null,
    quantity        int not null,
    unitPrice      decimal(10,2) not null,
    paymentMethod  varchar(20),
    status          varchar(20) not null,
    attendeeId     int not null,
    eventId        int not null,
    primary key (bookingId),
    constraint fkBookingAttendee foreign key (attendeeId) references attendee (attendeeId),  -- 1:N MAKES
    constraint fkBookingEvent foreign key (eventId) references event (eventId),  -- 1:N BOOKED FOR
    constraint fkBookingTicketType foreign key (eventId, tier) references eventTicketType (eventId, tier)  -- the booked tier must exist for that event
);

-- vendor (strong entity, superclass)
create table vendor (
    vendorId int not null,
    companyName varchar(100) not null,
    contactName varchar(60),
    contactPhone varchar(20),
    licenseNo varchar(30) not null unique,
    rating decimal(2,1),
    primary key (vendorId)
);

-- concert (subclas of event)
create table concert (
    eventId          int not null,
    headliner         varchar(60),
    genre             varchar(30),
    isStanding       bit,
    soundCheckTime  datetime,
    primary key (eventId),
    constraint fkConcertEvent foreign key (eventId) references event (eventId)  -- subclass -> superclass
);

-- conference (subclass of event)
create table conference (
    eventId         int not null,
    theme            varchar(100),
    trackCount      int,
    hasLivestream   bit,
    proceedingsUrl  varchar(200),
    language         varchar(30),
    primary key (eventId),
    constraint fkConferenceEvent foreign key (eventId) references event (eventId)  -- subclass -> superclass
);

-- workshop (subclass of event)
create table workshop (
    eventId           int not null,
    skillLevel        varchar(20),
    maxParticipants   int not null,
    instructorName    varchar(60),
    givesCertificate  bit,
    primary key (eventId),
    constraint fkWorkshopEvent foreign key (eventId) references event (eventId)  -- subclass -> superclass
);

-- foodVendor (subclass of vendor)
create table foodVendor (
    vendorId       int not null,
    cuisine         varchar(50),
    healthCertNo  varchar(30) not null,
    hasSeating     bit,
    avgMealPrice  decimal(8,2),
    primary key (vendorId),
    constraint fkFoodVendorVendor foreign key (vendorId) references vendor (vendorId)  -- subclass -> superclass
);

-- merchVendor (subclass of vendor)
create table merchVendor (
    vendorId          int not null,
    acceptsReturns    bit,
    avgItemPrice     decimal(8,2),
    isOfficialMerch  bit,
    stockUnits        int,
    primary key (vendorId),
    constraint fkMerchVendorVendor foreign key (vendorId) references vendor (vendorId)  -- subclass -> superclass
);

-- feedback (weak entitiy, owner attendee)
create table feedback (
    attendeeId int not null,
    feedbackNo int not null,
    eventTitle varchar(100) not null,
    rating int not null,
    comment varchar(500),
    submittedAt datetime not null,
    wouldRecommend bit,
    primary key (attendeeId, feedbackNo),
    constraint fkFeedbackAttendee foreign key (attendeeId) references attendee (attendeeId)
        on delete cascade  -- weak entity, identifying relationship GIVES
);

-- worksAt (junction: employee - event)
create table worksAt (
	employeeId int not null,
	eventId int not null,
	role varchar(50) not null,
	shiftHours decimal(4,1),
	primary key (employeeId, eventId),
	constraint fkWorksAtEmployee foreign key (employeeId) references employee (employeeId),  -- junction worksAt
	constraint fkWorksAtEvent foreign key (eventId) references event (eventId)  -- junction worksAt
);

-- features (juncton: conference - speaker)
create table features (
    conferenceId  int not null,
    speakerId     int not null,
    talkTitle     varchar(150) not null,
    slotTime      datetime not null,
    primary key (conferenceId, speakerId),
    constraint fkFeaturesConference foreign key (conferenceId) references conference (eventId),  -- junction features
    constraint fkFeaturesSpeaker foreign key (speakerId) references speaker (speakerId)  -- junction features
);

--performs (junction: concert - band)
create table performs (
    concertId  int not null,
    bandId     int not null,
    setOrder   int not null,
    setTime    datetime,
    primary key (concertId, bandId),
    constraint fkPerformsConcert foreign key (concertId) references concert (eventId),  -- junction performs
    constraint fkPerformsBand foreign key (bandId) references band (bandId)  -- junction performs
);

-- sponsors (junction: sponsor - event)
create table sponsors (
    sponsorId  int not null,
    eventId    int not null,
    package     varchar(20) not null,
    amount      decimal(12,2) not null,
    primary key (sponsorId, eventId),
    constraint fkSponsorsSponsor foreign key (sponsorId) references sponsor (sponsorId),  -- junction sponsors
    constraint fkSponsorsEvent foreign key (eventId) references event (eventId)  -- junction sponsors
);

-- rentsStall (junction: vendor - event)
create table rentsStall (
    vendorId  int not null,
    eventId   int not null,
    stallNo   varchar(10) not null,
    fee        decimal(10,2) not null,
    primary key (vendorId, eventId),
    constraint fkRentsStallVendor foreign key (vendorId) references vendor (vendorId),  -- junction rentsStall
    constraint fkRentsStallEvent foreign key (eventId) references event (eventId)  -- junction rentsStall
);

--venuePhone (multivalued of venue)
create table venuePhone (
    venueId  int not null,
    phone     varchar(20) not null,
    primary key (venueId, phone),
    constraint fkVenuePhoneVenue foreign key (venueId) references venue (venueId)  -- multivalued
);

-- eventTag (multivalued of event)
create table eventTag (
    eventId int not null,
    tag varchar(30) not null,
    primary key (eventId, tag),
    constraint fkEventTagEvent foreign key (eventId) references event (eventId)  -- multivalued
);

-- employeePhone (multivalued of employee)
create table employeePhone (
    employeeId  int not null,
    phone        varchar(20) not null,
    primary key (employeeId, phone),
    constraint fkEmployeePhoneEmployee foreign key (employeeId) references employee (employeeId)  -- multivalued
);

--speakerExpertise (multivalued of speaker)
create table speakerExpertise (
    speakerId  int not null,
    expertise   varchar(50) not null,
    primary key (speakerId, expertise),
    constraint fkExpertiseSpeaker foreign key (speakerId) references speaker (speakerId)  -- multivalued
);

-- bandMember (multivalued of band)
create table bandMember (
    bandId      int not null,
    memberName  varchar(60) not null,
    primary key (bandId, memberName),
    constraint fkMemberBand foreign key (bandId) references band (bandId)  -- multivalued
);

-- sponsorSocialLink (multivalued  of sponsor)
create table sponsorSocialLink (
    sponsorId   int not null,
    socialLink  varchar(150) not null,
    primary key (sponsorId, socialLink),
    constraint fkSocialLinkSponsor foreign key (sponsorId) references sponsor (sponsorId)  -- multivalued
);

--attendeePhone (multivalued of attendee)
create table attendeePhone (
	attendeeId  int not null,
	phone        varchar(20) not null,
	primary key (attendeeId, phone),
	constraint fkAttendeePhoneAttendee foreign key (attendeeId) references attendee (attendeeId)  -- multivalued
);

-- attendeePastEvent (multivlued of attendee)
create table attendeePastEvent (
    attendeeId  int not null,
    eventName   varchar(100) not null,
    year         int not null,
    rating       int,
    primary key (attendeeId, eventName, year),
    constraint fkPastEventAttendee foreign key (attendeeId) references attendee (attendeeId)  -- multivalued
);

--vendorPaymentMethod (multivalued of vendor)
create table vendorPaymentMethod (
    vendorId       int not null,
    paymentMethod  varchar(20) not null,
    primary key (vendorId, paymentMethod),
    constraint fkPaymentMethodVendor foreign key (vendorId) references vendor (vendorId)  -- multivalued
);

-- concertOpeningAct (multivalued of concert)
create table concertOpeningAct (
    eventId     int not null,
    openingAct  varchar(60) not null,
    primary key (eventId, openingAct),
    constraint fkOpeningActConcert foreign key (eventId) references concert (eventId)  -- multivalued
);

-- workshopMaterial (multivalued of workshop)
create table workshopMaterial (
    eventId  int not null,
    material  varchar(50) not null,
    primary key (eventId, material),
    constraint fkMaterialWorkshop foreign key (eventId) references workshop (eventId)  -- multivalued
);

--foodVendorDietaryOption (multivalued of foodVendor)
create table foodVendorDietaryOption (
    vendorId       int not null,
    dietaryOption  varchar(30) not null,
    primary key (vendorId, dietaryOption),
    constraint fkDietaryFoodVendor foreign key (vendorId) references foodVendor (vendorId)  -- multivalued
);

-- merchVendorProductType (multivalued of merchVendor)
create table merchVendorProductType (
    vendorId     int not null,
    productType  varchar(30) not null,
    primary key (vendorId, productType),
    constraint fkProductTypeMerchVendor foreign key (vendorId) references merchVendor (vendorId)  -- multivalued
);

-- feedbackHighlight (multivalued of feedback)
create table feedbackHighlight (
    attendeeId  int not null,
    feedbackNo  int not null,
    highlight    varchar(60) not null,
    primary key (attendeeId, feedbackNo, highlight),
    constraint fkHighlightFeedback foreign key (attendeeId, feedbackNo) references feedback (attendeeId, feedbackNo)
        on delete cascade  -- multivalued
);

-- -------------------------- DATA --------------------------

-- venue (strong entity)
insert into venue values
    (1,  'cairo hall', 'tahrir st', 'cairo', '11511', 5000),
    (2, 'nile center', 'nile st', 'giza', '12511', 1200),
    (3,'alex arena','corniche st','alexandrea','21511',3000),
    (4, 'tech hub', 'main st', 'giza', '12512', 800),
    (5, 'city stage', 'ramses st', 'cairo', '11512', 2500),
    (6, 'capital arena', 'central st', 'new capital', '11513', 4000);

-- venueHall (multivalued of venue)
insert into venueHall values
    (1,  1, 'main hall', 3000),
    (1,2,'small hall',1500),
    (2, 1, 'main hall', 1200),
    (3, 1, 'main hall', 3000),
    (4, 1, 'main hall', 500),
    (5,1,'main hall',2000),
    (6, 1, 'main hall', 3500);

-- event (strong entity, superclass)
insert into event values
    (101, 'summer night', 'concert', '20270110 20:00', '20270110 23:00', 1, 1),
    (102, 'rock night', 'concert', '20270117 20:00', '20270117 23:00', 3, 1),
    (103, 'jazz night', 'concert', '20270205 20:00', '20270205 23:00', 5, 1),
    (104,'pop night','concert','20270220 20:00','20270220 23:00',1,2),
    (105, 'music fest', 'concert', '20270303 20:00', '20270303 23:00', 2, 1),
    (106, 'old songs night', 'concert', '20270315 20:00', '20270315 23:00', 5, 1),
    (107, 'tech summit', 'conference', '20270110 09:00', '20270110 17:00', 4, 1),
    (108,'ai forum','conference','20270117 09:00','20270117 17:00',2,1),
    (109,  'health tech day', 'conference', '20270205 09:00', '20270205 17:00', 1, 2),
    (110, 'fintech day', 'conference', '20270220 09:00', '20270220 17:00', 4, 1),
    (111, 'green energy talks', 'conference', '20270303 09:00', '20270303 17:00', 2, 1),
    (112,'startup day','conference','20270315 09:00','20270315 17:00',1,1),
    (113, 'react basics', 'workshop', '20270110 10:00', '20270110 13:00', 3, 1),
    (114, 'sql bootcamp', 'workshop', '20270117 10:00', '20270117 13:00', 5, 1),
    (115, 'photografy 101', 'workshop', '20270205 10:00', '20270205 13:00', 3, 1),
    (116,'public speaking','workshop','20270220 10:00','20270220 13:00',2,1),
    (117, 'ui design', 'workshop', '20270303 10:00', '20270303 13:00', 4, 1),
    (118,  'python basics', 'workshop', '20270315 10:00', '20270315 13:00', 1, 2);

-- eventTicketType (multivalued of event)
insert into eventTicketType values
    (101, 'regular', 350, 500),
    (102, 'regular', 300, 400),
    (103,'vip',900,50),
    (107, 'vip', 1200, 30),
    (108, 'regular', 250, 200),
    (113,  'regular', 150, 30);

-- employee (strong entitiy)
insert into employee values
    (1, 'ahmed', 'ali', 'event manager', '20220301', 25000),
    (2,'mona','hassan','ticket officer','20230615',14000),
    (3, 'omar', 'khaled', 'security lead', '20210910', 16000),
    (4, 'sara', 'mahmoud', 'stage technecian', '20240120', 13000),
    (5, 'youssef', 'adel', 'logistics', '20221105', 15000),
    (6,'nour','samir','receptionst','20250201',11000),
    (7, 'hady', 'fawzy', 'cleaner', '20260901', 9000);

-- speaker (strong entity)
insert into speaker values
    (1, 'karim', 'fathy', 'sofware engineer', 'google', 2010),
    (2, 'hana', 'sayed', 'ai researcher', 'bue', 2015),
    (3, 'tamer', 'nabil', 'doctor', 'cairo university', 2008),
    (4,'rana','fouad','bank manager','cib',2012),
    (5,  'ali', 'hamdy', 'enginer', 'siemens', 2005),
    (6, 'dina', 'magdy', 'startup founder', 'swvl', 2017),
    (7, 'nada', 'kamel', 'data scientist', 'valeo', 2019);

-- band (strong entity)
insert into band values
    (1, 'nile beats', 'rock', 2012, 'hesham ali', '01300000001'),
    (2,'cairo sound','indie',2015,'mahmoud radwan','01300000002'),
    (3, 'red sea crew', 'pop', 2010, 'hany adel', '01300000003'),
    (4,  'desert wind', 'indie', 2018, 'ali fahmy', '01300000004'),
    (5, 'blue notes', 'jazz', 2008, 'amir salah', '01300000005'),
    (6,'night owls','soul',2016,'sherif nour','01300000006');

-- sponsor (strong entity)
insert into sponsor values
    (1,'vodafone','telecom','rana ali','01500000001','www.vodafone.com','vodafone.png'),
    (2, 'pepsi', 'drinks', 'karim nour', '01500000002', 'www.pepsi.com', 'pepsi.png'),
    (3, 'cib', 'banking', 'heba samy', '01500000003', 'www.cib.com', 'cib.png'),
    (4,  'valu', 'fintech', 'amr galal', '01500000004', 'www.valu.com', 'valu.png'),
    (5,'orange','telecom','noha fathy','01500000005','www.orange.com','orange.png'),
    (6, 'juhayna', 'food', 'tarek said', '01500000006', 'www.juhayna.com', 'juhayna.png'),
    (7, 'we', 'telecom', 'dina adel', '01500000007', 'www.te.eg', 'we.png');

-- attendee (strong entity)
insert into attendee values
    (1, 'ali', 'mostafa', 'ali@gmail.com', '20030512', 'b1001', 'qr1001', 'general'),
    (2, 'mariam', 'tamer', 'mariam@gmail.com', '20010930', 'b1002', 'qr1002', 'vip'),
    (3,'hassan','adel','hassan@gmail.com','19980217','b1003','qr1003','general'),
    (4, 'salma', 'yasser', 'salma@gmail.com', '20041108', 'b1004', 'qr1004', 'press'),
    (5, 'mohamed', 'reda', 'mohamed@gmail.com', '19950722', 'b1005', 'qr1005', 'vip'),
    (6, 'laila', 'samy', 'laila@gmail.com', '20020115', 'b1006', 'qr1006', 'general');

-- booking (strong entity)
insert into booking values
    (1, '20261201 14:00', 'regular', 2, 350, 'card', 'paid', 1, 101),
    (2,'20261202 10:00','vip',1,1200,'wallet','paid',2,107),
    (3,  '20261203 18:00', 'regular', 1, 300, 'cash', 'pending', 3, 102),
    (4, '20261204 09:00', 'regular', 3, 150, 'card', 'paid', 4, 113),
    (5, '20261205 21:00', 'vip', 2, 900, 'card', 'paid', 5, 103),
    (6,'20261206 12:00','regular',1,250,'wallet','cancelled',6,108),
    (7, '20261207 11:00', 'regular', 2, 300, 'card', 'paid', 6, 102);

-- vendor (strong entity, superclass)
insert into vendor values
    (1, 'koshary house', 'tarek youssef', '01400000001', 'lic1001', 4.7),
    (2,  'falafel corner', 'mona kamal', '01400000002', 'lic1002', 4.5),
    (3, 'snack stop', 'sherif amin', '01400000003', 'lic1003', 4.1),
    (4,'fan shop','yara hany','01400000004','lic1004',4.3),
    (5, 'grill place', 'adham samir', '01400000005', 'lic1005', 3.9),
    (6, 'merch hub', 'rami aziz', '01400000006', 'lic1006', 4.6),
    (7, 'poster house', 'lina gamal', '01400000007', 'lic1007', 4.0);

-- concert (subclass of event)
insert into concert values
    (101,  'nile beats', 'rock', 1, '20270110 16:00'),
    (102,'red sea crew','rock',1,'20270117 16:00'),
    (103, 'blue notes', 'jazz', 0, '20270205 16:00'),
    (104, 'cairo sound', 'pop', 1, '20270220 16:00'),
    (105, 'desert wind', 'indie', 1, '20270303 16:00'),
    (106,'night owls','soul',0,'20270315 16:00');

-- conference (subclass of event)
insert into conference values
    (107,'software',4,1,'www.techsummit.com','english'),
    (108, 'ai', 3, 1, 'www.aiforum.com', 'english'),
    (109, 'health', 2, 0, null, 'arabic'),
    (110, 'finance', 3, 1, 'www.fintechday.com', 'english'),
    (111,'energy',2,0,null,'arabic'),
    (112, 'startups', 2, 1, 'www.startupday.com', 'english');

-- workshop (subclass of event)
insert into workshop values
    (113,  'beginner', 30, 'ahmed samir', 1),
    (114, 'intermediate', 25, 'mona adel', 1),
    (115, 'beginner', 20, 'karim fouad', 0),
    (116,'beginner',40,'nour hassan',1),
    (117, 'advanced', 15, 'laila mostafa', 1),
    (118, 'beginner', 30, 'omar ali', 1);

-- foodVendor (subclass of vendor)
insert into foodVendor values
    (1,  'egyptian', 'hc2001', 1, 80),
    (2, 'egyptian', 'hc2002', 1, 60),
    (3,'fast food','hc2003',0,90),
    (4, 'snacks', 'hc2004', 0, 50),
    (5, 'grill', 'hc2005', 1, 150),
    (6, 'desserts', 'hc2006', 0, 70);

-- merchVendor (subclass of vendor)
insert into merchVendor values
    (2,  0, 150, 0, 100),
    (3,1,200,0,120),
    (4, 1, 180, 0, 150),
    (5, 0, 220, 0, 80),
    (6, 1, 450, 1, 500),
    (7,0,120,0,800);

-- feedback (weak entity, owner attendee)
insert into feedback values
    (1,1,'summer night',5,'great night','20270111 10:00',1),
    (1, 2, 'summer night', 4, 'sound was loud', '20270112 09:00', 1),
    (2, 1, 'tech summit', 3, 'too crowded', '20270111 09:00', 0),
    (3, 1, 'rock night', 4, 'good band', '20270118 10:00', 1),
    (4,1,'react basics',5,'very usefull','20270111 08:00',1),
    (5, 1, 'jazz night', 4, 'nice music', '20270206 11:00', 1),
    (3, 2, 'jazz night', 2, 'couldnt hear', '20270206 12:00', 0);

-- worksAt (junction: employee - event)
insert into worksAt values
    (1, 101, 'manager', 8),
    (2, 101, 'tickets', 6),
    (3,102,'security',8),
    (4, 103, 'stage', 5),
    (5, 107, 'logistics', 9),
    (6, 113, 'reception', 4);

-- features (junction: conference - speaker)
insert into features values
    (107, 1, 'future of software', '20270110 10:00'),
    (107,6,'building a startup','20270110 14:00'),
    (108, 2, 'ai in dayly life', '20270117 11:00'),
    (109, 3, 'health apps', '20270205 10:00'),
    (110, 4, 'digital payments', '20270220 12:00'),
    (111,5,'solar energy','20270303 10:00'),
    (108, 1, 'cloud and ai', '20270117 11:45');

--performs (junction: concert - band)
insert into performs values
    (101, 2, 1, '20270110 20:00'),
    (101, 1, 2, '20270110 21:30'),
    (102, 3, 1, '20270117 20:00'),
    (103,5,1,'20270205 20:00'),
    (105, 4, 1, '20270303 20:00'),
    (106, 6, 1, '20270315 20:00');

--sponsors (junction: sponsor - event)
insert into sponsors values
    (1, 101, 'gold', 50000),
    (2, 102, 'silver', 20000),
    (3,107,'platinum',100000),
    (4, 110, 'gold', 40000),
    (5, 108, 'bronze', 10000),
    (6, 105, 'silver', 15000);

--rentsStall (junction: vendor - event)
insert into rentsStall values
    (1, 101, 'a1', 2000),
    (2,101,'a2',1500),
    (3, 102, 'b1', 1800),
    (4, 103, 'c1', 1200),
    (5, 105, 'd1', 2500),
    (6,101,'a3',3000),
    (7, 104, 'e1', 1000);

-- venuePhone (multivalued of venue)
insert into venuePhone values
    (1, '01011111111'),
    (1, '01011111112'),
    (2, '01022222222'),
    (3,'01033333333'),
    (5, '01055555555'),
    (6, '01066666666');

-- eventTag (multivalued of event)
insert into eventTag values
    (101, 'music'),
    (101, 'outdoor'),
    (102,'music'),
    (107, 'tech'),
    (108, 'ai'),
    (113, 'coding');

-- employeePhone (multivalued of employee)
insert into employeePhone values
    (1, '01200000001'),
    (1,'01200000011'),
    (2, '01200000002'),
    (3, '01200000003'),
    (4, '01200000004'),
    (6,'01200000006');

-- speakerExpertise (multivalued of speaker)
insert into speakerExpertise values
    (1,'software'),
    (1, 'cloud'),
    (2, 'ai'),
    (3, 'health'),
    (4,'finance'),
    (6, 'startups');

-- bandMember (multivalued of band)
insert into bandMember values
    (1, 'hesham ali'),
    (1, 'kareem adel'),
    (2, 'mahmoud radwan'),
    (3,'hany adel'),
    (5, 'amir salah'),
    (6, 'sherif nour');

-- sponsorSocialLink (multivalued of sponsor)
insert into sponsorSocialLink values
    (1, 'facebook.com/vodafone'),
    (1, 'instagram.com/vodafone'),
    (2,'facebook.com/pepsi'),
    (3, 'facebook.com/cib'),
    (5, 'facebook.com/orange'),
    (6, 'facebook.com/juhayna');

-- attendeePhone (multivalued of attendee)
insert into attendeePhone values
    (1, '01100000001'),
    (1,'01100000011'),
    (2, '01100000002'),
    (3, '01100000003'),
    (4, '01100000004'),
    (6,'01100000006');

-- attendeePastEvent (multivalued of attendee)
insert into attendeePastEvent values
    (1,'cairo jazz fest',2024,5),
    (1, 'tech week', 2025, 4),
    (2, 'rock night', 2025, 3),
    (3, 'book fair', 2024, 4),
    (5,'movie night',2025,5),
    (6, 'food fest', 2025, 4);

-- vendorPaymentMethod (multivalued of vendor)
insert into vendorPaymentMethod values
    (1, 'cash'),
    (1, 'card'),
    (2, 'cash'),
    (3,'card'),
    (6, 'wallet'),
    (7, 'cash');

-- concertOpeningAct (multivalued of concert)
insert into concertOpeningAct values
    (101, 'dj ahmed'),
    (101, 'young voices'),
    (102,'metal kids'),
    (103, 'sax duo'),
    (105, 'street band'),
    (106, 'soul sisters');

-- workshopMaterial (multivalued of workshop)
insert into workshopMaterial values
    (113, 'laptop'),
    (113,'notebook'),
    (114, 'laptop'),
    (115, 'camera'),
    (117, 'sketchbook'),
    (118,'laptop');

-- foodVendorDietaryOption (multivalued of foodVendor)
insert into foodVendorDietaryOption values
    (1,'vegan'),
    (1, 'halal'),
    (2, 'vegan'),
    (3, 'halal'),
    (5,'halal'),
    (6, 'gluten fre');

-- merchVendorProductType (multivalued of merchVendor)
insert into merchVendorProductType values
    (2, 'stickers'),
    (3, 't shirts'),
    (4, 'posters'),
    (6,'t shirts'),
    (6, 'caps'),
    (7, 'posters');

-- feedbackHighlight (multivalued of feedback)
insert into feedbackHighlight values
    (1, 1, 'music'),
    (1, 1, 'lights'),
    (1,2,'speakers'),
    (2, 1, 'food'),
    (4, 1, 'instructor'),
    (5, 1, 'band');

-- ------------------------- OMAR AHMED -------------------------

-- OmarAhmed (Team Leader)
-- ============================================================
-- alters
-- =====================================================
-- first altar checking if the participants is greater than zero
alter table workshop add constraint checkWorkshopMax check (maxParticipants > 0);

-- second alter checking if the skill level is one of the 3 levels
alter table workshop add constraint checkWorkshopSkillLevel check (skillLevel in('intermediate','beginner','advanced'));

-- third checking if there is at least one track in conference
alter table conference add constraint checkConferenceTrack check (trackCount >= 1);

-- fourth adding email attribute to speaker
alter table speaker add email varchar(100);

-- fivth changing the talktitle into varchar(200) 
alter table features alter column talkTitle varchar(200) not null;

-- sixth droping the old fk and adding it again with on delete cascade so if a conference is deleted its talks get deleted too
alter table features drop constraint fkFeaturesConference;
alter table features add constraint fkFeaturesConference foreign key (conferenceId) references conference (eventId) on delete cascade;

-- seventh removing bio from speaker because it is shown on the conference website now
alter table speaker drop column bio;

-- ===========================================================
-- triggers
-- =========================================================
-- talkAudit table saves every talk that someone tries to add and if it was added or rejected
create table talkAudit (
    conferenceId  int,
    speakerId     int,
    talkTitle     varchar(200),
    auditMsg      varchar(50),
    auditDate     datetime
);
GO

-- a speaker cant have more than 2 talks so we dont overload the same speaker
-- when a new talk is added we count the speaker talks and if they are more than 2 we delete the new talk then save what happend in talkAudit
create trigger trgSpeakerMaxTalks
on features
for insert
as
declare @confId int;
declare @speakerId int;
declare @title varchar(200);
declare @msg varchar(50);
select @confId = i.conferenceId from inserted i;
select @speakerId = i.speakerId from inserted i;
select @title = i.talkTitle from inserted i;
if (select count(*) from features where speakerId = @speakerId) > 2
begin
    delete from features where conferenceId = @confId and speakerId = @speakerId;
    select @msg = 'rejected: speaker has 2 talks already';
end
else
    select @msg = 'talk added';
insert into talkAudit values (@confId, @speakerId, @title, @msg, getdate());
print 'trigger executed';
GO

-- testing the trigger
-- rejected because karim fathy has 2 talks already
insert into features values (110, 1, 'cloud payments', '20270220 15:00');
-- added because tamer nabil has 1 talk only
insert into features values (111, 3, 'health and energy', '20270303 14:00');
select * from talkAudit;
GO

-- workshopAudit table saves every change happens on the workshops and their materials
create table workshopAudit (
    eventId    int,
    auditMsg   varchar(100),
    auditDate  datetime
);
GO

-- logs every new material added to a workshop
create trigger trgMaterialInsert
on workshopMaterial
for insert
as
declare @id int;
declare @material varchar(50);
declare @msg varchar(100);
select @id = i.eventId from inserted i;
select @material = i.material from inserted i;
select @msg = 'material added: ' + @material;
insert into workshopAudit values (@id, @msg, getdate());
print 'insert trigger executed';
GO

-- logs every change in the workshop seats with the old and new number
create trigger trgWorkshopUpdate
on workshop
for update
as
declare @id int;
declare @oldMax int;
declare @newMax int;
declare @msg varchar(100);
select @id = i.eventId from inserted i;
select @oldMax = d.maxParticipants from deleted d;
select @newMax = i.maxParticipants from inserted i;
select @msg = 'seats changed from ' + cast(@oldMax as varchar(10)) + ' to ' + cast(@newMax as varchar(10));
insert into workshopAudit values (@id, @msg, getdate());
print 'update trigger executed';
GO

-- logs every material removed from a workshop
create trigger trgMaterialDelete
on workshopMaterial
for delete
as
declare @id int;
declare @material varchar(50);
declare @msg varchar(100);
select @id = d.eventId from deleted d;
select @material = d.material from deleted d;
select @msg = 'material removed: ' + @material;
insert into workshopAudit values (@id, @msg, getdate());
print 'delete trigger executed';
GO

-- testing the triggers
insert into workshopMaterial values (113, 'charger');
update workshop set maxParticipants = 35 where eventId = 113;
delete from workshopMaterial where eventId = 113 and material = 'charger';
select * from workshopAudit;
GO

-- ======================================================
-- queries
-- =======================================================
-- first query get all talks in conferences that has a livestream with the speaker and time so the streaming team know when each talk goes live
select event.title,speaker.fname+' '+speaker.lname as 'speaker fullname'
,speaker.organization,features.talkTitle,features.slotTime 
from conference
join event on conference.eventId  = event.eventId
join features on conference.eventId = features.conferenceId
join speaker on features.speakerId = speaker.speakerId
where conference.hasLivestream =1
order by features.slotTime;

-- second query get the workshops that has no materials yet so we can call the instructor before the workshop
select event.title, workshop.instructorName,event.startDatetime 
from workshop join event on workshop.eventId=event.eventId
left join workshopMaterial on workshop.eventId = workshopMaterial.eventId
where workshopMaterial.material is null;

-- third query count the talks and the different conferences for every speaker and show only the ones with more than one talk so we dont overload the same speaker
select speaker.fname+' '+speaker.lname as 'speaker fullname', count(features.talkTitle) as 'talks', count(distinct features.conferenceId) as 'conferences'
from features right join speaker on features.speakerId = speaker.speakerId
group by speaker.fname, speaker.lname
having count(features.talkTitle) > 1;

-- fourth query show conferences that has no speaker yet and speakers that has no talk yet in one list so we can match them before publishing the program
select event.title, features.talkTitle, speaker.fname+' '+speaker.lname as 'speaker fullname'
from conference join event on conference.eventId = event.eventId
full join features on conference.eventId = features.conferenceId
full join speaker on features.speakerId = speaker.speakerId;

-- fifth query get the talks in the same conference that start less than 60 minutes apart so we can change one of them
select event.title, f1.talkTitle as 'first talk', f2.talkTitle as 'second talk', datediff(minute, f1.slotTime, f2.slotTime) as 'minutes apart'
from features f1
join features f2 on f1.conferenceId = f2.conferenceId
join event on f1.conferenceId = event.eventId
where f1.slotTime < f2.slotTime and datediff(minute, f1.slotTime, f2.slotTime) < 60;

-- sixth query get the workshops that has more seats than the average workshop so we give them bigger rooms
select event.title, workshop.maxParticipants
from workshop join event on workshop.eventId = event.eventId
where workshop.maxParticipants > (select avg(maxParticipants) from workshop);

-- seventh query get the smallest and the biggest number of seats in the beginner workshops that has basics in their name so we book rooms that fit them
select min(workshop.maxParticipants) as 'smallest workshop', max(workshop.maxParticipants) as 'biggest workshop'
from workshop join event on workshop.eventId = event.eventId
where event.title like '%basics%';

-- ------------------------- YOUSSEF HANI -------------------------

--Youssef Hani
----------------------------------------------------------------------
-- 1- Payment Receipts: The goal is to list of completed ticket payments to issue invoices, for the finance employees
----------------------------------------------------------------------

SELECT
    a.fname + ' ' + a.lname AS 'Full name',
    e.title AS [Event title],
    b.tier,
    b.quantity * b.unitPrice AS 'Total Paid'
FROM booking b
JOIN attendee a ON b.attendeeId = a.attendeeId
JOIN event e ON b.eventId = e.eventId
WHERE b.status = 'paid'
ORDER BY [Total Paid] DESC;

----------------------------------------------------------------------
-- 2- Feedback Reminders: Marketing wants to email attendees who actually paid for a ticket and attended an event, 
---but haven't submitted any feedback yet, so they can send a reminder, so they make a feedback.
----------------------------------------------------------------------

SELECT
    a.attendeeId,
    a.fname,
    a.lname,
    a.email
FROM attendee a
WHERE EXISTS (
    SELECT *
    FROM booking b
    WHERE b.attendeeId = a.attendeeId
      AND b.status = 'paid'
)
AND NOT EXISTS (
    SELECT *
    FROM feedback f
    WHERE f.attendeeId = a.attendeeId
);

----------------------------------------------------------------------
-- 3- Events Needing Improvement: Event organizers want to spot underperforming events by checking how many reviews each event got, 
-- its average rating, and how many attendees would recommend it, focusing only on events averaging below
----------------------------------------------------------------------

SELECT
    e.eventId,
    e.title AS 'Event Title',
    COUNT(f.feedbackNo) AS 'Review Count',
    AVG(CAST(f.rating AS DECIMAL(4,2))) AS 'Average Rating',
    SUM(CASE WHEN f.wouldRecommend = 1 THEN 1 ELSE 0 END) AS 'Recommended Count'
FROM event e
JOIN feedback f ON e.title = f.eventTitle
GROUP BY e.eventId, e.title
HAVING AVG(CAST(f.rating AS DECIMAL(4,2))) < 4
ORDER BY [Average Rating] ASC;

-----------------------------------------------------------------------
-- 4- Payment Follow-Up: The operations team needs to follow up on 'pending' bookings made within a given date window and get each attendee's phone number,
--while still including attendees without a phone number so the team can reach out by email instead.
----------------------------------------------------------------------
SELECT
    a.attendeeId,
    a.fname + ' ' + a.lname AS 'Full name',
    a.email,
    b.bookingId,
    b.bookingDate,
    b.status,
    ap.phone
FROM booking b
JOIN attendee a ON b.attendeeId = a.attendeeId
LEFT JOIN attendeePhone ap ON a.attendeeId = ap.attendeeId
WHERE b.status = 'pending'
  AND b.bookingDate >= '2026-12-01 00:00:00'
  AND b.bookingDate <  '2026-12-08 00:00:00'
ORDER BY b.bookingDate, a.attendeeId;

-----------------------------------------------------------------------
-- 5- Group Discount: The goal is to find pairs of attendees who booked the same event and ticket tier (without cancelling) 
---so they can offer both a group discount on future bookings.
----------------------------------------------------------------------
SELECT
    e.eventId,
    title AS 'Event Title',
    b1.tier AS 'Tier',
    a1.attendeeId AS 'Attendee 1 ID',
    a1.fname + ' ' + a1.lname AS 'Attendee 1 Name',
    a2.attendeeId AS 'Attendee 2 ID',
    a2.fname + ' ' + a2.lname AS 'Attendee 2 Name'
FROM booking b1
JOIN booking b2
    ON b1.eventId = b2.eventId
   AND b1.tier = b2.tier
   AND b1.attendeeId < b2.attendeeId
JOIN attendee a1 ON b1.attendeeId = a1.attendeeId
JOIN attendee a2 ON b2.attendeeId = a2.attendeeId
JOIN event e ON b1.eventId = e.eventId
WHERE b1.status != 'cancelled'
  AND b2.status != 'cancelled'
ORDER BY e.eventId, b1.tier, a1.attendeeId, a2.attendeeId;

------------------------------------------------------------------------
-- ALTERS --
------------------------------------------------------------------------
-- 1- To check for the access level and prevent unwanted values
ALTER TABLE attendee
ADD CONSTRAINT chkAttendeeAccessLevel
CHECK (accessLevel IN ('general', 'vip', 'press'));

-------------------------------------------------------------------------
-- 2-To make the phone field hold more numbers
ALTER TABLE attendeePhone
ALTER COLUMN phone VARCHAR(25) NOT NULL;

-------------------------------------------------------------------------
-- 3- To limit the rating from 1 to 5 only 
ALTER TABLE attendeePastEvent
ADD CONSTRAINT checkPastEventRating
CHECK (rating BETWEEN 1 AND 5);
-------------------------------------------------------------------------
-- 4- To make sure that the quanitity isn't below 0 and cheking the status and preventing invalid inputs
ALTER TABLE booking
ADD CONSTRAINT checkBookingQuantity
CHECK (quantity > 0);

ALTER TABLE booking
ADD CONSTRAINT checkBookingStatus
CHECK (status IN ('pending', 'paid', 'cancelled'));
-------------------------------------------------------------------------
-- 5- To limit the rating between 1 and 5 for the feedback
ALTER TABLE feedback
ADD CONSTRAINT checkFeedbackRating
CHECK (rating BETWEEN 1 AND 5);
-------------------------------------------------------------------------
-- 6- To increase the length of the feedback so the user comment freely
ALTER TABLE feedbackHighlight
ALTER COLUMN highlight VARCHAR(100) NOT NULL;
-------------------------------------------------------------------------
-- TRIGGERS --
-------------------------------------------------------------------------
CREATE TABLE Auditing
(
    Table_name VARCHAR(50),
    Record_id INT,
    Audit_msg VARCHAR(100),
    Audit_date DATE
);
GO

----------------------------------------------------------------------
-- 1. attendee (FOR INSERT)
----------------------------------------------------------------------
CREATE TRIGGER trg_attendee_insert
ON attendee
FOR INSERT
AS
declare @id INT;
declare @fname VARCHAR(50);
declare @lname VARCHAR(50);
declare @msg VARCHAR(100);
select @id = i.attendeeId from inserted i;
select @fname = i.fname from inserted i;
select @lname = i.lname from inserted i;
select @msg = 'Insert trigger executed for ' + @fname + ' ' + @lname;
INSERT INTO Auditing
VALUES ('attendee', @id, @msg, getdate());
PRINT 'Trigger successfully executed'
GO

----------------------------------------------------------------------
-- 2. attendee (FOR UPDATE)
----------------------------------------------------------------------
CREATE TRIGGER trg_attendee_update
ON attendee
FOR UPDATE
AS
declare @id INT;
declare @fname VARCHAR(50);
declare @lname VARCHAR(50);
declare @accessLevel VARCHAR(20);
declare @msg VARCHAR(100);
select @id = i.attendeeId from inserted i;
select @fname = i.fname from inserted i;
select @lname = i.lname from inserted i;
select @accessLevel = i.accessLevel from inserted i;
select @msg = 'Update trigger executed for ' + @fname + ' ' + @lname + ' (' + ISNULL(@accessLevel, 'none') + ')';
INSERT INTO Auditing
VALUES ('attendee', @id, @msg, getdate());
PRINT 'Trigger successfully executed'
GO
----------------------------------------------------------------------
-- 3. attendee (FOR DELETE)
----------------------------------------------------------------------
CREATE TRIGGER trg_attendee_delete
ON attendee
FOR DELETE
AS
declare @id INT;
declare @fname VARCHAR(50);
declare @lname VARCHAR(50);
declare @msg VARCHAR(100);
select @id = d.attendeeId from deleted d;
select @fname = d.fname from deleted d;
select @lname = d.lname from deleted d;
select @msg = 'Delete trigger executed for ' + @fname + ' ' + @lname;
INSERT INTO Auditing
VALUES ('attendee', @id, @msg, getdate());
PRINT 'Trigger successfully executed'
GO
----------------------------------------------------------------------
-- 4. attendeePhone (FOR INSERT)
----------------------------------------------------------------------
CREATE TRIGGER trg_attendeePhone_insert
ON attendeePhone
FOR INSERT
AS
declare @id INT;
declare @phone VARCHAR(25);
declare @msg VARCHAR(100);
select @id = i.attendeeId from inserted i;
select @phone = i.phone from inserted i;
select @msg = 'Insert trigger executed with phone ' + @phone;
INSERT INTO Auditing
VALUES ('attendeePhone', @id, @msg, getdate());
PRINT 'Trigger successfully executed'
GO

----------------------------------------------------------------------
-- 5. attendeePastEvent (FOR DELETE)
----------------------------------------------------------------------
CREATE TRIGGER trg_attendeePastEvent_delete
ON attendeePastEvent
FOR DELETE
AS
declare @id INT;
declare @event VARCHAR(100);
declare @msg VARCHAR(100);
select @id = d.attendeeId from deleted d;
select @event = d.eventName from deleted d;
select @msg = 'Delete trigger executed for ' + @event;
INSERT INTO Auditing
VALUES ('attendeePastEvent', @id, @msg, getdate());
PRINT 'Trigger successfully executed'
GO

----------------------------------------------------------------------
-- 6. booking (FOR UPDATE)
----------------------------------------------------------------------
CREATE TRIGGER trg_booking_update
ON booking
FOR UPDATE
AS
declare @id INT;
declare @status VARCHAR(20);
declare @msg VARCHAR(100);
select @id = i.bookingId from inserted i;
select @status = i.status from inserted i;
select @msg = 'Update trigger executed; status: ' + @status;
INSERT INTO Auditing
VALUES ('booking', @id, @msg, getdate());
PRINT 'Trigger successfully executed'
GO

----------------------------------------------------------------------
-- 7. feedback (FOR INSERT)
----------------------------------------------------------------------
CREATE TRIGGER trg_feedback_insert
ON feedback
FOR INSERT
AS
declare @id INT;
declare @rating INT;
declare @msg VARCHAR(100);
select @id = i.attendeeId from inserted i;
select @rating = i.rating from inserted i;
select @msg = 'Insert trigger executed; rating: ' + CAST(@rating AS VARCHAR(10));
INSERT INTO Auditing
VALUES ('feedback', @id, @msg, getdate());
PRINT 'Trigger successfully executed'
GO

----------------------------------------------------------------------
-- 8. feedbackHighlight (FOR INSERT)
----------------------------------------------------------------------
CREATE TRIGGER trg_feedbackHighlight_insert
ON feedbackHighlight
FOR INSERT
AS
declare @id INT;
declare @highlight VARCHAR(100);
declare @msg VARCHAR(100);
select @id = i.attendeeId from inserted i;
select @highlight = i.highlight from inserted i;
select @msg = 'Insert trigger executed; highlight: ' + @highlight;
INSERT INTO Auditing
VALUES ('feedbackHighlight', @id, @msg, getdate());
PRINT 'Trigger successfully executed'
GO
----------------------------------------------------------------------
-- For testing Triggers
----------------------------------------------------------------------
-- Insert test
INSERT INTO attendee (attendeeId, fname, lname, email, badgeNo, accessLevel)
VALUES (10, 'omar', 'hassan', 'omar@gmail.com', 'b1010', 'general');
-- Update test
UPDATE attendee
SET accessLevel = 'vip'
WHERE attendeeId = 10;
-- DELETE test
DELETE FROM attendeePastEvent WHERE attendeeId = 10;
DELETE FROM attendee
WHERE attendeeId = 10;
-----------------------------------------------------------------------

-- ------------------------- MUSTAFA MOHAMED -------------------------

/* =========================
			Mustafa
   ========================= */
/* =========================
   ALTER TABLES
   ========================= */

-- 1. Increase the size of the manager phone number
ALTER TABLE band
ALTER COLUMN managerPhone VARCHAR(25) NULL;


-- 2. Make sure that the set order is always greater than zero
ALTER TABLE performs
ADD CONSTRAINT check_set_order CHECK (setOrder > 0);


-- 3. Drop the old foreign key constraint
ALTER TABLE performs
DROP CONSTRAINT fkPerformsConcert;


-- 4. Add the foreign key again with ON DELETE CASCADE
ALTER TABLE performs
ADD CONSTRAINT fkPerformsConcert
FOREIGN KEY (concertId) REFERENCES concert(eventId)
ON DELETE CASCADE;


-- 5. Make sure that the sponsorship amount is greater than zero
ALTER TABLE sponsors
ADD CONSTRAINT check_sponsorship_amount CHECK (amount > 0);


-- Query One
SELECT
    event.title,
    venue.name,
    band.bandName,
    band.genre,
    performs.setOrder,
    performs.setTime
FROM concert, event, venue, performs, band
WHERE concert.eventId = event.eventId
AND event.venueId = venue.venueId
AND concert.eventId = performs.concertId
AND performs.bandId = band.bandId
ORDER BY event.title, performs.setOrder;


-- Query Two
SELECT
    event.eventId,
    event.title,
    concert.genre,
    event.startDatetime
FROM concert
JOIN event
ON concert.eventId = event.eventId
LEFT OUTER JOIN performs
ON concert.eventId = performs.concertId
WHERE performs.bandId IS NULL;


-- Query Three
SELECT
    sponsor.sponsorId,
    sponsor.companyName,
    COUNT(sponsors.eventId) AS NumberOfEvents,
    ISNULL(SUM(sponsors.amount), 0) AS TotalAmount
FROM sponsors
RIGHT OUTER JOIN sponsor
ON sponsor.sponsorId = sponsors.sponsorId
GROUP BY sponsor.sponsorId, sponsor.companyName
HAVING ISNULL(SUM(sponsors.amount), 0) > 20000
ORDER BY TotalAmount DESC;


-- Query Four
SELECT
    band.bandId,
    band.bandName,
    band.genre,
    bandMember.memberName
FROM band
FULL OUTER JOIN bandMember
ON band.bandId = bandMember.bandId
WHERE band.genre IN ('rock', 'jazz', 'indie')
ORDER BY band.bandName;


-- Query Five
SELECT
    event.title,
    band1.bandName AS FirstBand,
    band2.bandName AS SecondBand,
    performs1.setTime AS FirstSetTime,
    performs2.setTime AS SecondSetTime
FROM performs performs1,
     performs performs2,
     event,
     band band1,
     band band2
WHERE performs1.concertId = performs2.concertId
AND performs1.bandId = band1.bandId
AND performs2.bandId = band2.bandId
AND performs1.concertId = event.eventId
AND performs1.setTime < performs2.setTime
AND DATEDIFF(MINUTE, performs1.setTime, performs2.setTime) < 120
ORDER BY event.title;


-- Query Six
SELECT DISTINCT
    sponsor.sponsorId,
    sponsor.companyName,
    sponsors.amount,
    sponsors.package
FROM sponsor, sponsors, concert
WHERE sponsor.sponsorId = sponsors.sponsorId
AND sponsors.eventId = concert.eventId
AND sponsors.amount >
(
    SELECT AVG(amount)
    FROM sponsors
)
ORDER BY sponsors.amount DESC;

-- Update and Delete
-- valu upgraded its fintech day deal to platinum and paid 20% more
UPDATE sponsors
SET package = 'platinum', amount = amount * 1.2
WHERE sponsorId = 4 AND eventId = 110;

-- vodafone closed its instagram page
DELETE FROM sponsorSocialLink
WHERE sponsorId = 1 AND socialLink = 'instagram.com/vodafone';

-- Create Band Audit Table

CREATE TABLE bandAudit
(
    bandId INT,
    bandName VARCHAR(60),
    genre VARCHAR(30),
    formedYear INT,
    managerName VARCHAR(60),
    managerPhone VARCHAR(25),
    Audit_msg VARCHAR(50),
    Audit_date DATETIME
);
GO

CREATE TRIGGER Trig_Band
ON band
FOR INSERT
AS
    INSERT INTO bandAudit
    SELECT
        i.bandId,
        i.bandName,
        i.genre,
        i.formedYear,
        i.managerName,
        i.managerPhone,
        'New band added',
        GETDATE()
    FROM inserted i;

    PRINT 'Trigger successfully executed'
GO

-- testing the trigger
INSERT INTO band VALUES (7, 'sun riders', 'rock', 2020, 'ali omar', '01300000007');
SELECT * FROM bandAudit;

-- ------------------------- MOHAMED KAREEM -------------------------

-- QUERY 1: VENUE SCHEDULE
-- Scenario: For venues in Cairo, show each event’s title, type, venue, hall, start time and duration in hours, ordered by start time.

SELECT e.eventId, e.title, e.eventType,
       v.name AS venueName, h.hallName,
       e.startDatetime,
       DATEDIFF(MINUTE, e.startDatetime, e.endDatetime) / 60.0
           AS durationHours
FROM event e
JOIN venue v ON e.venueId = v.venueId
JOIN venueHall h ON e.venueId = h.venueId
                AND e.hallNo = h.hallNo
WHERE v.city = 'cairo'
ORDER BY e.startDatetime;
GO

-- QUERY 2: EVENTS NOT READY FOR SALE
-- Scenario: Find events that have no ticket tiers in EVENT_TICKET_TYPE, so tickets cannot be offered yet.
SELECT e.eventId, e.title, e.eventType, e.startDatetime
FROM event e
WHERE NOT EXISTS (
    SELECT *
    FROM eventTicketType t
    WHERE t.eventId = e.eventId
)
ORDER BY e.startDatetime;
GO

-- QUERY 3: UNDERUSED HALLS
-- Scenario: Show halls with fewer than two events, including halls with no events at all.
SELECT v.name AS venueName, h.hallNo, h.hallName,
       COUNT(e.eventId) AS eventCount
FROM venueHall h
JOIN venue v ON h.venueId = v.venueId
LEFT JOIN event e ON h.venueId = e.venueId
             AND h.hallNo = e.hallNo
GROUP BY h.venueId, v.name, h.hallNo, h.hallName
HAVING COUNT(e.eventId) < 2
ORDER BY eventCount, v.name;
GO

-- QUERY 4: BUSY DAYS
-- Scenario: Find pairs of different events at the same venue with overlapping times, so parking and security can prepare. Events in different halls may still overlap at the venue level.
SELECT v.name AS venueName,
       a.title AS firstEvent, a.hallNo AS firstHall,
       a.startDatetime AS firstStart,
       a.endDatetime AS firstEnd,
       b.title AS secondEvent, b.hallNo AS secondHall,
       b.startDatetime AS secondStart,
       b.endDatetime AS secondEnd
FROM event a
JOIN event b ON a.venueId = b.venueId
        AND a.eventId < b.eventId
        AND a.startDatetime < b.endDatetime
        AND b.startDatetime < a.endDatetime
JOIN venue v ON a.venueId = v.venueId
ORDER BY v.name, a.startDatetime;
GO

-- QUERY 5: UNDERSTAFFED EVENTS
-- Scenario: Find events with a total number of assigned staff-shift hours below the average total staff-shift hours per event; an event with no assigned staff has 0 hours.
SELECT e.eventId, e.title,
       SUM(ISNULL(w.shiftHours, 0)) AS totalShiftHours
FROM event e
LEFT JOIN worksAt w ON e.eventId = w.eventId
GROUP BY e.eventId, e.title
HAVING SUM(ISNULL(w.shiftHours, 0)) <
     (SELECT ISNULL(SUM(shiftHours), 0) * 1.0
      FROM worksAt) / (SELECT COUNT(*) FROM event)
ORDER BY totalShiftHours, e.title;
GO

--Mohamed Kareem Alter and Trigger--

ALTER TABLE venue
ADD CONSTRAINT CK_MK_VenueCapacity
CHECK (totalCapacity > 0);

ALTER TABLE venueHall
ADD CONSTRAINT CK_MK_HallCapacity
CHECK (capacity > 0);

ALTER TABLE event
ADD CONSTRAINT CK_MK_EventTime
CHECK (endDatetime > startDatetime);

ALTER TABLE employee
ADD CONSTRAINT CK_MK_EmployeeSalary
CHECK (salary >= 0);

ALTER TABLE worksAt
ADD CONSTRAINT CK_MK_WorkShiftHours
CHECK (shiftHours > 0 AND shiftHours <= 12);
GO


IF OBJECT_ID('dbo.trg_MK_PreventHallOverlap', 'TR') IS NOT NULL
    DROP TRIGGER dbo.trg_MK_PreventHallOverlap;
GO

-- Prevent two events from using the SAME HALL at overlapping times.
-- Different halls at the same venue are allowed to host events simultaneously.
CREATE TRIGGER dbo.trg_MK_PreventHallOverlap
ON dbo.event
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN dbo.event e
            ON i.venueId = e.venueId
           AND i.hallNo = e.hallNo
           AND i.eventId <> e.eventId
        WHERE i.startDatetime < e.endDatetime
          AND e.startDatetime < i.endDatetime
    )
    BEGIN
        RAISERROR ('This hall is already booked at this time.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO

-- TRIGGER TEST (run these commented statements separately in SSMS)
-- Test 1: This event overlaps event 101 in Cairo Hall, hall 1.
-- EXPECTED: An error appears and event 120 is NOT inserted.
-- INSERT INTO event (eventId, title, eventType, startDatetime, endDatetime, venueId, hallNo)
-- VALUES (120, 'overlap test', 'concert', '20270110 21:00', '20270110 22:00', 1, 1);
-- SELECT * FROM event WHERE eventId = 120;

-- Test 2: This event uses a free time in the same hall.
-- EXPECTED: Insert succeeds. Remove the test record afterwards.
-- INSERT INTO event (eventId, title, eventType, startDatetime, endDatetime, venueId, hallNo)
-- VALUES (121, 'free hall test', 'concert', '20270111 12:00', '20270111 14:00', 1, 1);
-- SELECT * FROM event WHERE eventId = 121;
-- DELETE FROM event WHERE eventId = 121;
GO

-- ------------------------- SAIF ELDIN -------------------------

-- ------------------------- ALTERS -------------------------

-- 1. rating must stay between 0 and 5
ALTER TABLE vendor ADD CONSTRAINT CK_S_VendorRating
    CHECK (rating BETWEEN 0 AND 5);

-- 2. a stall fee must be positive
ALTER TABLE rentsStall ADD CONSTRAINT CK_S_StallFee
    CHECK (fee > 0);

-- 3. an average meal price cannot be negative
ALTER TABLE foodVendor ADD CONSTRAINT CK_S_MealPrice
    CHECK (avgMealPrice >= 0);

-- 4. stock units cannot be negative
ALTER TABLE merchVendor ADD CONSTRAINT CK_S_StockUnits
    CHECK (stockUnits >= 0);

-- 5. a phone number needs more than 20 characters
ALTER TABLE vendor ALTER COLUMN contactPhone VARCHAR(25);

-- ------------------------- QUERIES -------------------------

-- QUERY 1: FLOOR PLAN
-- Vendor name, stall number, event title, event date and fee for vendors rated 4 or more, highest fee first.
SELECT v.companyName, r.stallNo, e.title, e.startDatetime, r.fee
FROM vendor v
JOIN rentsStall r ON r.vendorId = v.vendorId
JOIN event      e ON e.eventId  = r.eventId
WHERE v.rating >= 4
ORDER BY r.fee DESC;

-- QUERY 2: PAYOUT PROBLEMS
-- Vendors with no payment method recorded. They cannot be paid or take cashless orders until it is fixed.
SELECT v.vendorId, v.companyName, v.contactName
FROM vendor v
LEFT JOIN vendorPaymentMethod p ON p.vendorId = v.vendorId
WHERE p.vendorId IS NULL
ORDER BY v.vendorId;

-- QUERY 3: STALL INCOME
-- Number of stalls and total stall fees for every event, including events with no vendors, showing only events earning more than 2000.
SELECT e.eventId, e.title,
       COUNT(r.vendorId) AS stallCount,
       SUM(r.fee)        AS totalFees
FROM event e
LEFT JOIN rentsStall r ON r.eventId = e.eventId
GROUP BY e.eventId, e.title
HAVING SUM(r.fee) > 2000
ORDER BY totalFees DESC;

-- QUERY 4: ZONE PLANNING
-- Food vendors and merch vendors side by side, showing who is food only, merch only, or both.
SELECT v.vendorId, v.companyName,
       CASE WHEN f.vendorId IS NOT NULL AND m.vendorId IS NOT NULL THEN 'both'
            WHEN f.vendorId IS NOT NULL THEN 'food only'
            ELSE 'merch only' END AS vendorType,
       f.cuisine, m.isOfficialMerch
FROM vendor v
LEFT JOIN foodVendor  f ON f.vendorId = v.vendorId
LEFT JOIN merchVendor m ON m.vendorId = v.vendorId
WHERE f.vendorId IS NOT NULL OR m.vendorId IS NOT NULL
ORDER BY vendorType, v.vendorId;

-- QUERY 5: COMPETITION CHECK
-- Pairs of food vendors with the same cuisine at the same event, so organizers avoid placing competitors together.
SELECT e.eventId, e.title, f1.cuisine,
       v1.companyName AS vendor1, r1.stallNo AS stall1,
       v2.companyName AS vendor2, r2.stallNo AS stall2
FROM foodVendor f1
JOIN foodVendor  f2 ON f1.cuisine = f2.cuisine AND f1.vendorId < f2.vendorId
JOIN rentsStall  r1 ON r1.vendorId = f1.vendorId
JOIN rentsStall  r2 ON r2.vendorId = f2.vendorId AND r2.eventId = r1.eventId
JOIN vendor v1 ON v1.vendorId = f1.vendorId
JOIN vendor v2 ON v2.vendorId = f2.vendorId
JOIN event  e  ON e.eventId   = r1.eventId
ORDER BY e.eventId, f1.cuisine;

-- QUERY 6: AFFORDABLE VEGAN OPTIONS
-- Food vendors that offer a vegan option and whose average meal price is below the average of all food vendors.
SELECT v.vendorId, v.companyName, f.cuisine, f.avgMealPrice
FROM foodVendor f
JOIN vendor v ON v.vendorId = f.vendorId
JOIN foodVendorDietaryOption d ON d.vendorId = f.vendorId
WHERE d.dietaryOption = 'vegan'
  AND f.avgMealPrice < (SELECT AVG(avgMealPrice) FROM foodVendor)
ORDER BY f.avgMealPrice;

GO

-- ------------------------- TRIGGER -------------------------

-- Blocks renting a stall for an event that has already ended.
CREATE TRIGGER trg_S_NoStallAfterEvent
ON rentsStall
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN event e ON e.eventId = i.eventId
        WHERE e.endDatetime < GETDATE()
    )
    BEGIN
        PRINT 'This event has already ended, so no stall can be rented for it.';
        ROLLBACK TRANSACTION;
    END
END;
GO

-- testing the trigger
-- an event that already ended in 2025
INSERT INTO event VALUES (119, 'old fair', 'concert', '20250101 20:00', '20250101 23:00', 6, 1);
-- rejected because old fair has already ended
INSERT INTO rentsStall VALUES (1, 119, 'z1', 500);
GO

-- no stall was added for old fair
SELECT * FROM rentsStall WHERE eventId = 119;
GO

-- ------------------------- VIEWS -------------------------

-- omar: every conference talk with its speaker and time
create view vwConferenceTalks as
select event.title, speaker.fname + ' ' + speaker.lname as speakerName, features.talkTitle, features.slotTime
from features
join event on features.conferenceId = event.eventId
join speaker on features.speakerId = speaker.speakerId;
GO

-- youssef: every paid booking with the attendee and the total paid
create view vwPaidBookings as
select attendee.fname + ' ' + attendee.lname as attendeeName, event.title, booking.tier, booking.quantity * booking.unitPrice as totalPaid
from booking
join attendee on booking.attendeeId = attendee.attendeeId
join event on booking.eventId = event.eventId
where booking.status = 'paid';
GO

-- mohamed: every event with its venue and hall
create view vwEventSchedule as
select event.title, event.eventType, venue.name as venueName, venueHall.hallName, event.startDatetime, event.endDatetime
from event
join venue on event.venueId = venue.venueId
join venueHall on event.venueId = venueHall.venueId and event.hallNo = venueHall.hallNo;
GO

-- saif: every rented stall with its vendor and event
create view vwVendorStalls as
select vendor.companyName, event.title, rentsStall.stallNo, rentsStall.fee
from rentsStall
join vendor on rentsStall.vendorId = vendor.vendorId
join event on rentsStall.eventId = event.eventId;
GO

-- mustafa: the running order of every concert
create view vwConcertLineup as
select event.title, band.bandName, performs.setOrder, performs.setTime
from performs
join event on performs.concertId = event.eventId
join band on performs.bandId = band.bandId;
GO

-- testing the views
select * from vwConferenceTalks order by slotTime;
select * from vwPaidBookings order by totalPaid desc;
select * from vwEventSchedule order by startDatetime;
select * from vwVendorStalls order by fee desc;
select * from vwConcertLineup order by title, setOrder;
GO
