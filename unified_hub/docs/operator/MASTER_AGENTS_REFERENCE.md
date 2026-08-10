# 34 AGENTS - COMPLETE REFERENCE GUIDE
## System Architecture, Agent Purposes, Interconnections & Deployment Strategy

**Last Updated**: 2026-08-10  
**Status**: All 34 agents integrated with unified protocol ✅  
**Integration Script**: `integrate_all_agents_v2.py` (34/34 agents updated)

---

## QUESTION 1: ZIP FILES vs EXTRACTED - RECOMMENDATION

### Current State
- **34 .zip files** in `c:\Users\u118938\AI Agents\` (main deployment location)
- During integration: Extract → Update → Re-zip → Delete temp (automatic cleanup)
- Backup: `.bak` files created during last run

### RECOMMENDATION: **KEEP ZIP FILES ONLY** ✅

| Aspect | Zip Files | Extracted Folders |
|--------|-----------|-------------------|
| **Storage** | Compact (~5-10 MB per agent) | Large (~50-100 MB per agent) |
| **Deployment** | Direct upload to Copilot Studio | Manual re-zip required |
| **Portability** | Easy to share/move/backup | Unwieldy sprawl |
| **Edit Speed** | Slower (re-extract each time) | Faster (direct edit) |
| **Development** | Not ideal | Better for active dev |
| **Production** | **IDEAL** ✓ | Not recommended |

### Why Zip Is Better For This System

1. **Copilot Studio Requires Zips** - Direct upload format
2. **Cleaner Project Structure** - No sprawling extracted directories in source folder
3. **Easier Version Control** - Single file represents agent state
4. **Faster Integration** - Script extracts → updates → rezips in isolation
5. **Safe Backups** - Keep `.bak` as safety (overwrite if issues found)

### Implementation Strategy

```
Production Deployment:
├── c:\Users\u118938\AI Agents\
│   ├── Security Orchestrator.zip        ← Ready for Studio
│   ├── API Security Orchestrator.zip    ← Ready for Studio
│   ├── HTTP Security Tester.zip         ← Ready for Studio
│   ├── ... (32 more .zip files)
│   │
│   └── unified_hub/                     ← Local coordination hub
│       ├── state/                       (workflow state)
│       ├── evidence/                    (findings)
│       ├── schemas/                     (registries & DAGs)
│       ├── logs/                        (execution logs)
│       ├── reports/                     (generated outputs)
│       └── integrate_all_agents_v2.py   (maintenance tool)
```

**Action**: Keep all 34 .zip files. Delete any extracted folders if they exist. Backup originals as `.bak` before re-running integration if you need safety net.

---

## QUESTION 2: PHASES & AGENT INTERCONNECTIONS

### TOTAL PHASES: 7

All workflows follow this **7-phase DAG** (Directed Acyclic Graph):

---

### PHASE 1: SCOPE & AUTH (Gate-keeper)
**Duration**: ~2 minutes | **Parallel**: ❌ Sequential | **Agents**: 1

**Purpose**: Validate authorization model, establish scope boundaries, ensure safe testing

**Agent**:
- **Security Orchestrator** — Central hub
  - Role: Validates target authorization, obtains credentials, sets rate limits
  - Output: `session.json` (workflow state), scope enforcement rules
  - Peer Invokes: (none - Phase 1 is gate-keeper only)
  - Gate Logic: STOPS workflow if scope violation detected

**Input**: User-provided (target URL, auth token, scope boundaries)  
**Output**: Approved `session.json` ready for Phase 2

**Scope Enforcement Rules Established**:
```json
{
  "authorized_domains": ["*.api.example.com"],
  "rate_limit_per_minute": 60,
  "destructive_tests_allowed": false,
  "do_not_access_pii": true,
  "mfa_required": true,
  "session_valid_until": "2026-08-10T14:00:00Z"
}
```

**Gating**: If auth fails → STOP. If scope invalid → STOP. Otherwise → Proceed to Phase 2.

---

### PHASE 2: DISCOVERY (Surface Mapping)
**Duration**: ~10 minutes | **Parallel**: ❌ Sequential | **Agents**: 2

**Purpose**: Map all API surfaces, passive enumeration, technology stack detection

**Agents**:

1. **Security Recon Analyst**
   - Capabilities: Site mapping, endpoint discovery, service enumeration, tech stack detection
   - Reads: `session.json` (scope)
   - Writes: `findings.ndjson` (discovery findings)
   - Peer Invokes: (none in Phase 2)
   - Output: Complete endpoint inventory, tech stack (frameworks, versions, dependencies)

2. **ReconForge Orchestrator**
   - Capabilities: Automated reconnaissance, vulnerability scanning prep, data enrichment
   - Reads: Phase 2 discovery results from `findings.ndjson`
   - Writes: Enriched data to `findings.ndjson`
   - Peer Invokes: None (but Phase 3 reads its output)
   - Output: Prioritized scan targets, enumeration completeness

**Input**: `session.json` (scope) + user credentials  
**Output**: Comprehensive surface inventory stored in `findings.ndjson`

**Value**: Establish baseline of what exists before testing

**Phase Gate**: If no endpoints found → Warning (proceed anyway). If scope violation found → STOP.

---

### PHASE 3: RECON (Parallel Intelligence Gathering)
**Duration**: ~15 minutes | **Parallel**: ✅ 4 agents simultaneously | **Agents**: 4

**Purpose**: Parallel threat intelligence, architecture review, input boundary mapping

**Parallel Stream 1**: Input Mapping
- **Surface Input Mapper**
  - Capabilities: Input surface mapping, parameter validation boundary checking
  - Reads: Endpoint inventory from Phase 2
  - Writes: Input validation findings to `findings.ndjson`
  - Peer Invokes: API Security Orchestrator (Phase 4) for deep testing
  - Focus: Identify injectable parameters, file upload surfaces, XML/JSON inputs

**Parallel Stream 2**: Architecture Analysis
- **Security Arch Intel**
  - Capabilities: Architecture review, design pattern validation
  - Reads: Tech stack + endpoints from Phase 2
  - Writes: Architecture assessment to `findings.ndjson`
  - Peer Invokes: (Phase 6 correlator uses this)
  - Focus: Deployment patterns, service isolation, data flow validation

**Parallel Stream 3**: Web Architecture
- **Web Security Architect**
  - Capabilities: Web application architecture, component security assessment
  - Reads: Web-specific surfaces from Phase 2
  - Writes: Frontend/backend separation issues to `findings.ndjson`
  - Peer Invokes: (Phase 4 for detailed testing)
  - Focus: CORS misconfiguration, CSP analysis, component trust boundaries

**Parallel Stream 4**: Threat Intelligence
- **Security Intel Hub**
  - Capabilities: Threat intel aggregation, vulnerability enrichment
  - Reads: Technology fingerprints from Phase 2
  - Writes: Known vulnerabilities + IOCs to `findings.ndjson`
  - Peer Invokes: (Phase 4 targets these)
  - Focus: Known CVEs in detected versions, public exploits, threat actors targeting stack

**Coordination**: All 4 write to same `findings.ndjson` (append-only, no conflicts)

**Input**: `session.json` + Phase 2 discoveries  
**Output**: Enriched intelligence → feeds Phase 4 & 6

**Phase Gate**: Continue regardless of agent results (intelligence gathering is best-effort)

---

### PHASE 4: SCANNING (Parallel Vulnerability Testing) ⚠ RATE LIMITED
**Duration**: ~30 minutes | **Parallel**: ✅ 7 agents simultaneously | **Agents**: 7  
**CRITICAL**: Global rate limit = 60 req/min, Per-agent limit = 10 req/min (429 backoff required)

**Purpose**: Parallel active scanning for actual vulnerabilities (NO destructive tests per `session.json`)

**This is the HIGH-VALUE phase** — 7 specialized scanners hit different attack surfaces simultaneously.

**Scanner 1**: API Testing
- **API Security Orchestrator**
  - Capabilities: Authentication testing, authorization mapping, injection detection, API design review
  - Reads: Endpoints + prior auth data from Phase 2
  - Writes: API vulnerabilities (auth bypass, IDOR, injection) to `findings.ndjson`
  - Peer Invokes: HTTP Security Tester (for raw HTTP follow-up), Secure Code Reviewer (code analysis)
  - Focus: Broken authentication, broken object-level authorization (IDOR), excessive data exposure
  - Rate Limit: 10 req/min, backoff on 429

**Scanner 2**: HTTP-Level Attacks
- **HTTP Security Tester**
  - Capabilities: HTTP method testing, header injection, CRLF injection, race condition detection
  - Reads: All endpoints from Phase 2
  - Writes: HTTP-level findings to `findings.ndjson`
  - Peer Invokes: (coordinates rate limit with API Orchestrator)
  - Focus: HTTP method misconfigurations, header injection, race conditions on critical operations
  - Rate Limit: 10 req/min, coordinated backoff

**Scanner 3**: Code Analysis
- **Secure Code Reviewer**
  - Capabilities: SOQL injection, SSTI detection, crypto validation, secret exposure, unsafe deserialization
  - Reads: Code repository path, API endpoints
  - Writes: Code security findings to `findings.ndjson`
  - Peer Invokes: (runs in parallel, no rate limit for code analysis)
  - Focus: Static analysis for injection, hardcoded credentials, weak crypto, serialization gadgets
  - Rate Limit: None (local file analysis)

**Scanner 4**: Cloud Security
- **Multi-Cloud Security**
  - Capabilities: AWS security review, Azure security review, GCP security review
  - Reads: Cloud resource metadata, deployment patterns
  - Writes: Cloud misconfiguration findings to `findings.ndjson`
  - Peer Invokes: (Phase 6 for correlation)
  - Focus: Open S3 buckets, exposed Azure storage, IAM misconfiguration, networking rules
  - Rate Limit: 10 req/min for API calls to cloud services

**Scanner 5**: OS/Host Security
- **System Security Intel**
  - Capabilities: Windows hardening check, Linux hardening check, privilege escalation detection
  - Reads: Running services, OS versions from Phase 2
  - Writes: Configuration findings to `findings.ndjson`
  - Peer Invokes: (network scanner for lateral movement testing)
  - Focus: Unpatched systems, weak configurations, privilege escalation paths
  - Rate Limit: 10 req/min for system queries

**Scanner 6**: Network Security
- **Network Security Intel**
  - Capabilities: Network segmentation review, firewall rule analysis, lateral movement detection
  - Reads: Network topology from Phase 2
  - Writes: Network findings to `findings.ndjson`
  - Peer Invokes: (other scanners for multi-step attacks)
  - Focus: Flat network, missing segmentation, open management ports, lateral movement paths
  - Rate Limit: 10 req/min for network queries

**Scanner 7**: Web Application Testing
- **Web Security Analyst**
  - Capabilities: XSS testing, CSRF testing, clickjacking detection, DOM-based vulnerabilities
  - Reads: Web application surfaces from Phase 2
  - Writes: Client-side findings to `findings.ndjson`
  - Peer Invokes: (HTTP Security Tester for raw payloads)
  - Focus: Client-side injection, session fixation, cookie security, CORS misconfigurations
  - Rate Limit: 10 req/min for application probing

**Coordination Model**:
- All 7 write to central `findings.ndjson` (append-only, timestamped)
- Rate limit enforced by reading `session.json:permissions:rate_limit_per_minute`
- If any agent hits 429 → exponential backoff
- Progress tracked in `session.json:agent_progress[agent_name]`

**Input**: `session.json` (scope + rate limits) + Phase 2 discoveries  
**Output**: Vulnerability landscape → `findings.ndjson`

**Phase Gate**: Continue regardless (partial results acceptable)

---

### PHASE 5: SPECIALIZED (Optional Domain-Specific Deep-Dives)
**Duration**: ~20 minutes | **Parallel**: ✅ Up to 9 agents (conditional) | **Agents**: Conditional

**Purpose**: Deep-dive into detected technologies (optional, conditional on what was discovered in Phase 2)

**These agents run ONLY IF their technology was detected**:

1. **Salesforce Security AI** (if Salesforce detected)
   - Analyzes: Apex code, LWC components, SOQL queries
   - Finds: IDOR in Salesforce objects, permission bypass, data leakage

2. **IoT Security Intel** (if IoT endpoints detected)
   - Analyzes: Firmware, device communication, management protocols
   - Finds: Default credentials, firmware backdoors, unenc communication

3. **Wireless Security Intel** (if WiFi/BLE detected)
   - Analyzes: WiFi configuration, Bluetooth security
   - Finds: Weak encryption, rogue AP susceptibility, BLE pairing bypass

4. **AI ML Security Mentor** (if ML models detected)
   - Analyzes: Model inputs, training data pipelines, inference endpoints
   - Finds: Model poisoning vectors, adversarial input bypass, data leakage

5. **Abuse Crypto Reviewer** (if crypto found in code/config)
   - Analyzes: Cryptographic implementations, key management
   - Finds: Weak algorithms, poor random generators, key exposure

6. **Voice AI Red Team** (if voice interfaces detected)
   - Analyzes: Voice command parsing, speaker recognition, payload handling
   - Finds: Voice command injection, spoofing vulnerabilities

7. **Prompt Scenario Agent** (if LLMs/GenAI found)
   - Analyzes: Prompt templates, context injection, jailbreak vectors
   - Finds: Prompt injection, context leakage, instruction override

8. **Attack Simulation Agent** (optional, if prioritized)
   - Runs end-to-end attack simulations based on Phase 4 findings
   - Validates attack chains, tests multi-step exploitation

9. **Security IR Playbook** (optional, if incident response needed)
   - Analyzes: Detection gaps, response procedures
   - Finds: Response time weaknesses, unmonitored attack vectors

**Coordination**: All optional agents write to `findings.ndjson`, read `session.json:tech_stack` to decide whether to run

**Input**: `session.json:tech_stack` (what was detected)  
**Output**: Deep-dive findings for detected tech → `findings.ndjson`

**Phase Gate**: Optional phase, continue regardless

---

### PHASE 6: CORRELATION (Attack Path Analysis) ⚠ CRITICAL PHASE
**Duration**: ~10 minutes | **Parallel**: ✅ 5 agents + Orchestrator | **Agents**: 6

**Purpose**: **CORE VALUE OF UNIFIED SYSTEM** — Find attack chains, systemic risks, escalation paths

**This is where 34 agents' value multiplies**: Individual findings → correlated attack scenarios

**Correlation Agent 1**: Attack Path Modeling
- **Threat Model Mentor**
  - Reads: All findings so far from `findings.ndjson`
  - Writes: Attack tree analysis to `findings.ndjson`
  - Correlates: Which findings enable which other attacks?
  - Example: XSS + CSRF + open API → session takeover
  - Asks: Can Phase 4 IDOR + Phase 6 auth bypass be chained?

**Correlation Agent 2**: Access Control Validation
- **Zero Trust Enforcer**
  - Reads: All auth-related findings (Phase 4 API scanner, Phase 6 code reviewer)
  - Writes: Correlated access control issues to `findings.ndjson`
  - Correlates: Authentication mechanisms → Authorization enforcement → Data access
  - Example: Weak token validation + missing object-level checks = full IDOR

**Correlation Agent 3**: Compliance Drift Detection
- **Security Drift Monitor**
  - Reads: Configuration + policy findings
  - Writes: Compliance violations to `findings.ndjson`
  - Correlates: Which compliance requirements are broken by multiple findings?
  - Example: "PCI-DSS encryption requirement violated by: [3 findings]"

**Correlation Agent 4**: Identity & Access Chains
- **Auth Access Playbook**
  - Reads: All authentication, MFA, session findings
  - Writes: Identity bypass scenarios to `findings.ndjson`
  - Correlates: Multi-step authentication bypass paths
  - Example: Weak token generation + no session invalidation = unlimited access

**Correlation Agent 5**: Endpoint Trust
- **Device Trust Architect**
  - Reads: System/network findings, device configuration data
  - Writes: Endpoint vulnerability chains to `findings.ndjson`
  - Correlates: Which devices can be compromised? Which enable lateral movement?
  - Example: Unpatched OS + weak network segment = bootlegger pivot point

**Master Correlation Engine**: Security Orchestrator (Phase 6 role)
- **Security Orchestrator** (running Phase 6)
  - Reads: ALL findings + all correlations so far
  - Executes: Cross-domain correlation algorithm
  - Writes: Systemic risk assessment to `findings.ndjson`
  - Determines:
    - Which findings are highest priority? (based on attack path criticality)
    - What's the attacker's most likely path to our crown jewels?
    - Which defenses would break the most attack chains?
  - Produces: "Attack Path Severity" scoring

**Coordination**: Sequential within phase (each correlator reads all prior results)

**Input**: `findings.ndjson` (all 34 agents' work so far)  
**Output**: Attack paths, systemic risks, prioritized remediation → `findings.ndjson`

**Phase Gate**: Continue regardless (correlation findings form basis of Phase 7 reports)

---

### PHASE 7: REPORTING (Validation & Synthesis)
**Duration**: ~15 minutes | **Parallel**: ❌ Sequential | **Agents**: 6

**Purpose**: Validate all findings, filter noise, generate multiple report formats

**Reporting Agent 1**: Finding Validation
- **Security Report Critic**
  - Reads: All findings from `findings.ndjson`
  - Tasks:
    - Check: Is each finding reproducible? High confidence?
    - Remove: Low-confidence noise (confidence < threshold)
    - Flag: Conflicting findings (finding A contradicts B)
    - Score: Confidence level for each finding
  - Writes: Validated findings (v2) to evidence.ndjson
  - Output: Clean, deduplicated findings list

**Reporting Agent 2**: Report Generation
- **Security Report Griller**
  - Reads: Validated findings from Phase 7.1
  - Generates:
    - `findings.xlsx` (32-sheet master matrix, sortable, filterable)
    - `findings.html` (interactive dashboard, severity colors, export buttons)
    - `findings.sarif` (CI/CD compatible, for GitHub Actions / Azure Pipelines)
    - `findings.md` (executive summary, human readable Markdown)
    - `summary.json` (structured data for automation)

**Reporting Agent 3**: Evidence Review
- **Pentest Evidence Coach**
  - Reads: All findings + supporting evidence
  - Tasks:
    - Check: Does each finding have proof-of-concept evidence?
    - Validate: HTTP request/response pairs included?
    - Verify: Screenshots/code snippets present?
  - Writes: Evidence validation status to`findings.ndjson`
  - Output: "Evidence completeness" score per finding

**Reporting Agent 4**: Business Impact Mapping
- **Security Scenario Planner**
  - Reads: Attack paths from Phase 6 + findings
  - Tasks:
    - Correlates: Which findings affect business continuity?
    - Maps: Finding → Business consequence
    - Calculates: CVSS score + Business Risk score
  - Writes: Business impact assessment to `findings.ndjson`
  - Output: Business-aligned priority ranking

**Reporting Agent 5**: Prompt Optimization  
- **Security Prompt Architect**
  - Reads: All reports + findings
  - Tasks:
    - Optimizes: Report language for different audiences
    - Tailors: Executive summary, tech summary, remediation roadmap
    - Enhances: Prompts for LLM-based follow-up analysis
  - Output: Audience-specific report versions

**Reporting Agent 6**: Q&A Support
- **Expert Answers Agent**
  - Reads: All final report data
  - Tasks:
    - Answers: "Why is finding X critical?"
    - Explains: "How would an attacker exploit this?"
    - Provides: Remediation deep-dives
  - Output: Interactive Q&A appendix

**Coordination**: Sequential (each report agent reads previous agent's output)

**Input**: `findings.ndjson` (all 34 agents + correlations)  
**Output**: 
  - `findings.xlsx` (Excel master matrix)
  - `findings.html` (Interactive dashboard)
  - `findings.sarif` (CI/CD)
  - `findings.md` (Executive summary)
  - `summary.json` (Structured data)
  - `curl_commands.sh` (Sanitized test scripts for reproduction)

**Phase Gate**: Always completes (even if only partial findings)

---

## COMPLETE AGENT ROSTER (34 AGENTS)

### Orchestration & Correlation (2 agents)
```
1. Security Orchestrator          [Phase 1, 6, 7]  — Central hub, gate-keeper, correlator
2. Threat Model Mentor             [Phase 6]       — Attack tree building
```

### Discovery (2 agents)
```
3. Security Recon Analyst          [Phase 2]       — Passive discovery & mapping
4. ReconForge Orchestrator         [Phase 2]       — Advanced recon automation
```

### Reconnaissance Intelligence (4 agents)
```
5. Surface Input Mapper            [Phase 3]       — Input validation boundaries
6. Security Arch Intel             [Phase 3]       — Architecture review
7. Web Security Architect          [Phase 3]       — Web app architecture
8. Security Intel Hub              [Phase 3]       — Threat intelligence enrichment
```

### Active Scanning (7 agents) ⚠ RATE LIMITED
```
9.  API Security Orchestrator      [Phase 4]       — Auth, access control, injection
10. HTTP Security Tester           [Phase 4]       — HTTP-level attacks
11. Secure Code Reviewer           [Phase 4]       — Static code analysis
12. Multi-Cloud Security           [Phase 4]       — AWS/Azure/GCP review
13. System Security Intel          [Phase 4]       — OS hardening check
14. Network Security Intel         [Phase 4]       — Network segmentation
15. Web Security Analyst           [Phase 4]       — XSS, CSRF, client-side
```

### Specialized Domain Analysis (9 agents - Conditional)
```
16. Salesforce Security AI         [Phase 5]       — Apex/LWC analysis (if Salesforce)
17. IoT Security Intel             [Phase 5]       — Firmware/device analysis (if IoT)
18. Wireless Security Intel        [Phase 5]       — WiFi/BLE analysis (if wireless)
19. AI ML Security Mentor          [Phase 5]       — Model security (if ML detected)
20. Abuse Crypto Reviewer          [Phase 5]       — Cryptography review (if crypto)
21. Voice AI Red Team              [Phase 5]       — Voice interface testing (if voice)
22. Prompt Scenario Agent          [Phase 5]       — LLM prompt injection (if GenAI)
23. Attack Simulation Agent        [Phase 5]       — End-to-end attack chains
24. Security IR Playbook           [Phase 5]       — Incident response readiness
```

### Correlation & Access Control (5 agents)
```
25. Zero Trust Enforcer            [Phase 6]       — Access control validation
26. Security Drift Monitor         [Phase 6]       — Compliance drift detection
27. Auth Access Playbook           [Phase 6]       — Identity & access chains
28. Device Trust Architect         [Phase 6]       — Endpoint trust validation
```

### Reporting & Synthesis (6 agents)
```
29. Security Report Critic         [Phase 7]       — Finding validation & deduplication
30. Security Report Griller        [Phase 7]       — Multi-format report generation
31. Pentest Evidence Coach         [Phase 7]       — Evidence validation
32. Security Scenario Planner      [Phase 7]       — Business impact mapping
33. Security Prompt Architect      [Phase 7]       — Report optimization
34. Expert Answers Agent           [Phase 7]       — Q&A support
```

---

## INTERCONNECTION MAP

### Data Flow Diagram
```
        ┌──────────────────────────────────┐
        │  session.json                    │  ← Input: target, auth, scope
        │  (workflow state, permissions)   │
        └────────────────┬──────────────────┘
                         │
        ┌────────────────▼──────────────────┐
        │  PHASE 1: Scope & Auth            │
        │  [Security Orchestrator]          │
        │  → Validates authorization model  │
        └────────────────┬──────────────────┘
                         │
        ┌────────────────▼──────────────────┐
        │  PHASE 2: Discovery               │
        │  [2 agents parallel]              │ ← findings.ndjson (append)
        │  → Surface map + tech stack       │
        └────────────────┬──────────────────┘
                         │
        ┌────────────────▼──────────────────────────────────────┐
        │  PHASE 3: Recon (Parallel)                            │
        │  [4 agents: mapper, arch, web, intel]  ← findings.ndjson (append)
        │  → Input boundaries, arch review, threat intel        │
        └────────────────┬─────────────────────────────────────┘
                         │
        ┌────────────────▼──────────────────────────────────────┐
        │  PHASE 4: Scanning (Parallel) ⚠ RATE LIMITED          │
        │  [7 agents: API, HTTP, code, cloud, sys, net, web]   │ ← findings.ndjson (append)
        │  → Vulnerability landscape                            │
        └────────────────┬─────────────────────────────────────┘
                         │
        ┌────────────────▼──────────────────────────────────────┐
        │  PHASE 5: Specialized (Parallel, Optional)            │
        │  [9 agents: Salesforce, IoT, WiFi, AI/ML, ...]  ← findings.ndjson (append)
        │  → Domain-specific deep-dives                         │
        └────────────────┬─────────────────────────────────────┘
                         │
        ┌────────────────▼──────────────────────────────────────┐
        │  PHASE 6: Correlation (Parallel)                      │
        │  [6 agents: threat model, zero trust, drift, ...]  ← findings.ndjson (read all)
        │  → Attack paths, systemic risks                       │   (append correlations)
        └────────────────┬─────────────────────────────────────┘
                         │
        ┌────────────────▼──────────────────────────────────────┐
        │  PHASE 7: Reporting (Sequential)                      │
        │  [6 agents: critic, griller, coach, planner, ...]    │ ← findings.ndjson (read)
        │  → Final reports (xlsx, html, sarif, md, json)       │
        └────────────────┬─────────────────────────────────────┘
                         │
                    ┌────▼────────────────────┐
                    │  Output Artifacts:      │
                    │  - findings.xlsx        │
                    │  - findings.html        │
                    │  - findings.sarif       │
                    │  - findings.md          │
                    │  - summary.json         │
                    └─────────────────────────┘
```

### Peer Invocation Examples

**Example 1**: API Scanner → Code Reviewer (cross-agent request)
```
Phase 4: API Security Orchestrator finds an endpoint
         → Writes finding to findings.ndjson with "peer_requests"
         → Requests Code Reviewer to analyze backend code for same vulnerability
         
Peer Request JSON:
{
  "id": "API-SEC-001",
  "peer_requests": [
    {
      "target_agent": "Secure Code Reviewer",
      "request": "Check source code for unsafe SQL handling in /api/users endpoint",
      "finding_id": "API-SEC-001"
    }
  ]
}

Code Reviewer reads findings.ndjson
         → Finds the peer_requests
         → Responds with code-level confirmation
         → Appends new finding linking to API-SEC-001
```

**Example 2**: Web UI Scanner → HTTP Scanner (coordinated testing)
```
Phase 4: Web Security Analyst finds reflected XSS in search field
         → Writes to findings.ndjson with bypass payload
         
HTTP Security Tester reads findings.ndjson
         → Sees XSS finding
         → Tests WAF bypass, encoding tricks
         → Appends advanced XSS findings linking to original
```

**Example 3**: Threat Model Mentor → All Prior Findings (correlation)
```
Phase 6: Threat Model Mentor reads ALL findings from Phase 2-5
         → Correlates: XSS + CSRF + weak token = session takeover
         → Writes attack tree finding:
         
{
  "id": "TM-001",
  "title": "Cross-Site Request Forgery -> Session Takeover",
  "attack_chain": [
    {"step": 1, "finding_id": "WEB-XSS-042", "agent": "Web Security Analyst"},
    {"step": 2, "finding_id": "WEB-CSRF-015", "agent": "Web Security Analyst"},
    {"step": 3, "finding_id": "AUTH-WEAK-TOKEN-008", "agent": "API Security Orchestrator"},
    {"step": 4, "outcome": "Attacker controls victim session"}
  ],
  "systemic_risk": "HIGH"
}
```

---

## DEPLOYMENT CHECKLIST

### Pre-Deployment (Status: ✅ COMPLETE)
- [x] All 34 agent .zip files created and integrated
- [x] Unified protocol preamble injected into each agent
- [x] `session.json` schema defined and validated
- [x] `findings.ndjson` schema with 180+ properties defined
- [x] `agent_registry.json` with all 34 agents mapped
- [x] `workflow_dag.json` with 7-phase execution graph
- [x] Rate limiting rules configured (60 req/min global, 10 per agent)
- [x] Scope enforcement logic documented
- [x] All documentation complete (73-section protocol guide)

### Deployment Steps
1. **Upload to Copilot Studio**
   ```
   For each of 34 .zip files:
   - Go to Copilot Studio → Agents
   - Click "Import Agent"
   - Select .zip file from c:\Users\u118938\AI Agents\
   - Studio auto-extracts, validates, deploys
   ```

2. **Initialize First Workflow**
   ```powershell
   cd c:\Users\u118938\AI Agents\unified_hub
   python -m scripts.workflow_launcher \
     --target https://your-target.com \
     --auth bearer \
     --token YOUR_TOKEN \
     --scope "*.your-target.com" \
     --compliance "SOC2,PCI-DSS"
   ```

3. **Monitor Execution**
   - Watch: `logs/workflow.log` (phase transitions)
   - Watch: `evidence/findings.ndjson` (findings appearing in real-time)
   - Watch: `state/session.json` (agent progress)

4. **Collect Reports**
   - After Phase 7 completes: `reports/` folder contains all outputs
   - Share: `reports/findings.html` (interactive dashboard)
   - Share: `reports/findings.md` (executive summary)
   - CI/CD: `reports/findings.sarif` (GitHub Actions / Azure DevOps)

---

## QUICK REFERENCE

**Which file type should I use?**
- **Development/Debugging**: Use extracted folders temporarily for editing
- **Production/Studio**: Keep .zip files (direct upload format)
- **Current recommendation**: **ZIP FILES ONLY** ✅

**How many phases?**
- **Total**: 7 phases
- **Sequential**: Phases 1, 2, 6, 7 (must run in order)
- **Parallel**: Phases 3, 4, 5 (agents run simultaneously)
- **Total Duration**: ~2 hours

**How do agents communicate?**
- **Not direct calls** (no agent-to-agent RPCs)
- **Via shared state**: `findings.ndjson` (append-only ledger)
- **Peer requests**: Optional JSON in finding metadata
- **Simple, scalable**: No message queues or complex coordination

**Where's the hub?**
- **Central orchestrator**: Security Orchestrator agent (runs in Phase 1, Phase 6, Phase 7)
- **State keeper**: All agents read `session.json` for scope + permissions
- **Evidence ledger**: All agents write to `findings.ndjson`

---

**Status**: ✅ Ready for production deployment to Copilot Studio
