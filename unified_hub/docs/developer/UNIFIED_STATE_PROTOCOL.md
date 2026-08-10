# UNIFIED STATE PROTOCOL v1.0
## 34-Agent Coordinated Security Assessment Architecture

---

## EXECUTIVE SUMMARY

The Unified State Protocol enables 34 independent security agents to coordinate findings, share intelligence, and execute complex workflows without direct agent-to-agent communication.

**Core Principle**: Agents are loosely coupled via shared state files (NDJSON + JSON), enabling:
- ✅ Asynchronous peer discovery and delegation
- ✅ Resilience (individual agent failure doesn't break workflow)
- ✅ Parallelizability (4-7 agents run simultaneously)
- ✅ Evidence traceability (every finding has file:line citations)
- ✅ Unified reporting (all findings feed single output format)

---

## ARCHITECTURE

```
┌─────────────────────────────────────────────────────────────────┐
│                   UNIFIED STATE LAYER                           │
│                                                                  │
│  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────┐  │
│  │ session.json     │  │ evidence/        │  │ agent_       │  │
│  │ (workflow state) │  │ findings.ndjson  │  │ registry.json│  │
│  │                  │  │ (all findings)   │  │ (agent meta) │  │
│  └──────────────────┘  └──────────────────┘  └──────────────┘  │
│           ▲                     ▲                     ▲          │
│           │                     │                     │          │
└───────────┼─────────────────────┼─────────────────────┼──────────┘
            │                     │                     │
      ┌─────┴──────────────────────┴─────────────────────┴──────────┐
      │                     34 AGENTS                                │
      │                                                              │
      │  ┌──────────────────┐  ┌──────────────┐  ┌───────────────┐  │
      │  │  Security        │  │   API        │  │  Secure Code  │  │
      │  │  Orchestrator    │  │   Security   │  │  Reviewer     │  │
      │  │  (Hub)           │  │  Orchestrator│  │               │  │
      │  └──────────────────┘  └──────────────┘  └───────────────┘  │
      │                                                              │
      │  ┌──────────────────┐  ┌──────────────┐  ┌───────────────┐  │
      │  │ Multi-Cloud      │  │  Network     │  │   Threat      │  │
      │  │ Security         │  │  Security    │  │   Model       │  │
      │  │                  │  │  Intel       │  │   Mentor      │  │
      │  └──────────────────┘  └──────────────┘  └───────────────┘  │
      │                                                              │
      │  ... + 28 more specialized agents                            │
      └──────────────────────────────────────────────────────────────┘
```

---

## STATE FILES

### 1. `session.json` - Workflow State
**Location**: `unified_hub/state/session.json`  
**Purpose**: Centralized workflow orchestration and progress tracking

**Key Fields**:
- `session_id`: Unique workflow run ID
- `current_phase`: Where we are in the DAG (phase_1_scope_auth → phase_7_reporting)
- `current_agent`: Who's executing now
- `scope`: Target URL, auth token (hashed), authorized domains, rate limits
- `permissions`: What agents can do (NO destructive tests, NO PII access, etc.)
- `execution_plan`: Phases, next phase, agents in phase
- `findings_summary`: Count by severity (CRITICAL, HIGH, MEDIUM, LOW, INFO)
- `agent_progress`: Status of each agent (ACTIVE, COMPLETED, FAILED)

**Agents Read**: Every agent reads `session.json` at startup for scope/permissions  
**Agents Write**: Orchestrator updates as phases complete. Progress trackers write heartbeats.

---

### 2. `evidence/findings.ndjson` - All Findings
**Location**: `unified_hub/evidence/findings.ndjson`  
**Format**: One JSON object per line (NDJSON = JSON newlines)  
**Purpose**: Append-only evidence ledger for all discovered findings

**Line Format** (each line is one finding):
```json
{"id":"API-001","timestamp":"2026-08-10T14:35:00Z","agent":"API Security Orchestrator","severity":"HIGH","title":"Unauthenticated endpoint","description":"GET /api/users returns data without authentication","evidence":{"http_request":"GET /api/users","status_code":200},"peer_requests":[{"target_agent":"Secure Code Reviewer","request":"Review /src/api/users.py for SQL injection"}]}
```

**Benefits**:
- **Append-only**: No lock contention (write is atomic)
- **Machine-readable**: External tools can consume NDJSON in real time
- **Audit trail**: Every finding has timestamp + agent + confidence
- **Peer delegation**: Agents write peer_requests to ask others for follow-up

**Agents Read**: 
- Report generators read entire NDJSON for final output
- Correlators read entire NDJSON to find cascading vulnerabilities

**Agents Write**: 
- Every scanner appends ONE line per finding discovered
- Format strictly follows `evidence_schema.json`

---

### 3. `agent_registry.json` - Agent Metadata
**Location**: `unified_hub/schemas/agent_registry.json`  
**Purpose**: Define all 34 agents, their capabilities, input/output contracts

**Key Sections**:
```json
{
  "agents": {
    "orchestrators": [
      {
        "name": "Security Orchestrator",
        "role": "Central Hub - Gate-keeper & workflow conductor",
        "capabilities": ["workflow_planning", "cross_domain_correlation", ...],
        "accepts_input": ["scope_definition", "prior_findings"],
        "produces_output": ["workflow_plan", "phase_transitions"],
        "peer_invokes": ["all agents"],
        "priority": 1
      }
    ],
    "api_scanners": [
      { "name": "API Security Orchestrator", ... },
      { "name": "HTTP Security Tester", ... }
    ],
    ...
  },
  "workflow_flows": {
    "comprehensive_assessment": {
      "phase_1_discovery": ["Security Orchestrator", "Security Recon Analyst"],
      "phase_2_recon_parallel": [...],
      ...
    }
  },
  "communication_rules": {
    "rule_1_hub_authority": "Security Orchestrator owns phase transitions",
    "rule_2_peer_calls": "Agents can invoke peer agents via peer_requests",
    ...
  }
}
```

**Agents Read**:
- Every agent reads this to understand who else exists
- Agents check `peer_invokes` to know who they can delegate to
- Agents check `workflow_flows` to understand phase sequencing

**Agents Write**: 
- (Normally read-only, updated by Orchestrator during workflow design)

---

### 4. `workflow_dag.json` - Execution Graph
**Location**: `unified_hub/workflows/workflow_dag.json`  
**Purpose**: Define the 7-phase workflow DAG with parallel execution

**Key Sections**:
```json
{
  "phases": [
    {
      "phase_id": "phase_1_scope_auth",
      "agents": ["Security Orchestrator"],
      "description": "Gate-keeper: Validate scope, permissions",
      "success_criteria": "Scope approved, no permission conflicts"
    },
    {
      "phase_id": "phase_2_discovery",
      "agents": ["Security Recon Analyst", "ReconForge Orchestrator"],
      "parallel": false,
      "description": "Map all attack surfaces"
    },
    {
      "phase_id": "phase_3_recon_parallel",
      "parallel": true,
      "agents": ["Surface Input Mapper", "Security Arch Intel", "Web Security Architect"],
      "description": "4 parallel recon streams"
    },
    ...
  ]
}
```

**Agents Read**:
- Orchestrator reads entire DAG to sequence phases
- Each agent reads its own phase specs and success criteria

---

## PROTOCOL FLOW

### **Step 1: Workflow Initialization**
```
User/CLI → Security Orchestrator (Central Hub)
  ↓
  Reads: scope (target URL, auth, permissions)
  Writes: session.json with phase_1_scope_auth
  Reads: agent_registry.json to identify available agents
  Reads: workflow_dag.json to plan execution
```

### **Step 2: Phase Execution (Example: Phase 3 Recon Parallel)**
```
Security Orchestrator reads workflow_dag.json
  ↓
  Finds phase_3 has 4 parallel agents:
    ├─ Surface Input Mapper
    ├─ Security Arch Intel
    ├─ Web Security Architect
    └─ Security Intel Hub
  ↓
  Updates session.json: current_phase = "phase_3_recon_parallel"
  ↓
  Invokes all 4 agents in parallel (workflow engine handles concurrency)
  ↓
  Each agent:
    ├─ Reads session.json for scope/permissions
    ├─ Reads prior findings from evidence.ndjson
    ├─ Executes analysis
    ├─ Appends findings to evidence.ndjson
    ├─ (Optional) Writes peer_requests for follow-up
    └─ Logs heartbeat to session.json (agent_progress)
  ↓
  Orchestrator polls session.json:agent_progress for completion
  ↓
  When all agents done → move to phase_4_scanning_parallel
```

### **Step 3: Peer Agent Invocation (Example from Step 2)**
```
During phase_3, Surface Input Mapper discovers API vulnerability:
  ├─ Appends finding to evidence.ndjson with:
  │   {
  │     "id": "INPUT-101",
  │     "peer_requests": [
  │       {
  │         "target_agent": "API Security Orchestrator",
  │         "request": "Deep-dive test this endpoint for injection attacks"
  │       }
  │     ]
  │   }
  │
  └─ Workflow engine (or next agent scanning phase):
      ├─ Reads evidence.ndjson
      ├─ Finds peer_requests
      ├─ Queues requests for target agents
      └─ Agents pick up peer_requests during scanning phase
```

### **Step 4: Correlation Phase (Phase 6)**
```
After phases 2-5 complete, all findings in evidence.ndjson
  ↓
Security Orchestrator reads entire evidence.ndjson:
  ├─ Finds 47 findings from 7 different scanner agents
  ├─ Correlates across domains:
  │   └─ (API finding A) + (Cloud finding B) → Privilege escalation path
  ├─ Updates finding A & B with correlation links
  ├─ Writes summary to session.json:findings_summary
  └─ Invokes Threat Model Mentor to build attack scenarios
```

### **Step 5: Reporting Phase (Phase 7)**
```
All findings in evidence.ndjson, correlated and verified
  ↓
Security Report Critic:
  ├─ Reads evidence.ndjson
  ├─ Validates each finding (confidence scoring)
  ├─ Marks false positives
  └─ Appends validation_status to each finding
  ↓
Security Report Griller:
  ├─ Reads validated evidence.ndjson
  ├─ Generates:
  │   ├─ findings.xlsx (32-sheet Excel master matrix)
  │   ├─ findings.html (interactive dashboard)
  │   ├─ findings.sarif (CI/CD compatible)
  │   ├─ findings.md (executive summary)
  │   └─ summary.json (summary stats)
  └─ Writes report paths to session.json
```

---

## AGENT IMPLEMENTATION GUIDELINES

### **Every Agent MUST**:

1. **Read Session at Startup**
   ```python
   import json
   
   with open("unified_hub/state/session.json") as f:
       session = json.load(f)
   
   target_url = session["scope"]["target_url"]
   auth_token = session["scope"]["auth_token_hash"]
   rate_limit = session["permissions"]["rate_limit_per_minute"]
   ```

2. **Respect Scope & Permissions**
   ```python
   # DO NOT test unauthorized_domains
   if domain not in session["permissions"]["authorized_domains"]:
       return  # Skip
   
   # DO NOT destructive tests unless allowed
   if not session["permissions"]["destructive_tests_allowed"]:
       return  # Skip DELETE/PUT/POST that modifies
   
   # DO NOT capture PII
   if session["permissions"]["do_not_access_pii"]:
       # Redact sensitive fields from findings
       finding["evidence"]["response"] = redact_pii(finding["evidence"]["response"])
   ```

3. **Write Findings in Standard Schema**
   ```python
   import json
   from datetime import datetime
   
   finding = {
       "id": "AGENT_NAME-001",
       "timestamp": datetime.utcnow().isoformat() + "Z",
       "agent": "Your Agent Name",
       "finding_type": "injection",  # One of: auth, authz, injection, crypto, data_exposure, etc.
       "severity": "CRITICAL",  # CRITICAL, HIGH, MEDIUM, LOW, INFO
       "confidence": "HIGH",  # HIGH, MEDIUM, LOW
       "title": "SQL Injection in /api/users",
       "description": "...",
       "impact": "Attacker can extract all user data",
       "target": {
           "type": "endpoint",
           "url": "https://api.example.com/api/users",
           "method": "GET"
       },
       "evidence": {
           "http_request": "GET /api/users?name=' OR '1'='1",
           "http_response": "200 OK",
           "status_code": 200,
           "payload": "' OR '1'='1"
       },
       "remediation": {
           "priority": 1,
           "recommendation": "Use parameterized queries",
           "owasp_reference": "A03:2021 Injection",
           "cwe_id": "CWE-89"
       },
       "metadata": {
           "session_id": session["session_id"],
           "workflow": "comprehensive_assessment",
           "tags": ["api", "injection"]
       }
   }
   
   # Append to NDJSON (atomic write)
   with open("unified_hub/evidence/findings.ndjson", "a") as f:
       f.write(json.dumps(finding) + "\n")
   ```

4. **Request Peer Agent Follow-up (Optional)**
   ```python
   # If you want another agent to deep-dive this finding:
   finding["peer_requests"] = [
       {
           "target_agent": "Secure Code Reviewer",
           "request": "Review /src/api/users.py for SQL injection patterns",
           "finding_id": "AGENT_NAME-001"
       }
   ]
   ```

5. **Update Agent Progress in Session**
   ```python
   import json
   from datetime import datetime
   
   # Read current session
   with open("unified_hub/state/session.json") as f:
       session = json.load(f)
   
   # Update your agent's progress
   session["agent_progress"]["Your Agent Name"] = {
       "status": "ACTIVE",  # or COMPLETED, FAILED
       "started_at": "...",
       "findings_count": 5,
       "last_heartbeat": datetime.utcnow().isoformat() + "Z"
   }
   
   # Write back (WARNING: not atomic, use file locking in production)
   with open("unified_hub/state/session.json", "w") as f:
       json.dump(session, f, indent=2)
   ```

---

## PHASE SEQUENCES & PARALLELIZATION

### Phase 1: Scope & Authorization Check (**Sequential**)
- **Duration**: 2 minutes
- **Agents**: Security Orchestrator
- **Gate-keeper**: Validates permissions before any scanning starts
- **Output**: Locked scope for entire workflow

### Phase 2: Discovery (**Sequential**)
- **Duration**: 10 minutes
- **Agents**: Security Recon Analyst, ReconForge Orchestrator
- **Goal**: Map all attack surfaces (endpoints, pages, cloud resources)
- **Output**: Complete asset inventory

### Phase 3: Reconnaissance (**Parallel, 4 streams**)
- **Duration**: 15 minutes (parallel)
- **Agents**: 
  - Stream 1: Surface Input Mapper
  - Stream 2: Security Arch Intel
  - Stream 3: Web Security Architect
  - Stream 4: Security Intel Hub
- **Max concurrent**: 4
- **Goal**: Parallel recon on discovered surfaces

### Phase 4: Active Scanning (**Parallel, 7 streams**)
- **Duration**: 30 minutes (parallel)
- **Agents**: 
  - Stream 1: API Security Orchestrator
  - Stream 2: HTTP Security Tester
  - Stream 3: Secure Code Reviewer
  - Stream 4: Multi-Cloud Security
  - Stream 5: System Security Intel
  - Stream 6: Network Security Intel
  - Stream 7: Web Security Analyst
- **Max concurrent**: 7
- **Rate limit**: 60 req/min global, 10 req/min per agent
- **Goal**: Parallel vulnerability scanning across all domains

### Phase 5: Specialized Scanning (**Parallel, conditional**)
- **Duration**: 20 minutes (parallel)
- **Agents** (only if tech stack matches):
  - Salesforce Security AI (if Salesforce found)
  - IoT Security Intel (if IoT devices found)
  - Wireless Security Intel (if WiFi/BLE found)
  - AI ML Security Mentor (if ML models found)
  - Abuse Crypto Reviewer (if custom crypto found)
  - Voice AI Red Team (if voice interface found)
  - Prompt Scenario Agent (if LLM endpoints found)
- **Max concurrent**: 7
- **Goal**: Deep-dive into specialized domains

### Phase 6: Correlation & Risk Aggregation (**Sequential**)
- **Duration**: 10 minutes
- **Agents**: 
  - Security Orchestrator (correlate findings)
  - Threat Model Mentor (build attack paths)
  - Zero Trust Enforcer (validate access controls)
  - Security Drift Monitor (compliance check)
  - Auth Access Playbook (identity gaps)
- **Goal**: Cross-domain correlation and systemic risk assessment

### Phase 7: Reporting (**Sequential**)
- **Duration**: 15 minutes
- **Agents**:
  - Security Report Critic (validation)
  - Security Report Griller (report generation)
  - Pentest Evidence Coach (evidence review)
  - Security Scenario Planner (business impact)
- **Output**: findings.xlsx, findings.html, findings.sarif, findings.md, summary.json

**Total Estimated Runtime**: ~2 hours (with parallelization)

---

## COMMUNICATION RULES

| Rule | Details |
|------|---------|
| **Rule 1: Hub Authority** | Security Orchestrator owns phase transitions and scope enforcement. No agent can skip to next phase. |
| **Rule 2: Peer Calls** | Agents can invoke peer agents directly via `peer_requests` in findings. Async (don't wait for response). |
| **Rule 3: State Sharing** | All agents read/write to shared `evidence.ndjson` and `session.json`. |
| **Rule 4: Async Execution** | Peer calls are async—requesting agent doesn't block on response. |
| **Rule 5: Escalation** | Critical findings auto-escalate to Orchestrator for remediation priority. |
| **Rule 6: No Cycles** | Workflow engine prevents circular agent invocations (A→B→C→A is forbidden). |
| **Rule 7: Logging** | All agent transitions logged to `logs/workflow.log` with timestamps. |

---

## ERROR HANDLING

| Scenario | Action |
|----------|--------|
| **Agent timeout** (>45 min) | Skip agent, continue workflow, log error |
| **Critical finding** | Auto-escalate to Orchestrator for emergency remediation |
| **Scope violation** | STOP workflow immediately, quarantine findings |
| **Permission denied** | Mark finding as "requires_authorization", continue |
| **Rate limit exceeded** | Backoff exponentially, retry with lower rate |
| **Invalid finding schema** | Reject finding, log validation error, continue |

---

## MONITORING & LOGGING

**Log Location**: `unified_hub/logs/workflow.log`

**Heartbeat Interval**: Every 30 seconds (agents write to `session.json`)  
**Timeout per Agent**: 45 minutes  
**Max Concurrent Agents**: 7  
**Rate Limit Global**: 200 requests/minute  

---

## EXAMPLE: Complete Finding NDJSON Entry

```json
{
  "id": "API-SECURITY-001",
  "timestamp": "2026-08-10T14:35:22Z",
  "agent": "API Security Orchestrator",
  "finding_type": "broken_object_level",
  "severity": "CRITICAL",
  "confidence": "HIGH",
  "title": "IDOR: User can access any user's profile via ID",
  "description": "GET /api/v1/users/{id} returns sensitive profile data without verifying ownership. Attacker can enumarate all user IDs and extract data.",
  "impact": "Complete user data breach: names, emails, phone numbers, addresses, payment methods",
  "target": {
    "type": "endpoint",
    "url": "https://api.example.com/api/v1/users/123",
    "method": "GET",
    "path": "src/api/routes/users.py",
    "line": 45
  },
  "evidence": {
    "http_request": "GET /api/v1/users/456 HTTP/1.1\nAuthorization: Bearer eyJhbGc...",
    "http_response": "HTTP/1.1 200 OK\nContent-Type: application/json\n{}",
    "status_code": 200,
    "payload": "456 (other user's ID)",
    "code_snippet": "def get_user(user_id):\n    user = User.query.get(user_id)  # NO authorization check\n    return jsonify(user)"
  },
  "remediation": {
    "priority": 1,
    "recommendation": "1. Add authorization check: verify current_user.id == user_id before returning data. 2. Use role-based access control (RBAC). 3. Return 403 if unauthorized.",
    "owasp_reference": "OWASP API Top 10 2023 - A1: Broken Object Level Authorization",
    "cwe_id": "CWE-639"
  },
  "correlation": {
    "related_findings": ["AUTH-002", "API-DESIGN-001"],
    "root_cause_of": ["DATA-EXPOSURE-005"],
    "cascading_risk": "This IDOR enables attackers to enumerate all users, extract emails (used for phishing), and combine with leaked password databases"
  },
  "metadata": {
    "session_id": "sess_20260810_001",
    "workflow": "comprehensive_assessment",
    "test_case_id": "test_idor_user_enumeration",
    "tags": ["api", "idor", "authorization", "critical-blast-radius"]
  },
  "peer_requests": [
    {
      "target_agent": "Secure Code Reviewer",
      "request": "Review src/api/routes/users.py for all authorization checks on user access",
      "finding_id": "API-SECURITY-001"
    },
    {
      "target_agent": "Threat Model Mentor",
      "request": "Model attack path: enumerate users via IDOR → extract emails → phishing campaign",
      "finding_id": "API-SECURITY-001"
    }
  ]
}
```

---

## NEXT STEPS

1. **Hub Agent Enhancement** (Phase 2 - next document)
   - Upgrade Security Orchestrator with workflow orchestration instructions
   
2. **Agent Integration** (Phase 3 - next document)
   - Update all 34 agents with unified protocol references
   
3. **Launcher CLI** (Phase 4 - next document)
   - Build PowerShell CLI to start workflows and monitor progress

4. **Testing** (Phase 5 - next document)
   - End-to-end test with sample security assessment

