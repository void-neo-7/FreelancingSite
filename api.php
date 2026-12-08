<?php

// Database connection
$SERVER = 'localhost';
$DB = 'AI_FreelancingDB';
$USER = '';  $PASS = '';

// API setup
header('Content-Type: application/json');
if (!extension_loaded('pdo_sqlsrv')) { http_response_code(500); echo json_encode(['error' => 'PHP driver pdo_sqlsrv is not loaded. Copy the DLL into xampp/php/ext, add extension=pdo_sqlsrv to php.ini, then restart Apache.']); exit; }
try {
  $pdo = new PDO("sqlsrv:Server=$SERVER;Database=$DB;TrustServerCertificate=1;Encrypt=0", $USER !== '' ? $USER : null, $USER !== '' ? $PASS : null,
    [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::SQLSRV_ATTR_FETCHES_NUMERIC_TYPE => true]);
} catch (Exception $e) {
  http_response_code(500);
  echo json_encode(['error' => 'DB connection failed: ' . $e->getMessage()]);
  exit;
}

// Database helper functions
function q($sql, $p = []) { global $pdo; $st = $pdo->prepare($sql); $st->execute($p);
  return $st->columnCount() ? $st->fetchAll(PDO::FETCH_ASSOC) : []; }
function one($sql, $p = []) { $r = q($sql, $p); return $r ? $r[0] : null; }
function newId($sql, $p) { global $pdo; q($sql, $p); return (int)$pdo->lastInsertId(); }
function fail($m) { throw new Exception($m); }

// Read the request
$route = $_GET['route'] ?? ''; $m = $_SERVER['REQUEST_METHOD'];
$b = json_decode(file_get_contents('php://input'), true) ?: [];
$out = null;
try {
  // Dashboard and reports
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

  // Freelancer and client management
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

  // Project management
  elseif ($m === 'GET' && $route === '/projects') $out = q("SELECT p.*, c.ClientName, c.OrganizationName, s.ServiceName,
      (SELECT COUNT(*) FROM Proposal x WHERE x.ProjectID=p.ProjectID) ProposalCount
      FROM Project p JOIN Client c ON c.ClientID=p.ClientID JOIN AIService s ON s.ServiceID=p.ServiceID ORDER BY p.PostedDate DESC, p.ProjectID DESC");
  elseif ($m === 'GET' && preg_match('#^/projects/(\d+)$#', $route, $x)) {
    $id = [$x[1]];
    $out = ['project' => one("SELECT p.*, c.ClientName, c.OrganizationName, s.ServiceName FROM Project p JOIN Client c ON c.ClientID=p.ClientID JOIN AIService s ON s.ServiceID=p.ServiceID WHERE p.ProjectID=?", $id),
      'requirements' => q("SELECT r.*, k.SkillName FROM ProjectRequirement r JOIN AISkill k ON k.SkillID=r.SkillID WHERE r.ProjectID=?", $id),
      'proposals' => q("SELECT pr.*, f.FullName, dbo.fn_GetFreelancerAverageRating(f.FreelancerID) AvgRating FROM Proposal pr JOIN Freelancer f ON f.FreelancerID=pr.FreelancerID WHERE pr.ProjectID=? ORDER BY pr.SubmissionDate", $id)];
  }
  elseif ($m === 'POST' && $route === '/projects') {
    $r = one('EXEC sp_RegisterNewProject ?,?,?,?,?,?', [$b['ClientID'], $b['ServiceID'], $b['ProjectTitle'], $b['ProjectDescription'], $b['Budget'], $b['Deadline']]);
    $pid = (int)$r['NewProjectID'];
    foreach ($b['requirements'] ?? [] as $s) q('INSERT INTO ProjectRequirement (ProjectID,SkillID,RequiredLevel) VALUES (?,?,?)', [$pid, $s['SkillID'], $s['RequiredLevel']]);
    $out = ['NewProjectID' => $pid];
  }

  // Proposal management
  elseif ($m === 'POST' && $route === '/proposals') {
    $pj = one('SELECT ProjectStatus FROM Project WHERE ProjectID=?', [$b['ProjectID']]);
    if (!$pj || $pj['ProjectStatus'] !== 'Open') fail('Proposals can only be submitted to Open projects.');
    $fa = one('SELECT AccountStatus FROM Freelancer WHERE FreelancerID=?', [$b['FreelancerID']]);
    if (!$fa || $fa['AccountStatus'] !== 'Active') fail('Only Active freelancers can submit proposals.');
    $out = ['ProposalID' => newId("INSERT INTO Proposal (ProjectID,FreelancerID,ProposedAmount,EstimatedDays,ProposalMessage,SubmissionDate,ProposalStatus) VALUES (?,?,?,?,?,CAST(GETDATE() AS DATE),'Pending')",
      [$b['ProjectID'], $b['FreelancerID'], $b['ProposedAmount'], $b['EstimatedDays'], $b['ProposalMessage']])];
  }
  elseif ($m === 'POST' && preg_match('#^/proposals/(\d+)/accept$#', $route, $x)) {
    $pr = one('SELECT ProjectID, ProposalStatus FROM Proposal WHERE ProposalID=?', [$x[1]]);
    if (!$pr || $pr['ProposalStatus'] !== 'Pending') fail('Only pending proposals can be accepted.');
    if (one("SELECT 1 x FROM Proposal p JOIN Assignment a ON a.ProposalID=p.ProposalID WHERE p.ProjectID=? AND a.AssignmentStatus<>'Cancelled'", [$pr['ProjectID']])) fail('This project already has an active assignment.');
    q("INSERT INTO Assignment (ProposalID,AssignedDate,AssignmentStatus) VALUES (?,CAST(GETDATE() AS DATE),'In Progress')", [$x[1]]);
    q("UPDATE Proposal SET ProposalStatus='Rejected' WHERE ProjectID=? AND ProposalID<>? AND ProposalStatus='Pending'", [$pr['ProjectID'], $x[1]]);
    $out = ['ok' => true];
  }
  elseif ($m === 'POST' && preg_match('#^/proposals/(\d+)/reject$#', $route, $x)) {
    q("UPDATE Proposal SET ProposalStatus='Rejected' WHERE ProposalID=? AND ProposalStatus='Pending'", [$x[1]]); $out = ['ok' => true];
  }

  // Assignments and payments
  elseif ($m === 'GET' && $route === '/assignments') $out = q("SELECT a.AssignmentID, a.AssignedDate, a.AssignmentStatus, pj.ProjectID, pj.ProjectTitle, c.ClientName,
      f.FullName FreelancerName, p.ProposedAmount AgreedAmount,
      ISNULL((SELECT SUM(Amount) FROM Payment WHERE AssignmentID=a.AssignmentID AND PaymentStatus='Paid'),0) TotalPaid,
      dbo.fn_GetRemainingAssignmentBalance(a.AssignmentID) Remaining
      FROM Assignment a JOIN Proposal p ON p.ProposalID=a.ProposalID JOIN Project pj ON pj.ProjectID=p.ProjectID
      JOIN Client c ON c.ClientID=pj.ClientID JOIN Freelancer f ON f.FreelancerID=p.FreelancerID ORDER BY a.AssignmentID DESC");
  elseif ($m === 'GET' && $route === '/payments') $out = q("SELECT py.*, pj.ProjectTitle FROM Payment py JOIN Assignment a ON a.AssignmentID=py.AssignmentID
      JOIN Proposal p ON p.ProposalID=a.ProposalID JOIN Project pj ON pj.ProjectID=p.ProjectID ORDER BY py.PaymentID DESC");
  elseif ($m === 'POST' && $route === '/payments') {
    $rem = one('SELECT dbo.fn_GetRemainingAssignmentBalance(?) R', [$b['AssignmentID']])['R'];
    if ((float)$b['Amount'] <= 0) fail('Amount must be greater than zero.');
    if ((float)$b['Amount'] > (float)$rem) fail("Amount exceeds the remaining balance ($rem).");
    $ref = 'LNK-PAY-' . date('Ymd') . '-' . rand(1000, 9999);
    $out = ['PaymentID' => newId("INSERT INTO Payment (AssignmentID,Amount,PaymentDate,PaymentMethod,PaymentStatus,TransactionReference) VALUES (?,?,CAST(GETDATE() AS DATE),?,'Paid',?)",
      [$b['AssignmentID'], $b['Amount'], $b['PaymentMethod'], $ref])];
  }

  // Reviews
  elseif ($m === 'GET' && $route === '/reviews') $out = q("SELECT rv.*, pj.ProjectTitle FROM Review rv JOIN Assignment a ON a.AssignmentID=rv.AssignmentID
      JOIN Proposal p ON p.ProposalID=a.ProposalID JOIN Project pj ON pj.ProjectID=p.ProjectID ORDER BY rv.ReviewID DESC");
  elseif ($m === 'POST' && $route === '/reviews') {
    $a = one('SELECT AssignmentStatus FROM Assignment WHERE AssignmentID=?', [$b['AssignmentID']]);
    if (!$a || $a['AssignmentStatus'] !== 'Completed') fail('Reviews can only be added to completed assignments.');
    $out = ['ReviewID' => newId('INSERT INTO Review (AssignmentID,ReviewerType,Rating,Comment,ReviewDate) VALUES (?,?,?,?,CAST(GETDATE() AS DATE))',
      [$b['AssignmentID'], $b['ReviewerType'], $b['Rating'], $b['Comment']])];
  }

  // Skills and services
  elseif ($m === 'POST' && $route === '/skills') $out = ['SkillID' => newId('INSERT INTO AISkill (SkillName,SkillCategory,Description) VALUES (?,?,?)', [$b['SkillName'], $b['SkillCategory'], $b['Description']])];
  elseif ($m === 'PUT' && preg_match('#^/skills/(\d+)$#', $route, $x)) { q('UPDATE AISkill SET SkillName=?,SkillCategory=?,Description=? WHERE SkillID=?', [$b['SkillName'], $b['SkillCategory'], $b['Description'], $x[1]]); $out = ['ok' => true]; }
  elseif ($m === 'DELETE' && preg_match('#^/skills/(\d+)$#', $route, $x)) {
    if (one('SELECT TOP 1 1 x FROM FreelancerSkill WHERE SkillID=?', [$x[1]]) || one('SELECT TOP 1 1 x FROM ProjectRequirement WHERE SkillID=?', [$x[1]])) fail('This skill is used by freelancers or projects, so it cannot be deleted.');
    q('DELETE FROM AISkill WHERE SkillID=?', [$x[1]]); $out = ['ok' => true];
  }
  elseif ($m === 'POST' && $route === '/services') $out = ['ServiceID' => newId('INSERT INTO AIService (ServiceName,ServiceCategory,Description) VALUES (?,?,?)', [$b['ServiceName'], $b['ServiceCategory'], $b['Description']])];
  elseif ($m === 'PUT' && preg_match('#^/services/(\d+)$#', $route, $x)) { q('UPDATE AIService SET ServiceName=?,ServiceCategory=?,Description=? WHERE ServiceID=?', [$b['ServiceName'], $b['ServiceCategory'], $b['Description'], $x[1]]); $out = ['ok' => true]; }
  elseif ($m === 'DELETE' && preg_match('#^/services/(\d+)$#', $route, $x)) {
    if (one('SELECT TOP 1 1 x FROM FreelancerService WHERE ServiceID=?', [$x[1]]) || one('SELECT TOP 1 1 x FROM Project WHERE ServiceID=?', [$x[1]])) fail('This service is used by freelancers or projects, so it cannot be deleted.');
    q('DELETE FROM AIService WHERE ServiceID=?', [$x[1]]); $out = ['ok' => true];
  }

  // Freelancer profile management
  elseif ($m === 'GET' && preg_match('#^/freelancers/(\d+)$#', $route, $x)) $out = [
    'f' => one('SELECT * FROM Freelancer WHERE FreelancerID=?', [$x[1]]),
    'skills' => q('SELECT fs.*, s.SkillName FROM FreelancerSkill fs JOIN AISkill s ON s.SkillID=fs.SkillID WHERE fs.FreelancerID=?', [$x[1]]),
    'services' => q('SELECT fv.*, s.ServiceName FROM FreelancerService fv JOIN AIService s ON s.ServiceID=fv.ServiceID WHERE fv.FreelancerID=?', [$x[1]])];
  elseif ($m === 'PUT' && preg_match('#^/freelancers/(\d+)$#', $route, $x)) {
    q('UPDATE Freelancer SET FullName=?,Email=?,Phone=?,Location=?,Bio=?,AccountStatus=? WHERE FreelancerID=?', [$b['FullName'], $b['Email'], $b['Phone'], $b['Location'], $b['Bio'], $b['AccountStatus'], $x[1]]); $out = ['ok' => true];
  }
  elseif ($m === 'POST' && preg_match('#^/freelancers/(\d+)/skills$#', $route, $x)) {
    if (one('SELECT 1 x FROM FreelancerSkill WHERE FreelancerID=? AND SkillID=?', [$x[1], $b['SkillID']])) q('UPDATE FreelancerSkill SET ExperienceYears=? WHERE FreelancerID=? AND SkillID=?', [$b['ExperienceYears'] ?: 0, $x[1], $b['SkillID']]);
    else q('INSERT INTO FreelancerSkill (FreelancerID,SkillID,ExperienceYears) VALUES (?,?,?)', [$x[1], $b['SkillID'], $b['ExperienceYears'] ?: 0]);
    $out = ['ok' => true];
  }
  elseif ($m === 'DELETE' && preg_match('#^/freelancers/(\d+)/skills/(\d+)$#', $route, $x)) { q('DELETE FROM FreelancerSkill WHERE FreelancerID=? AND SkillID=?', [$x[1], $x[2]]); $out = ['ok' => true]; }
  elseif ($m === 'POST' && preg_match('#^/freelancers/(\d+)/services$#', $route, $x)) {
    if (one('SELECT 1 x FROM FreelancerService WHERE FreelancerID=? AND ServiceID=?', [$x[1], $b['ServiceID']])) q('UPDATE FreelancerService SET StartingPrice=? WHERE FreelancerID=? AND ServiceID=?', [$b['StartingPrice'], $x[1], $b['ServiceID']]);
    else q('INSERT INTO FreelancerService (FreelancerID,ServiceID,StartingPrice) VALUES (?,?,?)', [$x[1], $b['ServiceID'], $b['StartingPrice']]);
    $out = ['ok' => true];
  }
  elseif ($m === 'DELETE' && preg_match('#^/freelancers/(\d+)/services/(\d+)$#', $route, $x)) { q('DELETE FROM FreelancerService WHERE FreelancerID=? AND ServiceID=?', [$x[1], $x[2]]); $out = ['ok' => true]; }
  elseif ($m === 'DELETE' && preg_match('#^/freelancers/(\d+)$#', $route, $x)) {
    if (one('SELECT TOP 1 1 x FROM Proposal WHERE FreelancerID=?', [$x[1]])) fail('This freelancer has proposals or assignments, so it cannot be deleted. Set the account to Suspended instead.');
    q('DELETE FROM FreelancerSkill WHERE FreelancerID=?', [$x[1]]); q('DELETE FROM FreelancerService WHERE FreelancerID=?', [$x[1]]); q('DELETE FROM Freelancer WHERE FreelancerID=?', [$x[1]]); $out = ['ok' => true];
  }

  // Client profile management
  elseif ($m === 'PUT' && preg_match('#^/clients/(\d+)$#', $route, $x)) {
    q('UPDATE Client SET ClientName=?,Email=?,Phone=?,OrganizationName=?,Location=?,AccountStatus=? WHERE ClientID=?', [$b['ClientName'], $b['Email'], $b['Phone'], $b['OrganizationName'], $b['Location'], $b['AccountStatus'], $x[1]]); $out = ['ok' => true];
  }
  elseif ($m === 'DELETE' && preg_match('#^/clients/(\d+)$#', $route, $x)) {
    if (one('SELECT TOP 1 1 x FROM Project WHERE ClientID=?', [$x[1]])) fail('This client has posted projects, so it cannot be deleted. Set the account to Suspended instead.');
    q('DELETE FROM Client WHERE ClientID=?', [$x[1]]); $out = ['ok' => true];
  }

  // Project updates
  elseif ($m === 'POST' && preg_match('#^/projects/(\d+)/requirements$#', $route, $x)) {
    q('INSERT INTO ProjectRequirement (ProjectID,SkillID,RequiredLevel) VALUES (?,?,?)', [$x[1], $b['SkillID'], $b['RequiredLevel']]); $out = ['ok' => true];
  }
  elseif ($m === 'DELETE' && preg_match('#^/requirements/(\d+)$#', $route, $x)) { q('DELETE FROM ProjectRequirement WHERE RequirementID=?', [$x[1]]); $out = ['ok' => true]; }
  elseif ($m === 'POST' && preg_match('#^/projects/(\d+)/cancel$#', $route, $x)) {
    $pj = one('SELECT ProjectStatus FROM Project WHERE ProjectID=?', [$x[1]]);
    if (!$pj || $pj['ProjectStatus'] !== 'Open') fail('Only Open projects can be cancelled.');
    q("UPDATE Project SET ProjectStatus='Cancelled' WHERE ProjectID=?", [$x[1]]);
    q("UPDATE Proposal SET ProposalStatus='Rejected' WHERE ProjectID=? AND ProposalStatus='Pending'", [$x[1]]); $out = ['ok' => true];
  }
  elseif ($m === 'DELETE' && preg_match('#^/projects/(\d+)$#', $route, $x)) {
    if (one('SELECT TOP 1 1 x FROM Proposal WHERE ProjectID=?', [$x[1]])) fail('This project has proposals, so it cannot be deleted. Cancel it instead.');
    q('DELETE FROM ProjectRequirement WHERE ProjectID=?', [$x[1]]); q('DELETE FROM Project WHERE ProjectID=?', [$x[1]]); $out = ['ok' => true];
  }

  // Payment and review records
  elseif ($m === 'DELETE' && preg_match('#^/payments/(\d+)$#', $route, $x)) {
    $py = one('SELECT PaymentStatus FROM Payment WHERE PaymentID=?', [$x[1]]);
    if (!$py || $py['PaymentStatus'] === 'Paid') fail('Paid payments are financial records and cannot be deleted.');
    q('DELETE FROM Payment WHERE PaymentID=?', [$x[1]]); $out = ['ok' => true];
  }
  elseif ($m === 'DELETE' && preg_match('#^/reviews/(\d+)$#', $route, $x)) { q('DELETE FROM Review WHERE ReviewID=?', [$x[1]]); $out = ['ok' => true]; }

  else { http_response_code(404); $out = ['error' => 'Unknown route: ' . $route]; }
}

// Return the API response
catch (Exception $e) {
  http_response_code(400);
  $msg = $e->getMessage(); if (strpos($msg, ']') !== false) $msg = trim(substr($msg, strrpos($msg, ']') + 1));
  $out = ['error' => $msg];
}
echo json_encode($out);
