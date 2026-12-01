USE AI_FreelancingDB;
GO

--Freelancer Table Data Insertion
  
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

--Client Table Data Insertion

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

--AISkill Table Data Insertion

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

--AIService Table Data Insertion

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

--FreelancerSkill Table Data Insertion

INSERT INTO FreelancerSkill
(FreelancerID, SkillID, ExperienceYears)
VALUES
(1, 1, 2.5),
(1, 5, 1.5),
(2, 1, 3.0),
(2, 8, 2.0),
(3, 3, 2.5),
(3, 7, 2.0),
(4, 4, 3.5),
(4, 2, 2.0),
(5, 5, 3.0),
(5, 1, 1.5),
(6, 8, 2.5),
(6, 6, 1.5),
(7, 2, 3.0),
(7, 10, 2.0),
(8, 7, 3.5),
(8, 3, 2.5),
(9, 1, 2.0),
(9, 9, 1.5),
(10, 6, 2.5),
(10, 8, 2.0);

--FreelancerService Table Data Insertion

INSERT INTO FreelancerService
(FreelancerID, ServiceID, StartingPrice)
VALUES
(1, 2, 45000.00),
(1, 9, 60000.00),
(2, 5, 35000.00),
(2, 8, 40000.00),
(3, 1, 50000.00),
(3, 6, 30000.00),
(4, 3, 65000.00),
(4, 9, 55000.00),
(5, 2, 40000.00),
(5, 8, 45000.00),
(6, 5, 30000.00),
(6, 4, 50000.00),
(7, 9, 70000.00),
(7, 3, 60000.00),
(8, 1, 45000.00),
(8, 7, 35000.00),
(9, 2, 50000.00),
(9, 8, 42000.00),
(10, 4, 55000.00),
(10, 5, 38000.00);

--Project Table Data Insertion

INSERT INTO Project
(ClientID, ServiceID, ProjectTitle, ProjectDescription, Budget, PostedDate, Deadline, ProjectStatus)
VALUES
(1, 2, 'Sales Forecasting System', 'Develop an AI system to predict monthly sales for a local retail business', 120000.00, '2026-11-01', '2026-12-20', 'open'),
(2, 1, 'University Enquiry Chatbot', 'Create a chatbot to answer student questions about courses and admissions', 85000.00, '2026-11-03', '2026-12-15', 'open'),
(3, 3, 'Product Image Recognition', 'Build a system that identifies products from uploaded images', 150000.00, '2026-11-05', '2027-01-10', 'open'),
(4, 5, 'Invoice Processing Automation', 'Automate invoice data extraction and processing for a small business', 95000.00, '2026-11-07', '2026-12-25', 'open'),
(5, 6, 'Customer Feedback Analysis', 'Analyse customer reviews and identify positive and negative feedback', 75000.00, '2026-11-09', '2026-12-18', 'open'),
(6, 7, 'Sinhala Speech Recognition', 'Develop a basic speech recognition system that supports Sinhala language', 180000.00, '2026-11-11', '2027-01-20', 'open'),
(7, 8, 'Online Shopping Recommendations', 'Create a recommendation system for an online shopping platform', 130000.00, '2026-11-13', '2027-01-05', 'open'),
(8, 4, 'Social Media Content Assistant', 'Develop an AI tool to generate content ideas for a property business', 90000.00, '2026-11-15', '2026-12-30', 'open'),
(9, 9, 'Employee Performance Prediction', 'Build a machine learning model to analyse employee performance data', 160000.00, '2026-11-17', '2027-01-15', 'open'),
(10, 10, 'AI Travel Website Integration', 'Integrate an AI assistant into a travel booking website', 110000.00, '2026-11-19', '2027-01-02', 'open');

--ProjectRequirement Table Data Insertion

INSERT INTO ProjectRequirement
(ProjectID, SkillID, RequiredLevel)
VALUES
(1, 1, 'Advanced'),
(1, 5, 'Intermediate'),
(2, 3, 'Advanced'),
(2, 7, 'Intermediate'),
(3, 4, 'Advanced'),
(3, 2, 'Intermediate'),
(4, 8, 'Advanced'),
(4, 1, 'Intermediate'),
(5, 5, 'Advanced'),
(5, 3, 'Intermediate'),
(6, 9, 'Advanced'),
(6, 3, 'Intermediate'),
(7, 1, 'Advanced'),
(7, 10, 'Intermediate'),
(8, 6, 'Advanced'),
(8, 7, 'Intermediate'),
(9, 1, 'Advanced'),
(9, 2, 'Advanced'),
(10, 10, 'Advanced'),
(10, 7, 'Intermediate');

--Proposal Table Data Insertion

INSERT INTO Proposal
(ProjectID, FreelancerID, ProposedAmount, EstimatedDays, ProposalMessage, SubmissionDate, ProposalStatus)
VALUES
(1, 1, 100000.00, 20, 'I can develop a reliable sales forecasting model using Python and historical sales data.', '2026-11-05', 'Accepted'),
(2, 3, 70000.00, 15, 'I can build a chatbot that answers common student questions and provides course information.', '2026-11-07', 'Accepted'),
(3, 4, 125000.00, 25, 'I can develop an image recognition solution using computer vision techniques.', '2026-11-09', 'Accepted'),
(4, 6, 80000.00, 18, 'I can automate invoice processing and reduce manual data entry for your business.', '2026-11-11', 'Accepted'),
(5, 5, 65000.00, 12, 'I can analyse customer feedback and provide useful sentiment analysis reports.', '2026-11-13', 'Accepted'),
(6, 7, 150000.00, 30, 'I can develop a Sinhala speech recognition system using machine learning techniques.', '2026-11-15', 'Accepted'),
(7, 2, 110000.00, 22, 'I can create a personalised recommendation system for your online shopping platform.', '2026-11-17', 'Accepted'),
(8, 8, 75000.00, 14, 'I can integrate an AI content generation assistant into your business workflow.', '2026-11-19', 'Accepted'),
(9, 9, 135000.00, 28, 'I can train a machine learning model to analyse employee performance data.', '2026-11-21', 'Accepted'),
(10, 10, 95000.00, 20, 'I can integrate an AI assistant into your travel booking website.', '2026-11-23', 'Accepted');

--Assignment Table Data Insertion

INSERT INTO Assignment
(ProposalID, AssignedDate, AssignmentStatus)
VALUES
(1, '2026-11-07', 'Completed'),
(2, '2026-11-09', 'Completed'),
(3, '2026-11-11', 'Completed'),
(4, '2026-11-13', 'Completed'),
(5, '2026-11-15', 'Completed'),
(6, '2026-11-17', 'Completed'),
(7, '2026-11-19', 'Completed'),
(8, '2026-11-21', 'Completed'),
(9, '2026-11-23', 'Completed'),
(10, '2026-11-25', 'Completed');

--Payment Table Data Insertion

INSERT INTO Payment
(AssignmentID, Amount, PaymentDate, PaymentMethod, PaymentStatus, TransactionReference)
VALUES
(1, 100000.00, '2026-11-28', 'Bank Transfer', 'Paid', 'LNK-PAY-20261128-001'),
(2, 70000.00, '2026-11-28', 'FriMi', 'Paid', 'LNK-PAY-20261128-002'),
(3, 125000.00, '2026-11-29', 'Bank Transfer', 'Paid', 'LNK-PAY-20261129-003'),
(4, 80000.00, '2026-11-29', 'eZ Cash', 'Paid', 'LNK-PAY-20261129-004'),
(5, 65000.00, '2026-11-29', 'Bank Transfer', 'Paid', 'LNK-PAY-20261129-005'),
(6, 150000.00, '2026-11-30', 'Bank Transfer', 'Paid', 'LNK-PAY-20261130-006'),
(7, 110000.00, '2026-11-30', 'FriMi', 'Paid', 'LNK-PAY-20261130-007'),
(8, 75000.00, '2026-11-30', 'eZ Cash', 'Paid', 'LNK-PAY-20261130-008'),
(9, 135000.00, '2026-11-30', 'Bank Transfer', 'Paid', 'LNK-PAY-20261130-009'),
(10, 95000.00, '2026-11-30', 'Bank Transfer', 'Paid', 'LNK-PAY-20261130-010');

--Review Table Data Insertion

INSERT INTO Review
(AssignmentID, ReviewerType, Rating, Comment, ReviewDate)
VALUES
(1, 'Client', 5, 'The forecasting system worked well and provided useful sales predictions.', '2026-11-29'),
(2, 'Client', 5, 'The chatbot was easy to use and answered student questions accurately.', '2026-11-29'),
(3, 'Client', 4, 'The image recognition system met our requirements and performed well.', '2026-11-29'),
(4, 'Client', 5, 'The invoice automation process saved our business a lot of time.', '2026-11-30'),
(5, 'Client', 5, 'The feedback analysis report was detailed and very helpful.', '2026-11-30'),
(6, 'Client', 4, 'The Sinhala speech recognition system was useful and well developed.', '2026-11-30'),
(7, 'Client', 5, 'The recommendation system provided relevant product suggestions.', '2026-11-30'),
(8, 'Client', 4, 'The AI content assistant was delivered successfully and worked as expected.', '2026-11-30'),
(9, 'Client', 5, 'The employee performance model provided valuable insights.', '2026-11-30'),
(10, 'Client', 5, 'The AI assistant integrated smoothly into our travel website.', '2026-11-30');


UPDATE Project
SET ProjectStatus = 'Completed';
