CREATE DATABASE AI_FreelancingDB;
GO

USE AI_FreelancingDB;
GO

-- Freelancer Table Creation

CREATE TABLE Freelancer(
FreelancerID INT PRIMARY KEY IDENTITY(245,1),
FullName NVARCHAR(100) NOT NULL,
Email NVARCHAR(100) NOT NULL UNIQUE,
Phone NVARCHAR(20) NOT NULL,
Location NVARCHAR(100) NOT NULL,
Bio NVARCHAR(600) NOT NULL,
JoinDate DATE NOT NULL DEFAULT GETDATE(),
AccountStatus NVARCHAR(20) NOT NULL DEFAULT'active'
);

-- Client Table Creation

CREATE TABLE Client(
ClientID INT PRIMARY KEY IDENTITY(345,1),
ClientName NVARCHAR(100) NOT NULL,
Email NVARCHAR(100) NOT NULL UNIQUE,
Phone NVARCHAR(20) NOT NULL,
OrganizationName NVARCHAR(150) NOT NULL,
Location NVARCHAR(100) NOT NULL,
JoinDate DATE NOT NULL DEFAULT GETDATE(),
AccountStatus NVARCHAR(20) NOT NULL DEFAULT'active'
);

-- AISkill Table Creation

CREATE TABLE AISkill(
SkillID INT PRIMARY KEY IDENTITY(402,1),
SkillName NVARCHAR(100) UNIQUE NOT NULL,
SkillCategory NVARCHAR(100) NOT NULL,
Description NVARCHAR(300) NOT NULL
);

-- FreelancerSkill Table Creation

CREATE TABLE FreelancerSkill(
FreelancerSkillID INT PRIMARY KEY IDENTITY(205,1),
FreelancerID INT NOT NULL,
SkillID INT NOT NULL,
ExperienceYears DECIMAL(4,1) NOT NULL DEFAULT 0,

FOREIGN KEY (FreelancerID)
REFERENCES Freelancer(FreelancerID),

FOREIGN KEY (SkillID)
REFERENCES AISkill(SkillID),

UNIQUE (FreelancerID, SkillID),
CHECK (ExperienceYears >= 0)
);

-- AIService Table Creation

CREATE TABLE AIService(
ServiceID INT PRIMARY KEY IDENTITY(300,1),
ServiceName NVARCHAR(100) UNIQUE NOT NULL,
Description NVARCHAR(300) NOT NULL,
ServiceCategory NVARCHAR(100) NOT NULL

);

-- FreelancerService Table Creation

CREATE TABLE FreelancerService(
FreelancerServiceID INT PRIMARY KEY IDENTITY(120,1),
FreelancerID INT NOT NULL,
ServiceID INT NOT NULL,
StartingPrice DECIMAL(10,2) NOT NULL,

FOREIGN KEY (FreelancerID)
REFERENCES Freelancer(FreelancerID),

FOREIGN KEY (ServiceID)
REFERENCES AIService(ServiceID),
UNIQUE (FreelancerID, ServiceID),
CHECK (StartingPrice >= 0)
);

-- Project Table Creation

CREATE TABLE Project(
ProjectID INT PRIMARY KEY IDENTITY(120,1),
ClientID INT NOT NULL,
ServiceID INT NOT NULL,
ProjectTitle NVARCHAR(150) NOT NULL,
ProjectDescription NVARCHAR(1000) NOT NULL,
Budget DECIMAL(12,2) NOT NULL,
PostedDate DATE NOT NULL,
Deadline DATE NOT NULL,
ProjectStatus  NVARCHAR(30) NOT NULL DEFAULT'open',

FOREIGN KEY (ClientID)
REFERENCES Client(ClientID),

FOREIGN KEY (ServiceID)
REFERENCES AIService(ServiceID),
CHECK (Budget >= 0),
CHECK (Deadline >= PostedDate),
CHECK (ProjectStatus IN ('Open', 'In Progress', 'Completed', 'Cancelled'))
);

-- ProjectRequirement Table Creation

CREATE TABLE ProjectRequirement(
RequirementID INT PRIMARY KEY IDENTITY(140,1),
ProjectID INT NOT NULL,
SkillID INT NOT NULL,
RequiredLevel NVARCHAR(130) NOT NULL,

FOREIGN KEY (ProjectID)
REFERENCES Project(ProjectID),

FOREIGN KEY (SkillID)
REFERENCES AISkill(SkillID),
CHECK (RequiredLevel IN ('Beginner', 'Intermediate', 'Advanced', 'Expert'))
);

-- Proposal Table Creation

CREATE TABLE Proposal(
ProposalID INT PRIMARY KEY IDENTITY(120,1),
ProjectID INT NOT NULL,
FreelancerID INT NOT NULL,
ProposedAmount DECIMAL(12,2) NOT NULL,
EstimatedDays INT NOT NULL,
ProposalMessage NVARCHAR(1000) NOT NULL,
SubmissionDate DATE NOT NULL,
ProposalStatus NVARCHAR(100) NOT NULL DEFAULT'pending',

FOREIGN KEY (ProjectID)
REFERENCES Project(ProjectID),

FOREIGN KEY (FreelancerID)
REFERENCES Freelancer(FreelancerID),
CHECK (ProposedAmount > 0),
CHECK (EstimatedDays > 0),
CHECK (ProposalStatus IN ('Pending', 'Accepted', 'Rejected', 'Withdrawn'))
);

-- Assignment Table Creation

CREATE TABLE Assignment(
AssignmentID INT PRIMARY KEY IDENTITY(120,1),
ProposalID INT NOT NULL UNIQUE,
AssignedDate DATE NOT NULL,
AssignmentStatus NVARCHAR(20) NOT NULL,

FOREIGN KEY (ProposalID)
REFERENCES Proposal(ProposalID),
CHECK (AssignmentStatus IN ('In Progress', 'Completed', 'Cancelled'))
);

-- Payment Table Creation

CREATE TABLE Payment(
PaymentID INT PRIMARY KEY IDENTITY(225,1),
AssignmentID INT NOT NULL,
Amount DECIMAL(12,2) NOT NULL,
PaymentDate DATE,
PaymentMethod NVARCHAR(30),
PaymentStatus NVARCHAR(20) NOT NULL,
TransactionReference NVARCHAR(100),

FOREIGN KEY (AssignmentID)
REFERENCES Assignment(AssignmentID),
CHECK (Amount >= 0),
CHECK (PaymentStatus IN ('Pending', 'Paid', 'Failed', 'Refunded'))
);

-- Review Table Creation

CREATE TABLE Review(
ReviewID INT PRIMARY KEY IDENTITY(148,1),
AssignmentID INT NOT NULL,
ReviewerType NVARCHAR(20) NOT NULL,
Rating INT NOT NULL,
Comment NVARCHAR(500) NOT NULL,
ReviewDate DATE NOT NULL, 

FOREIGN KEY (AssignmentID)
REFERENCES Assignment(AssignmentID),
CHECK (Rating BETWEEN 1 AND 5),
CHECK (ReviewerType IN ('Client', 'Freelancer'))
);
