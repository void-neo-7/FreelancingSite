<?php
// Neuron Market API (PHP + SQL Server via PDO_SQLSRV)
// ---- EDIT THESE ----
$SERVER = 'localhost';          // or 'localhost\\SQLEXPRESS' for SQL Express
$DB = 'AI_FreelancingDB';
$USER = '';  $PASS = '';   // leave both empty = Windows Authentication (recommended)
// For SQL login instead, set e.g. $USER = 'sa'; $PASS = 'YourPassword123';

header('Content-Type: application/json');
try {
  $pdo = new PDO("sqlsrv:Server=$SERVER;Database=$DB;TrustServerCertificate=1;Encrypt=0", $USER !== '' ? $USER : null, $USER !== '' ? $PASS : null,
    [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::SQLSRV_ATTR_FETCHES_NUMERIC_TYPE => true]);
} catch (Exception $e) { http_response_code(500); echo json_encode(['error' => 'DB connection failed: ' . $e->getMessage()]); exit; }

function q($sql, $p = []) { global $pdo; $st = $pdo->prepare($sql); $st->execute($p);
  return $st->columnCount() ? $st->fetchAll(PDO::FETCH_ASSOC) : []; }
function one($sql, $p = []) { $r = q($sql, $p); return $r ? $r[0] : null; }
function newId($sql, $p) { global $pdo; q($sql, $p); return (int)$pdo->lastInsertId(); }
function fail($m) { throw new Exception($m); }

$route = $_GET['route'] ?? ''; $m = $_SERVER['REQUEST_METHOD'];
$b = json_decode(file_get_contents('php://input'), true) ?: [];
$out = null;
try {
  if ($m === 'GET' && $route === '/skills') $out = q('SELECT * FROM AISkill ORDER BY SkillName');
  elseif ($m === 'GET' && $route === '/services') $out = q('SELECT * FROM AIService ORDER BY ServiceName');

  elseif ($m === 'GET' && $route === '/dashboard') {
    $t = one("SELECT (SELECT COUNT(*) FROM Freelancer) Freelancers,(SELECT COUNT(*) FROM Client) Clients,(SELECT COUNT(*) FROM Project) Projects,
      (SELECT COUNT(*) FROM Project WHERE ProjectStatus='Open') OpenProjects,(SELECT COUNT(*) FROM Proposal WHERE ProposalStatus='Pending') PendingProposals,
      (SELECT ISNULL(SUM(Amount),0) FROM Payment WHERE PaymentStatus='Paid') Revenue,(SELECT ISNULL(SUM(Amount),0) FROM Payment WHERE PaymentStatus='Pending') PendingPayments");
    $out = ['totals' => $t,
      'byStatus' => q("SELECT ProjectStatus label, COUNT(*) value FROM Project GROUP BY ProjectStatus"),
      'byService' => q("SELECT s.ServiceName label, COUNT(*) value FROM Project p JOIN AIService s ON s.ServiceID=p.ServiceID GROUP BY s.ServiceName ORDER BY value DESC"),
      'monthly' => q("SELECT FORMAT(PaymentDate,'yyyy-MM') label, SUM(Amount) value FROM Payment WHERE PaymentStatus='Paid' GROUP BY FORMAT(PaymentDate,'yyyy-MM') ORDER BY label")];
  }
  elseif ($m === 'GET' && $route === '/reports/freelancers') $out = q('SELECT * FROM view_FreelancerProjsummary ORDER BY TotalEarnings DESC');
  elseif ($m === 'GET' && $route === '/reports/clients') $out = q('SELECT * FROM view_ClientProjPaySummary ORDER BY ClientName, ProjectID');

  elseif ($m === 'GET' && $route === '/freelancers') {
    if (!empty($_GET['skill'])) $out = q('EXEC sp_GetFreelancersBySkill ?, ?', [$_GET['skill'], $_GET['minYears'] ?? 0]);
    else $out = q("SELECT f.*, dbo.fn_GetFreelancerAverageRating(f.FreelancerID) AvgRating,
      (SELECT STRING_AGG(s.SkillName, ', ') FROM FreelancerSkill fs JOIN AISkill s ON s.SkillID=fs.SkillID WHERE fs.FreelancerID=f.FreelancerID) Skills
      FROM Freelancer f ORDER BY f.FullName");
  }
  elseif ($m === 'POST' && $route === '/freelancers') {
    $id = newId('INSERT INTO Freelancer (FullName,Email,Phone,Location,Bio) VALUES (?,?,?,?,?)', [$b['FullName'], $b['Email'], $b['Phone'], $b['Location'], $b['Bio']]);
    foreach ($b['skills'] ?? [] as $s) q('INSERT INTO FreelancerSkill (FreelancerID,SkillID,ExperienceYears) VALUES (?,?,?)', [$id, $s['SkillID'], $s['ExperienceYears'] ?: 0]);
    $out = ['FreelancerID' => $id];
  }
  elseif ($m === 'GET' && $route === '/clients') $out = q('SELECT c.*, (SELECT COUNT(*) FROM Project p WHERE p.ClientID=c.ClientID) ProjectCount FROM Client c ORDER BY ClientName');
  elseif ($m === 'POST' && $route === '/clients')
    $out = ['ClientID' => newId('INSERT INTO Client (ClientName,Email,Phone,OrganizationName,Location) VALUES (?,?,?,?,?)', [$b['ClientName'], $b['Email'], $b['Phone'], $b['OrganizationName'], $b['Location']])];

  elseif ($m === 'GET' && $route === '/projects') $out = q("SELECT p.*, c.ClientName, c.OrganizationName, s.ServiceName,
      (SELECT COUNT(*) FROM Proposal x WHERE x.ProjectID=p.ProjectID) ProposalCount
      FROM Project p JOIN Client c ON c.ClientID=p.ClientID JOIN AIService s ON s.ServiceID=p.ServiceID ORDER BY p.PostedDate DESC, p.ProjectID DESC");
  elseif ($m === 'GET' && preg_match('#^/projects/(\d+)$#', $route, $x)) {
    $id = [$x[1]];
    $out = ['project' => one("SELECT p.*, c.ClientName, c.OrganizationName, s.ServiceName FROM Project p JOIN Client c ON c.ClientID=p.ClientID JOIN AIService s ON s.ServiceID=p.ServiceID WHERE p.ProjectID=?", $id),
      'requirements' => q("SELECT r.*, k.SkillName FROM ProjectRequirement r JOIN AISkill k ON k.SkillID=r.SkillID WHERE r.ProjectID=?", $id),
      'proposals' => q("SELECT pr.*, f.FullName, dbo.fn_GetFreelancerAverageRating(f.FreelancerID) AvgRating FROM Proposal pr JOIN Freelancer f ON f.FreelancerID=pr.FreelancerID WHERE pr.ProjectID=? ORDER BY pr.SubmissionDate", $id)];
  }
  elseif ($m === 'POST' && $route === '/projects') {   // stored procedure does the validation
    $r = one('EXEC sp_RegisterNewProject ?,?,?,?,?,?', [$b['ClientID'], $b['ServiceID'], $b['ProjectTitle'], $b['ProjectDescription'], $b['Budget'], $b['Deadline']]);
    $pid = (int)$r['NewProjectID'];
    foreach ($b['requirements'] ?? [] as $s) q('INSERT INTO ProjectRequirement (ProjectID,SkillID,RequiredLevel) VALUES (?,?,?)', [$pid, $s['SkillID'], $s['RequiredLevel']]);
    $out = ['NewProjectID' => $pid];
  }

  elseif ($m === 'POST' && $route === '/proposals') {
    $pj = one('SELECT ProjectStatus FROM Project WHERE ProjectID=?', [$b['ProjectID']]);
    if (!$pj || $pj['ProjectStatus'] !== 'Open') fail('Proposals can only be submitted to Open projects.');
    $out = ['ProposalID' => newId("INSERT INTO Proposal (ProjectID,FreelancerID,ProposedAmount,EstimatedDays,ProposalMessage,SubmissionDate,ProposalStatus) VALUES (?,?,?,?,?,CAST(GETDATE() AS DATE),'Pending')",
      [$b['ProjectID'], $b['FreelancerID'], $b['ProposedAmount'], $b['EstimatedDays'], $b['ProposalMessage']])];
  }
  elseif ($m === 'POST' && preg_match('#^/proposals/(\d+)/accept$#', $route, $x)) {
    $pr = one('SELECT ProjectID, ProposalStatus FROM Proposal WHERE ProposalID=?', [$x[1]]);
    if (!$pr || $pr['ProposalStatus'] !== 'Pending') fail('Only pending proposals can be accepted.');
    if (one("SELECT 1 x FROM Proposal p JOIN Assignment a ON a.ProposalID=p.ProposalID WHERE p.ProjectID=? AND a.AssignmentStatus<>'Cancelled'", [$pr['ProjectID']])) fail('This project already has an active assignment.');
    q("INSERT INTO Assignment (ProposalID,AssignedDate,AssignmentStatus) VALUES (?,CAST(GETDATE() AS DATE),'In Progress')", [$x[1]]); // trigger accepts proposal + project In Progress
    q("UPDATE Proposal SET ProposalStatus='Rejected' WHERE ProjectID=? AND ProposalID<>? AND ProposalStatus='Pending'", [$pr['ProjectID'], $x[1]]);
    $out = ['ok' => true];
  }
  elseif ($m === 'POST' && preg_match('#^/proposals/(\d+)/reject$#', $route, $x)) {
    q("UPDATE Proposal SET ProposalStatus='Rejected' WHERE ProposalID=? AND ProposalStatus='Pending'", [$x[1]]); $out = ['ok' => true];
  }

  elseif ($m === 'GET' && $route === '/assignments') $out = q("SELECT a.AssignmentID, a.AssignedDate, a.AssignmentStatus, pj.ProjectID, pj.ProjectTitle, c.ClientName,
      f.FullName FreelancerName, p.ProposedAmount AgreedAmount,
      ISNULL((SELECT SUM(Amount) FROM Payment WHERE AssignmentID=a.AssignmentID AND PaymentStatus='Paid'),0) TotalPaid,
      dbo.fn_GetRemainingAssignmentBalance(a.AssignmentID) Remaining
      FROM Assignment a JOIN Proposal p ON p.ProposalID=a.ProposalID JOIN Project pj ON pj.ProjectID=p.ProjectID
      JOIN Client c ON c.ClientID=pj.ClientID JOIN Freelancer f ON f.FreelancerID=p.FreelancerID ORDER BY a.AssignmentID DESC");
  elseif ($m === 'GET' && $route === '/payments') $out = q("SELECT py.*, pj.ProjectTitle FROM Payment py JOIN Assignment a ON a.AssignmentID=py.AssignmentID
      JOIN Proposal p ON p.ProposalID=a.ProposalID JOIN Project pj ON pj.ProjectID=p.ProjectID ORDER BY py.PaymentID DESC");
  elseif ($m === 'POST' && $route === '/payments') {  // trigger completes assignment/project when fully paid
    $rem = one('SELECT dbo.fn_GetRemainingAssignmentBalance(?) R', [$b['AssignmentID']])['R'];
    if ((float)$b['Amount'] <= 0) fail('Amount must be greater than zero.');
    if ((float)$b['Amount'] > (float)$rem) fail("Amount exceeds the remaining balance ($rem).");
    $ref = 'LNK-PAY-' . date('Ymd') . '-' . rand(1000, 9999);
    $out = ['PaymentID' => newId("INSERT INTO Payment (AssignmentID,Amount,PaymentDate,PaymentMethod,PaymentStatus,TransactionReference) VALUES (?,?,CAST(GETDATE() AS DATE),?,'Paid',?)",
      [$b['AssignmentID'], $b['Amount'], $b['PaymentMethod'], $ref])];
  }

  elseif ($m === 'GET' && $route === '/reviews') $out = q("SELECT rv.*, pj.ProjectTitle FROM Review rv JOIN Assignment a ON a.AssignmentID=rv.AssignmentID
      JOIN Proposal p ON p.ProposalID=a.ProposalID JOIN Project pj ON pj.ProjectID=p.ProjectID ORDER BY rv.ReviewID DESC");
  elseif ($m === 'POST' && $route === '/reviews') {
    $a = one('SELECT AssignmentStatus FROM Assignment WHERE AssignmentID=?', [$b['AssignmentID']]);
    if (!$a || $a['AssignmentStatus'] !== 'Completed') fail('Reviews can only be added to completed assignments.');
    $out = ['ReviewID' => newId('INSERT INTO Review (AssignmentID,ReviewerType,Rating,Comment,ReviewDate) VALUES (?,?,?,?,CAST(GETDATE() AS DATE))',
      [$b['AssignmentID'], $b['ReviewerType'], $b['Rating'], $b['Comment']])];
  }
  else { http_response_code(404); $out = ['error' => 'Unknown route: ' . $route]; }
} catch (Exception $e) {
  http_response_code(400);
  $msg = $e->getMessage(); if (strpos($msg, ']') !== false) $msg = trim(substr($msg, strrpos($msg, ']') + 1));
  $out = ['error' => $msg];
}
echo json_encode($out);
