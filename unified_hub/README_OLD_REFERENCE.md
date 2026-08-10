# Security Agent Hub - Unified 34-Agent Assessment System
## Master Guide & Quick Start

---

## WHAT IS THIS?

A **unified workflow orchestration system** that coordinates 34 specialized security agents to perform comprehensive multi-domain security assessments in ~2 hours.

**Before**: 34 independent agents, no coordination, manual result synthesis  
**After**: Agents share state, coordinate findings, cross-domain correlation, unified reporting

---

## THE SYSTEM AT A GLANCE

```
┌─────────────────────────────────────────────────────────────────┐
│              SECURITY ORCHESTRATOR (Central Hub)                │
│           Coordinates 34 agents through 7 phases                │
└─────────────────────────────────────────────────────────────────┘
                              │
              ┌───────────────┼───────────────┐
              │               │               │
   ┌──────────▼────────┐ ┌───▼───────────────┐ ┌──────────▼────────┐
   │  SHARED STATE     │ │  AGENTS (34)      │ │  REPORTS          │
   ├───────────────────┤ ├───────────────────┤ ├───────────────────┤
   │ session.json      │ │ API Security      │ │ findings.xlsx     │
   │ findings.ndjson   │ │ HTTP Tester       │ │ findings.html     │
   │ agent_registry    │ │ Code Reviewer     │ │ findings.sarif    │
   │ workflow_dag      │ │ Cloud Security    │ │ findings.md       │
   │                   │ │ Network Intel     │ │ summary.json      │
   │ (all read/write)  │ │ + 29 more...      │ │                   │
   └───────────────────┘ └───────────────────┘ └───────────────────┘
```

---

## QUICK START (3 Steps)

### Step 1: Launch the CLI
```powershell
cd "c:\Users\u118938\AI Agents\unified_hub"
.\cli\security-hub-launcher.ps1 -Interactive
```

### Step 2: Answer Workflow Questions
```
Target URL?              https://api.example.com
Environment?             staging
Authorization?           bearer_token (provide token)
Scope boundaries?        *.api.example.com
Compliance frameworks?   PCI-DSS, SOC2
Destructive tests?       No
PII access?              No
```

### Step 3: Confirmation & Start
```
✅ Workflow initialized
   Session: sess_20260810_120000_123
   Phase 1: Scope & Auth Check (gate-keeper)
   ETA: ~2 hours
```

**That's it!** The orchestrator takes over and coordinates all 34 agents through 7 phases.

---

## FOLDER STRUCTURE

```
unified_hub/
├── state/                       # Workflow state (read/write)
│   └── session.json             # Current workflow status + scope
│
├── evidence/                    # Findings (append-only)
│   └── findings.ndjson          # All discoveries (NDJSON format)
│
├── schemas/                     # Configuration schemas
│   ├── evidence_schema.json      # Finding validation schema
│   ├── agent_registry.json       # All 34 agents + metadata
│   └── workflow_dag.json         # 7-phase execution graph
│
├── workflows/                   # Workflow definitions
│   └── workflow_dag.json         # Phase sequences, parallel streams
│
├── logs/                        # Execution logs
│   └── workflow.log             # Phase transitions + timings
│
├── reports/                     # Generated reports
│   ├── findings.xlsx            # Excel master matrix
│   ├── findings.html            # Interactive dashboard
│   ├── findings.sarif           # CI/CD compatible
│   ├── findings.md              # Executive summary
│   └── summary.json             # Structured findings data
│
├── cli/                         # Entry point
│   └── security-hub-launcher.ps1  # PowerShell CLI
│
├── UNIFIED_STATE_PROTOCOL.md    # 73-section protocol guide
├── ORCHESTRATOR_INSTRUCTIONS.md # Hub implementation details
├── ORCHESTRATOR_PROMPT.md       # Hub operational prompt
├── AGENT_INTEGRATION_TEMPLATE.md  # How to integrate agents
└── README.md                    # This file
```

---

## 7-PHASE WORKFLOW

| Phase | Name | Duration | Parallel | Your Role |
|-------|------|----------|----------|-----------|
| **1** | Scope & Auth | ~2 min | ❌ | Gate-keeper validates scope |
| **2** | Discovery | ~10 min | ❌ | Map all surfaces |
| **3** | Recon (4 streams) | ~15 min | ✅ | Parallel intelligence gathering |
| **4** | Scanning (7 streams) | ~30 min | ✅ | Parallel vulnerability scanning (rate limited!) |
| **5** | Specialized | ~20 min | ✅ | Domain-specific deep-dives (conditional) |
| **6** | Correlation | ~10 min | ❌ | **Core value**: Find attack chains & systemic risks |
| **7** | Reporting | ~15 min | ❌ | Validate, filter, synthesize results |

**Total**: ~2 hours

---

## KEY CONCEPTS

### Unified State Protocol
All agents read/write to **shared state files** instead of direct communication:

1. **session.json** — Workflow state, scope, permissions, agent progress
   - Everyone reads this for scope + permissions
   - Orchestrator updates as phases complete

2. **findings.ndjson** — Append-only evidence ledger
   - Every finding: one JSON line
   - Scanner appends, correlator reads
   - Audit trail: timestamp + agent + confidence

3. **agent_registry.json** — Agent capabilities + routing
   - Defines all 34 agents
   - Maps who invokes whom

4. **workflow_dag.json** — Execution graph
   - 7 phases with parallel streams
   - Rate limits, timeouts, error handling

### Loosely Coupled Agents
- **No direct calls** between agents
- **No message queues** → too complex for 34 agents
- **Shared state files** → async coordination, resilient

### Parallel Execution
```
Phase 3 (Recon Parallel - 4 streams):
  ├─ Surface Input Mapper    (0-15 min)
  ├─ Security Arch Intel     (0-15 min)
  ├─ Web Security Architect  (0-15 min)
  └─ Security Intel Hub      (0-15 min)
  
  All 4 run SIMULTANEOUSLY → 15 min total (not 60 min)

Phase 4 (Scanning Parallel - 7 streams):
  ├─ API Security Orchestrator     (0-30 min)
  ├─ HTTP Security Tester          (0-30 min)
  ├─ Secure Code Reviewer          (0-30 min)
  ├─ Multi-Cloud Security          (0-30 min)
  ├─ System Security Intel         (0-30 min)
  ├─ Network Security Intel        (0-30 min)
  └─ Web Security Analyst          (0-30 min)
  
  All 7 run SIMULTANEOUSLY (rate limited: 60 req/min global)
  → 30 min total (not 210 min)
```

### Correlation & Attack Paths (Phase 6)
This is where the real value happens:

```
Findings from 7 scanners:
  • IDOR in /api/users
  • No rate limiting on auth endpoint
  • Overpermissive AWS IAM role
  + 20 more...

Orchestrator correlates:
  ✓ IDOR + missing rate limiting → User enumeration + data breach
  ✓ Auth bypass + overpermissive IAM → Account takeover
  ✓ Network segmentation gap + leaked SSH key → Lateral movement

Result: Systemic risk score (8.7/10) + prioritized remediation
```

---

## USAGE EXAMPLES

### Example 1: Standard API Assessment (Staging)
```powershell
.\cli\security-hub-launcher.ps1 -Interactive

Target:     https://api.staging.example.com
Environment: staging
Auth:       Bearer token
Scope:      Full API assessment
Compliance: PCI-DSS
Destructive: No
PII:        No
```

### Example 2: Production (Extra Gate-keeping)
```powershell
.\cli\security-hub-launcher.ps1 -Interactive

Target:     https://api.example.com
Environment: production
Auth:        Bearer token
Scope:       Critical APIs only
Compliance:  PCI-DSS, PCI-DSS, HIPAA
Destructive: No (strongly recommended)
PII:         No

→ Orchestrator asks: "Production target detected. Do you have written authorization?"
   Most scanners will de-rate findings to (MEDIUM/LOW) for production
```

### Example 3: Fast Assessment (No Destructive, No PII)
```powershell
.\cli\security-hub-launcher.ps1 `
  -TargetUrl "https://api.example.com" `
  -Environment "staging" `
  -Scope "API security only" `
  -ComplianceFrameworks "none" `
  -AllowDestructiveTests $false `
  -AllowPiiAccess $false
```

---

## UNDERSTANDING THE REPORTS

### 1. **findings.xlsx** (Master Matrix - 32 sheets)
- Sheet 1: Summary (critical findings first)
- Sheets 2-8: By severity (CRITICAL, HIGH, MEDIUM, LOW, INFO)
- Sheets 9-15: By finding type (Injection, Auth, Authorization, etc.)
- Sheets 16-31: By agent (one sheet per agent's findings)
- Sheet 32: Attack paths (systemic risks)

### 2. **findings.html** (Interactive Dashboard)
- Filter by severity, agent, finding type
- Links between findings (attack paths)
- Evidence viewer (HTTP request/response)
- Business impact estimator

### 3. **findings.sarif** (CI/CD Integration)
```
Import into:
  • GitHub Security tab
  • Azure DevOps
  • GitLab
  • Jenkins
  • Any SARIF-compatible tool
```

### 4. **findings.md** (Executive Summary)
```markdown
# Security Assessment Summary
## Critical Risks (3)
  1. IDOR: User can enumerate all users
  2. Unencrypted credentials in logs
  3. Missing MFA on admin endpoints

## Aggregate Risk Score: 8.7/10 [CRITICAL]
```

### 5. **summary.json** (Machine-Readable)
```json
{
  "session_id": "sess_20260810_120000_123",
  "total_findings": 47,
  "severity_breakdown": {
    "critical": 3,
    "high": 8,
    "medium": 22,
    "low": 12,
    "info": 2
  },
  "aggregate_risk_score": 8.7,
  "attack_paths": [
    "IDOR + no rate limiting = user enumeration + data breach",
    "Auth bypass + overpermissive IAM = account takeover"
  ]
}
```

---

## HOW TO MONITOR PROGRESS

### During Workflow

**Option 1: Watch session.json**
```powershell
Get-Content "unified_hub\state\session.json" | ConvertFrom-Json | Select-Object current_phase, agent_progress | Format-List
```

**Option 2: Tail the log**
```powershell
Get-Content "unified_hub\logs\workflow.log" -Wait
```

**Option 3: Count findings in real-time**
```powershell
(Get-Content "unified_hub\evidence\findings.ndjson" | Measure-Object -Line).Lines
```

### After Workflow Complete

```powershell
# View summary
Get-Content "unified_hub\reports\summary.json" | ConvertFrom-Json | Format-List

# Open Excel report
Invoke-Item "unified_hub\reports\findings.xlsx"

# Open HTML dashboard
Invoke-Item "unified_hub\reports\findings.html"
```

---

## AGENT ROLES AT A GLANCE

### Orchestrators (Control Plane)
- **Security Orchestrator** (Hub) — Gate-keeper, phase conductor, correlator

### Discovery Agents (Phase 2)
- **Security Recon Analyst** — Map surfaces and endpoints
- **ReconForge Orchestrator** — Enrich discovery data

### Recon Agents (Phase 3, Parallel x4)
- **Surface Input Mapper** — Map input validation boundaries
- **Security Arch Intel** — Analyze architecture
- **Web Security Architect** — Review web structure  
- **Security Intel Hub** — Threat intelligence enrichment

### Scanning Agents (Phase 4, Parallel x7)
- **API Security Orchestrator** — API endpoints (auth, authz, injection)
- **HTTP Security Tester** — HTTP layer (headers, CRLF, race conditions)
- **Secure Code Reviewer** — Source code (injection, crypto, secrets)
- **Multi-Cloud Security** — AWS/Azure/GCP (IAM, buckets, encryption)
- **System Security Intel** — OS/hosts (patch gaps, hardening)
- **Network Security Intel** — Network (segmentation, firewall)
- **Web Security Analyst** — Web apps (XSS, CSRF, clickjacking)

### Specialized Agents (Phase 5, Parallel x7 conditional)
- **Salesforce Security AI** — Salesforce Apex/LWC
- **IoT Security Intel** — IoT/edge firmware
- **Wireless Security Intel** — WiFi/BLE protocols
- **AI ML Security Mentor** — ML models, LLM security
- **Abuse Crypto Reviewer** — Cryptography implementation
- **Voice AI Red Team** — Voice interfaces
- **Prompt Scenario Agent** — LLM prompt injection

### Correlation Agents (Phase 6)
- **Security Orchestrator** — (again) Correlates all findings
- **Threat Model Mentor** — Builds attack paths
- **Zero Trust Enforcer** — Validates access decisions

### Reporting Agents (Phase 7)
- **Security Report Critic** — Validates findings
- **Security Report Griller** — Generates reports
- **Pentest Evidence Coach** — Reviews proof-of-concepts
- **Security Scenario Planner** — Business impact mapping

### Support Agents
- **Expert Answers Agent** — Q&A support
- **Security Prompt Architect** — Prompt optimization
- ... **+ 7 more specialized agents**

---

## SCOPE & PERMISSIONS ENFORCEMENT

Every agent must respect:

```json
{
  "scope": {
    "target_url": "https://api.example.com",
    "authorized_domains": ["api.example.com", "*.api.example.com"]
  },
  "permissions": {
    "authorized_methods": ["GET", "POST"],
    "rate_limit_per_minute": 60,
    "do_not_access_pii": true,
    "destructive_tests_allowed": false
  }
}
```

**Enforcement**:
- ✅ Test only authorized domains
- ✅ Use only authorized HTTP methods
- ✅ Don't capture PII unless allowed
- ✅ Don't modify data (no DELETE/PUT without permission)
- ✅ Respect rate limits (backoff on 429)

**Violations**:
- ❌ Try to test unauthorized domain → STOP workflow
- ❌ Try destructive tests without permission → SKIP
- ❌ Hit rate limit → Exponential backoff

---

## TROUBLESHOOTING

### Workflow Stuck in Phase X
```
1. Check session.json: What's current_phase?
2. Read workflow.log: Why did agent fail/timeout?
3. Look at findings.ndjson: Did last agent write output?
4. Check agent_progress: Is agent still ACTIVE or did it fail?

Action: Restart from that phase (or full workflow)
```

### Missing Findings (Lower Severity)
```
Phase 7 (Reporting) filters false positives.
→ Check Security Report Critic validation logs
→ Some findings might be marked as UNCERTAIN (confidence:LOW)
→ Excel sheet has "FILTERED" sheet showing excluded findings
```

### Rate Limit Exceeded
```
Global: 60 req/min (1 per second)
Per-agent: 10 req/min

If hit: Agents backoff exponentially (2s → 5s → 10s)
Workflow continues at slower pace, but doesn't FAIL

Check logs/workflow.log for: "[429 Too Many Requests]"
```

### Performance Too Slow
```
Parallelization: Phases 3, 4, 5 run agents in parallel
But Phases 1, 2, 6, 7 are sequential

To speed up:
  • Can't parallelize Phase 1 (gate-keeper must finalize scope first)
  • Can't parallelize Phase 2 (need full asset map before scanning)
  • Phases 3-5 already parallel (can't speed further)
  • Can't parallelize Phase 6 (correlation = AI work, needs all findings)
  • Phase 7 just does reporting (can optimize formatting only)

Minimum: ~2 hours (this is inherent to comprehensive assessment)
```

---

## INTEGRATION WITH CI/CD

### Step 1: Generate SARIF Report
```powershell
# findings.sarif is auto-generated in Phase 7
# Location: unified_hub/reports/findings.sarif
```

### Step 2: Upload to GitHub
```yaml
# .github/workflows/security-scan.yml
- name: Run Security Assessment
  run: |
    cd unified_hub
    .\cli\security-hub-launcher.ps1 -TargetUrl ${{ secrets.API_URL }}

- name: Upload to GitHub Security
  uses: github/codeql-action/upload-sarif@v2
  with:
    sarif_file: unified_hub/reports/findings.sarif
```

### Step 3: View in Security Tab
```
GitHub → Security → Code scanning → findings.sarif
```

---

## NEXT STEPS

1. **Read the Protocol**: `UNIFIED_STATE_PROTOCOL.md` (73 sections)
2. **Understand the Hub**: `ORCHESTRATOR_INSTRUCTIONS.md` + `ORCHESTRATOR_PROMPT.md`
3. **Integrate Agents**: `AGENT_INTEGRATION_TEMPLATE.md` (how to update each agent)
4. **Run a Test**: Launch the CLI with a staging target
5. **Review Reports**: Examine findings.xlsx, findings.html, summary.json

---

## SUPPORT

### FAQ

**Q: Can I pause a workflow?**  
A: Not yet. Workflow runs to completion or fails. We can add checkpointing in future versions.

**Q: How many findings is typical?**  
A: Stages, mature APIs: 10-20. Rapid prototypes: 30-50. Legacy monoliths: 50-100+.

**Q: Can I re-run with different scope?**  
A: Yes. Each workflow gets unique session_id. Past findings stay in reports/. New workflow creates new session.json + evidence.ndjson.

**Q: Are findings guaranteed true positives?**  
A: Phase 7 filters obvious false positives. But some might be false positives. Always validate before fixing.

**Q: Can I share findings externally?**  
A: Yes. findings.xlsx and findings.md are aggregated+sanitized. findings.ndjson has raw evidence (keep internal).

---

## ARCHITECTURE BENEFITS

| Benefit | How |
|---------|-----|
| **Coordination** | Shared state files (no direct agent calls) |
| **Resilience** | Agent failure doesn't kill workflow |
| **Scalability** | Parallel phases (7 agents at once) |
| **Traceability** | Every finding has file:line + timestamp + agent + confidence |
| **Audit Trail** | NDJSON format (append-only, immutable) |
| **Integration** | SARIF export (GitHub, Azure DevOps, GitLab, Jenkins) |
| **Correlation** | Phase 6 builds attack chains across findings |
| **Speed** | ~2 hours for comprehensive assessment |

---

## DOCUMENT MAP

| Document | Purpose |
|----------|---------|
| **README.md** | You are here (quick start + overview) |
| **UNIFIED_STATE_PROTOCOL.md** | Complete protocol spec (73 sections) |
| **ORCHESTRATOR_INSTRUCTIONS.md** | Hub implementation details |
| **ORCHESTRATOR_PROMPT.md** | Hub operational prompt (quick reference) |
| **AGENT_INTEGRATION_TEMPLATE.md** | How to integrate agents (template + examples) |
| **EVIDENCE_SCHEMA.json** | Finding validation schema |
| **AGENT_REGISTRY.json** | All 34 agents + metadata |
| **WORKFLOW_DAG.json** | 7-phase execution graph |

---

**Ready to assess?**

```powershell
cd "c:\Users\u118938\AI Agents\unified_hub"
.\cli\security-hub-launcher.ps1 -Interactive
```

Enjoy unified, coordinated, multi-agent security assessment! 🚀
