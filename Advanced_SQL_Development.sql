USE AI_FreelancingDB;
GO

--Auto update proposal
CREATE OR ALTER TRIGGER T_AfterAssignmentInsert
ON Assignment
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE p
    SET p.ProposalStatus = 'Accepted'
    FROM Proposal p
    INNER JOIN inserted i ON p.ProposalID = i.ProposalID;

    UPDATE pr
    SET pr.ProjectStatus = 'In Progress'
    FROM Project pr
    INNER JOIN Proposal p ON pr.ProjectID = p.ProjectID
    INNER JOIN inserted i ON p.ProposalID = i.ProposalID;
END;
GO

--Trigger 2 auto update assignment and project to completed when paid
CREATE OR ALTER TRIGGER trg_AfterPaymentInsert
ON Payment
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE a
    SET a.AssignmentStatus = 'Completed'
    FROM Assignment a
    INNER JOIN inserted i ON a.AssignmentID = i.AssignmentID
    WHERE i.PaymentStatus = 'Paid';

    UPDATE pr
    SET pr.ProjectStatus = 'Completed'
    FROM Project pr
    INNER JOIN Proposal p ON pr.ProjectID = p.ProjectID
    INNER JOIN Assignment a ON p.ProposalID = a.ProposalID
    INNER JOIN inserted i ON a.AssignmentID = i.AssignmentID
    WHERE i.PaymentStatus = 'Paid';
END;
GO

--USER defined func

--1 calculate average client rating for a freelancer
CREATE OR ALTER FUNCTION fn_GetFreelancerAverageRating (@FreelancerID INT)
RETURNS DECIMAL(3,2)
AS
BEGIN
    DECLARE @AvgRating DECIMAL(3,2);

    SELECT @AvgRating = AVG(CAST(r.Rating AS DECIMAL(3,2)))
    FROM Review r
    INNER JOIN Assignment a ON r.AssignmentID = a.AssignmentID
    INNER JOIN Proposal p ON a.ProposalID = p.ProposalID
    WHERE p.FreelancerID = @FreelancerID
      AND r.ReviewerType = 'Client';

    RETURN ISNULL(@AvgRating, 0.00);
END;
GO
--2 Calculate remianing unpaid balance for an assignment 
CREATE OR ALTER FUNCTION fn_GetRemainingAssignmentBalance (@AssignmentID INT)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @AgreedAmount DECIMAL(12,2) = 0;
    DECLARE @TotalPaid DECIMAL(12,2) = 0;

    SELECT @AgreedAmount = p.ProposedAmount
    FROM Assignment a
    INNER JOIN Proposal p ON a.ProposalID = p.ProposalID
    WHERE a.AssignmentID = @AssignmentID;

    SELECT @TotalPaid = ISNULL(SUM(Amount), 0.00)
    FROM Payment
    WHERE AssignmentID = @AssignmentID
      AND PaymentStatus = 'Paid';

    RETURN (@AgreedAmount - @TotalPaid);
END;
GO

--Views

--1 Project earnings and summary
CREATE OR ALTER VIEW view_FreelancerProjsummary AS
SELECT 
    f.FreelancerID,
    f.FullName AS FreelancerName,
    f.Location,
    f.AccountStatus,
    COUNT(DISTINCT a.AssignmentID) AS TotalAssignedProjects,
    ISNULL(SUM(CASE WHEN pay.PaymentStatus = 'Paid' THEN pay.Amount ELSE 0 END), 0.00) AS TotalEarnings,
    dbo.fn_GetFreelancerAverageRating(f.FreelancerID) AS AverageClientRating
FROM Freelancer f
LEFT JOIN Proposal p ON f.FreelancerID = p.FreelancerID
LEFT JOIN Assignment a ON p.ProposalID = a.ProposalID
LEFT JOIN Payment pay ON a.AssignmentID = pay.AssignmentID
GROUP BY f.FreelancerID, f.FullName, f.Location, f.AccountStatus;
GO

--2 Client project and payment summary
CREATE OR ALTER VIEW view_ClientProjPaySummary AS
SELECT 
    c.ClientID,
    c.ClientName,
    c.OrganizationName,
    pr.ProjectID,
    pr.ProjectTitle,
    s.ServiceName AS AIServiceCategory,
    pr.Budget AS InitialBudget,
    pr.ProjectStatus,
    f.FullName AS AssignedFreelancer,
    prop.ProposedAmount AS AgreedAmount,
    ISNULL(SUM(CASE WHEN pay.PaymentStatus = 'Paid' THEN pay.Amount ELSE 0 END), 0.00) AS TotalPaid,
    pay.PaymentMethod,
    pay.PaymentStatus
FROM Client c
INNER JOIN Project pr ON c.ClientID = pr.ClientID
INNER JOIN AIService s ON pr.ServiceID = s.ServiceID
LEFT JOIN Proposal prop ON pr.ProjectID = prop.ProjectID AND prop.ProposalStatus = 'Accepted'
LEFT JOIN Freelancer f ON prop.FreelancerID = f.FreelancerID
LEFT JOIN Assignment a ON prop.ProposalID = a.ProposalID
LEFT JOIN Payment pay ON a.AssignmentID = pay.AssignmentID
GROUP BY 
    c.ClientID, c.ClientName, c.OrganizationName, 
    pr.ProjectID, pr.ProjectTitle, s.ServiceName, 
    pr.Budget, pr.ProjectStatus, f.FullName, 
    prop.ProposedAmount, pay.PaymentMethod, pay.PaymentStatus;
GO

--4 stored procedures

--SP1 Register a new AI project with validation
CREATE OR ALTER PROCEDURE sp_RegisterNewProject
    @ClientID INT,
    @ServiceID INT,
    @ProjectTitle NVARCHAR(150),
    @ProjectDescription NVARCHAR(1000),
    @Budget DECIMAL(12,2),
    @Deadline DATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Client WHERE ClientID = @ClientID AND AccountStatus = 'active')
    BEGIN
        RAISERROR('Invalid or inactive ClientID.', 16, 1);
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM AIService WHERE ServiceID = @ServiceID)
    BEGIN
        RAISERROR('Invalid ServiceID.', 16, 1);
        RETURN;
    END

    INSERT INTO Project (ClientID, ServiceID, ProjectTitle, ProjectDescription, Budget, PostedDate, Deadline, ProjectStatus)
    VALUES (@ClientID, @ServiceID, @ProjectTitle, @ProjectDescription, @Budget, CAST(GETDATE() AS DATE), @Deadline, 'open');

    SELECT SCOPE_IDENTITY() AS NewProjectID, 'Project successfully registered.' AS StatusMessage;
END;
GO

--sp2 search active freelancers by AI skill and experience
CREATE OR ALTER PROCEDURE sp_GetFreelancersBySkill
    @SkillKeyword NVARCHAR(100),
    @MinExperienceYears DECIMAL(4,1) = 0.0
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        f.FreelancerID,
        f.FullName,
        f.Email,
        f.Location,
        sk.SkillName,
        sk.SkillCategory,
        fs.ExperienceYears,
        dbo.fn_GetFreelancerAverageRating(f.FreelancerID) AS ClientRating
    FROM Freelancer f
    INNER JOIN FreelancerSkill fs ON f.FreelancerID = fs.FreelancerID
    INNER JOIN AISkill sk ON fs.SkillID = sk.SkillID
    WHERE f.AccountStatus = 'active'
      AND sk.SkillName LIKE '%' + @SkillKeyword + '%'
      AND fs.ExperienceYears >= @MinExperienceYears
    ORDER BY fs.ExperienceYears DESC, ClientRating DESC;
END;
GO