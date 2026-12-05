USE AI_FreelancingDB;
GO

-- Freelancer Table Data Insertion

INSERT INTO Freelancer
(FullName, Email, Phone, Location, Bio)
VALUES
('Thisara Wijenayake', 'thisara.wijenayake@gmail.com', '0778123456', 'Maharagama', 'Machine learning developer specialising in predictive systems'),
('Kavishka Ranatunga', 'kavishka.ranatunga@gmail.com', '0718234567', 'Kurunegala', 'Python developer with experience in AI automation'),
('Senuri Abeykoon', 'senuri.abeykoon@gmail.com', '0768345678', 'Kandy', 'Natural language processing and chatbot developer'),
('Dhanushka Ekanayake', 'dhanushka.ekanayake@gmail.com', '0758456789', 'Negombo', 'Computer vision developer working on image recognition'),
('Oshini Rathnayake', 'oshini.rathnayake@gmail.com', '0788567890', 'Galle', 'Data scientist specialising in data analysis and visualisation'),
('Vihanga Samarasinghe', 'vihanga.samarasinghe@gmail.com', '0728678901', 'Matara', 'AI automation developer for small businesses'),
('Tharun Nadarajah', 'tharun.nadarajah@gmail.com', '0778789012', 'Jaffna', 'Deep learning developer with Python experience'),
('Keshini Sivakumar', 'keshini.sivakumar@gmail.com', '0768890123', 'Colombo', 'AI chatbot and virtual assistant developer'),
('Mineth Jayawardena', 'mineth.jayawardena@gmail.com', '0718901234', 'Gampaha', 'Machine learning engineer specialising in predictive analytics'),
('Akeel Fawzan', 'akeel.fawzan@gmail.com', '0758012345', 'Dehiwala', 'AI solutions developer specialising in business automation');


-- Client Table Data Insertion

INSERT INTO Client
(ClientName, Email, Phone, OrganizationName, Location)
VALUES
('Nimesha Perera', 'nimesha.perera@gmail.com', '0779123456', 'LankaTech Solutions', 'Colombo'),
('Ravindu Fernando', 'ravindu.fernando@gmail.com', '0719234567', 'Ceylon Digital Labs', 'Kandy'),
('Thilini Jayasuriya', 'thilini.jayasuriya@gmail.com', '0769345678', 'Southern Retail Hub', 'Galle'),
('Ashen Karunaratne', 'ashen.karunaratne@gmail.com', '0759456789', 'SmartBiz Lanka', 'Negombo'),
('Dinithi Gunasekara', 'dinithi.gunasekara@gmail.com', '0789567890', 'GreenLeaf Exports', 'Matara'),
('Fahim Rizwan', 'fahim.rizwan@gmail.com', '0729678901', 'NextGen Education', 'Dehiwala'),
('Sachini Bandara', 'sachini.bandara@gmail.com', '0779789012', 'Kandy Creative Studio', 'Kandy'),
('Imran Ahamed', 'imran.ahamed@gmail.com', '0769890123', 'Lanka Property Network', 'Colombo'),
('Pasindu Wickramasinghe', 'pasindu.wickramasinghe@gmail.com', '0719901234', 'OceanView Travels', 'Galle'),
('Harini Senanayake', 'harini.senanayake@gmail.com', '0759012345', 'EduSmart Academy', 'Gampaha');


-- AISkill Table Data Insertion

INSERT INTO AISkill
(SkillName, SkillCategory, Description)
VALUES
('Python Machine Learning', 'Machine Learning', 'Building predictive models using Python'),
('Deep Learning', 'Machine Learning', 'Developing neural networks for complex tasks'),
('Natural Language Processing', 'AI Development', 'Processing and understanding human language'),
('Computer Vision', 'AI Development', 'Analysing images and video using AI'),
('Data Analytics', 'Data Science', 'Analysing datasets to identify useful patterns'),
('Prompt Engineering', 'Generative AI', 'Designing effective prompts for AI models'),
('Chatbot Development', 'AI Development', 'Creating automated conversational systems'),
('Robotic Process Automation', 'Automation', 'Automating repetitive business processes'),
('Speech Recognition', 'AI Development', 'Converting spoken language into text'),
('AI Model Deployment', 'MLOps', 'Deploying and maintaining trained AI models');


-- AIService Table Data Insertion

INSERT INTO AIService
(ServiceName, Description, ServiceCategory)
VALUES
('AI Chatbot Development', 'Developing intelligent chatbots for websites and businesses', 'AI Development'),
('Predictive Analytics', 'Using machine learning to predict future trends and outcomes', 'Data Science'),
('Image Recognition System', 'Building AI systems that identify objects in images', 'Computer Vision'),
('AI Content Generation', 'Creating AI-powered content generation solutions', 'Generative AI'),
('Business Process Automation', 'Automating repetitive business tasks using AI', 'Automation'),
('Sentiment Analysis', 'Analysing customer opinions and feedback using AI', 'Natural Language Processing'),
('Speech to Text System', 'Converting spoken language into written text', 'Speech Processing'),
('Recommendation System', 'Developing personalised product and content recommendations', 'Machine Learning'),
('AI Model Training', 'Training machine learning models using custom datasets', 'Machine Learning'),
('AI Website Integration', 'Integrating AI features into existing websites and applications', 'AI Development');


-- FreelancerSkill Table Data Insertion

INSERT INTO FreelancerSkill
(FreelancerID, SkillID, ExperienceYears)
VALUES
(245, 402, 2.5),
(245, 406, 1.5),
(246, 402, 3.0),
(246, 409, 2.0),
(247, 404, 2.5),
(247, 408, 2.0),
(248, 405, 3.5),
(248, 403, 2.0),
(249, 406, 3.0),
(249, 402, 1.5),
(250, 409, 2.5),
(250, 407, 1.5),
(251, 403, 3.0),
(251, 411, 2.0),
(252, 408, 3.5),
(252, 404, 2.5),
(253, 402, 2.0),
(253, 410, 1.5),
(254, 407, 2.5),
(254, 409, 2.0);


-- FreelancerService Table Data Insertion

INSERT INTO FreelancerService
(FreelancerID, ServiceID, StartingPrice)
VALUES
(245, 301, 45000.00),
(245, 308, 60000.00),
(246, 304, 35000.00),
(246, 307, 40000.00),
(247, 300, 50000.00),
(247, 305, 30000.00),
(248, 302, 65000.00),
(248, 308, 55000.00),
(249, 301, 40000.00),
(249, 307, 45000.00),
(250, 304, 30000.00),
(250, 303, 50000.00),
(251, 308, 70000.00),
(251, 302, 60000.00),
(252, 300, 45000.00),
(252, 306, 35000.00),
(253, 301, 50000.00),
(253, 307, 42000.00),
(254, 303, 55000.00),
(254, 304, 38000.00);


-- Project Table Data Insertion

INSERT INTO Project
(ClientID, ServiceID, ProjectTitle, ProjectDescription, Budget, PostedDate, Deadline, ProjectStatus)
VALUES
(345, 301, 'Sales Forecasting System', 'Develop an AI system to predict monthly sales for a local retail business', 120000.00, '2026-11-01', '2026-12-20', 'Completed'),
(346, 300, 'University Enquiry Chatbot', 'Create a chatbot to answer student questions about courses and admissions', 85000.00, '2026-11-03', '2026-12-15', 'Completed'),
(347, 302, 'Product Image Recognition', 'Build a system that identifies products from uploaded images', 150000.00, '2026-11-05', '2027-01-10', 'Completed'),
(348, 304, 'Invoice Processing Automation', 'Automate invoice data extraction and processing for a small business', 95000.00, '2026-11-07', '2026-12-25', 'Completed'),
(349, 305, 'Customer Feedback Analysis', 'Analyse customer reviews and identify positive and negative feedback', 75000.00, '2026-11-09', '2026-12-18', 'Completed'),
(350, 306, 'Sinhala Speech Recognition', 'Develop a basic speech recognition system that supports Sinhala language', 180000.00, '2026-11-11', '2027-01-20', 'Completed'),
(351, 307, 'Online Shopping Recommendations', 'Create a recommendation system for an online shopping platform', 130000.00, '2026-11-13', '2027-01-05', 'Completed'),
(352, 303, 'Social Media Content Assistant', 'Develop an AI tool to generate content ideas for a property business', 90000.00, '2026-11-15', '2026-12-30', 'Completed'),
(353, 308, 'Employee Performance Prediction', 'Build a machine learning model to analyse employee performance data', 160000.00, '2026-11-17', '2027-01-15', 'Completed'),
(354, 309, 'AI Travel Website Integration', 'Integrate an AI assistant into a travel booking website', 110000.00, '2026-11-19', '2027-01-02', 'Completed');


-- ProjectRequirement Table Data Insertion

INSERT INTO ProjectRequirement
(ProjectID, SkillID, RequiredLevel)
VALUES
(120, 402, 'Advanced'),
(120, 406, 'Intermediate'),
(121, 404, 'Advanced'),
(121, 408, 'Intermediate'),
(122, 405, 'Advanced'),
(122, 403, 'Intermediate'),
(123, 409, 'Advanced'),
(123, 402, 'Intermediate'),
(124, 406, 'Advanced'),
(124, 404, 'Intermediate'),
(125, 410, 'Advanced'),
(125, 404, 'Intermediate'),
(126, 402, 'Advanced'),
(126, 411, 'Intermediate'),
(127, 407, 'Advanced'),
(127, 408, 'Intermediate'),
(128, 402, 'Advanced'),
(128, 403, 'Advanced'),
(129, 411, 'Advanced'),
(129, 408, 'Intermediate');


-- Proposal Table Data Insertion

INSERT INTO Proposal
(ProjectID, FreelancerID, ProposedAmount, EstimatedDays, ProposalMessage, SubmissionDate, ProposalStatus)
VALUES
(120, 245, 100000.00, 20, 'I can develop a reliable sales forecasting model using Python and historical sales data.', '2026-11-05', 'Accepted'),
(121, 247, 70000.00, 15, 'I can build a chatbot that answers common student questions and provides course information.', '2026-11-07', 'Accepted'),
(122, 248, 125000.00, 25, 'I can develop an image recognition solution using computer vision techniques.', '2026-11-09', 'Accepted'),
(123, 250, 80000.00, 18, 'I can automate invoice processing and reduce manual data entry for your business.', '2026-11-11', 'Accepted'),
(124, 249, 65000.00, 12, 'I can analyse customer feedback and provide useful sentiment analysis reports.', '2026-11-13', 'Accepted'),
(125, 251, 150000.00, 30, 'I can develop a Sinhala speech recognition system using machine learning techniques.', '2026-11-15', 'Accepted'),
(126, 246, 110000.00, 22, 'I can create a personalised recommendation system for your online shopping platform.', '2026-11-17', 'Accepted'),
(127, 252, 75000.00, 14, 'I can integrate an AI content generation assistant into your business workflow.', '2026-11-19', 'Accepted'),
(128, 253, 135000.00, 28, 'I can train a machine learning model to analyse employee performance data.', '2026-11-21', 'Accepted'),
(129, 254, 95000.00, 20, 'I can integrate an AI assistant into your travel booking website.', '2026-11-23', 'Accepted');


-- Assignment Table Data Insertion

INSERT INTO Assignment
(ProposalID, AssignedDate, AssignmentStatus)
VALUES
(120, '2026-11-07', 'Completed'),
(121, '2026-11-09', 'Completed'),
(122, '2026-11-11', 'Completed'),
(123, '2026-11-13', 'Completed'),
(124, '2026-11-15', 'Completed'),
(125, '2026-11-17', 'Completed'),
(126, '2026-11-19', 'Completed'),
(127, '2026-11-21', 'Completed'),
(128, '2026-11-23', 'Completed'),
(129, '2026-11-25', 'Completed');


-- Payment Table Data Insertion

INSERT INTO Payment
(AssignmentID, Amount, PaymentDate, PaymentMethod, PaymentStatus, TransactionReference)
VALUES
(120, 100000.00, '2026-11-28', 'Bank Transfer', 'Paid', 'LNK-PAY-20261128-001'),
(121, 70000.00, '2026-11-28', 'FriMi', 'Paid', 'LNK-PAY-20261128-002'),
(122, 125000.00, '2026-11-29', 'Bank Transfer', 'Paid', 'LNK-PAY-20261129-003'),
(123, 80000.00, '2026-11-29', 'eZ Cash', 'Paid', 'LNK-PAY-20261129-004'),
(124, 65000.00, '2026-11-29', 'Bank Transfer', 'Paid', 'LNK-PAY-20261129-005'),
(125, 150000.00, '2026-11-30', 'Bank Transfer', 'Paid', 'LNK-PAY-20261130-006'),
(126, 110000.00, '2026-11-30', 'FriMi', 'Paid', 'LNK-PAY-20261130-007'),
(127, 75000.00, '2026-11-30', 'eZ Cash', 'Paid', 'LNK-PAY-20261130-008'),
(128, 135000.00, '2026-11-30', 'Bank Transfer', 'Paid', 'LNK-PAY-20261130-009'),
(129, 95000.00, '2026-11-30', 'Bank Transfer', 'Paid', 'LNK-PAY-20261130-010');


-- Review Table Data Insertion

INSERT INTO Review
(AssignmentID, ReviewerType, Rating, Comment, ReviewDate)
VALUES
(120, 'Client', 5, 'The forecasting system worked well and provided useful sales predictions.', '2026-11-29'),
(121, 'Client', 5, 'The chatbot was easy to use and answered student questions accurately.', '2026-11-29'),
(122, 'Client', 4, 'The image recognition system met our requirements and performed well.', '2026-11-29'),
(123, 'Client', 5, 'The invoice automation process saved our business a lot of time.', '2026-11-30'),
(124, 'Client', 5, 'The feedback analysis report was detailed and very helpful.', '2026-11-30'),
(125, 'Client', 4, 'The Sinhala speech recognition system was useful and well developed.', '2026-11-30'),
(126, 'Client', 5, 'The recommendation system provided relevant product suggestions.', '2026-11-30'),
(127, 'Client', 4, 'The AI content assistant was delivered successfully and worked as expected.', '2026-11-30'),
(128, 'Client', 5, 'The employee performance model provided valuable insights.', '2026-11-30'),
(129, 'Client', 5, 'The AI assistant integrated smoothly into our travel website.', '2026-11-30');
GO
