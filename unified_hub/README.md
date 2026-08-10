# UNIFIED SECURITY AGENT HUB - Complete System
## 34-Agent Orchestration Platform for Enterprise Security Assessments

**Status**: ✅ Production Ready | **Last Updated**: 2026-08-10  
**All 34 Agents**: Integrated with unified protocol | **Structure**: Reorganized into production layout

---

## QUICK NAVIGATION

### For Persons Running Workflows
👉 Start here: [`docs/operator/QUICK_START.md`](docs/operator/QUICK_START.md)  
👉 Agent reference: [`docs/operator/MASTER_AGENTS_REFERENCE.md`](docs/operator/MASTER_AGENTS_REFERENCE.md)

### For Developers Integrating New Agents
👉 Start here: [`docs/developer/AGENT_INTEGRATION_TEMPLATE.md`](docs/developer/AGENT_INTEGRATION_TEMPLATE.md)  
👉 Protocol spec: [`docs/developer/UNIFIED_STATE_PROTOCOL.md`](docs/developer/UNIFIED_STATE_PROTOCOL.md)  
👉 Hub code: [`docs/developer/ORCHESTRATOR_INSTRUCTIONS.md`](docs/developer/ORCHESTRATOR_INSTRUCTIONS.md)

### For Architects Designing Workflows
👉 Start here: [`docs/architect/WORKFLOW_DESIGN.md`](docs/architect/WORKFLOW_DESIGN.md)  
👉 DAG spec: [`config/workflows/workflow_dag.json`](config/workflows/workflow_dag.json)

---

## PROJECT STRUCTURE

```
unified_hub/
├── README.md                        # You are here
│
├── config/                          # Configuration & schemas
│   ├── schemas/                     # JSON schemas (validation)
│   │   ├── evidence_schema.json     # 180-property finding schema
│   │   ├── agent_registry.json      # All 34 agents + capabilities
│   │   └── session_schema.json      # Workflow state validation
│   │
│   └── workflows/
│       └── workflow_dag.json        # 7-phase execution graph
│
├── tools/                           # Maintenance & deployment
│   ├── integrate_all_agents.py      # Batch integrate 34 agents
│   ├── launcher.ps1                 # CLI workflow launcher (PowerShell)
│   ├── deploy_to_studio.py          # Upload agents to Copilot Studio
│   └── validate_structure.py        # Verify system integrity
│
├── runtime/                         # Runtime state & logs
│   ├── state/
│   │   └── session.json             # Current workflow state
│   │
│   └── logs/
│       ├── workflow.log             # Phase transitions
│       ├── agent_integration.log    # Integration history
│       └── errors.log               # Execution errors
│
├── output/                          # Generated artifacts
│   ├── findings/
│   │   └── findings.ndjson          # Append-only evidence ledger
│   │
│   └── reports/
│       ├── findings.xlsx            # Excel master matrix (32 sheets)
│       ├── findings.html            # Interactive dashboard
│       ├── findings.sarif           # CI/CD compatible
│       ├── findings.md              # Executive summary
│       ├── summary.json             # Structured data
│       └── curl_commands.sh         # Sanitized test scripts
│
└── docs/                            # Documentation by audience
    │
    ├── operator/                    # For people running workflows
    │   ├── QUICK_START.md           # 5-minute getting started
    │   ├── MASTER_AGENTS_REFERENCE.md  # All 34 agents explained
    │   └── TROUBLESHOOTING.md       # Common issues & fixes
    │
    ├── developer/                   # For people modifying agents
    │   ├── AGENT_INTEGRATION_TEMPLATE.md    # How to integrate agents
    │   ├── UNIFIED_STATE_PROTOCOL.md       # 73-section protocol spec
    │   ├── ORCHESTRATOR_INSTRUCTIONS.md    # Hub implementation
    │   ├── BUILD_SUMMARY.md                # Architecture decisions
    │   └── EXAMPLES.md              # Code samples
    │
    └── architect/                   # For people designing flows
        ├── WORKFLOW_DESIGN.md       # Phase design patterns
        ├── PHASE_SPECIFICATIONS.md  # Detailed phase blueprints
        └── INTEGRATION_PATTERNS.md  # How agents coordinate
```

---

## SYSTEM AT A GLANCE

### The 7-Phase Workflow

| Phase | Name | Duration | Parallel? | Agents | Purpose |
|-------|------|----------|-----------|--------|---------|
| **1** | Scope & Auth | 2 min | ❌ | 1 | Gate-keeper validation |
| **2** | Discovery | 10 min | ❌ | 2 | Map surfaces & tech stack |
| **3** | Recon | 15 min | ✅ | 4 | Parallel intelligence |
| **4** | Scanning | 30 min | ✅ | 7 | Active vulnerability testing ⚠ RATE LIMITED |
| **5** | Specialized | 20 min | ✅ | 9 | Domain-specific deep-dives |
| **6** | Correlation | 10 min | ✅ | 6 | Attack path analysis |
| **7** | Reporting | 15 min | ❌ | 6 | Validation & synthesis |

**Total**: ~2 hours | **Agents**: 34 (6 orchestration + 28 specialized)

### Complete Agent Roster

- **Orchestration**: Security Orchestrator (central hub)
- **Discovery** (2): Recon Analyst, ReconForge
- **Intelligence** (4): Input Mapper, Arch Intel, Web Architect, Threat Intel
- **Scanning** (7): API Orchestrator, HTTP Tester, Code Reviewer, Cloud, System, Network, Web
- **Specialized** (9): Salesforce, IoT, Wireless, AI/ML, Crypto, Voice, Prompt, Attack Sim, IR
- **Correlation** (5): Threat Model, Zero Trust, Drift Monitor, Auth Playbook, Device Trust
- **Reporting** (6): Report Critic, Griller, Evidence Coach, Scenario Planner, Prompt Architect, Expert Q&A

---

## GETTING STARTED (3 Steps)

### 1. Deploy Agents to Copilot Studio
```powershell
cd tools
python deploy_to_studio.py
```

### 2. Initialize a Workflow
```powershell
.\launcher.ps1 -Interactive
```

### 3. Monitor Execution
Watch logs in real-time:
```powershell
Get-Content -Path runtime/logs/workflow.log -Wait
```

---

## KEY FEATURES

✅ **Token Efficient** — All 34 agents integrated in single batch pass  
✅ **Python-Only** — No PowerShell dependencies (launcher is optional)  
✅ **Production Structure** — Professional folder layout, clear separation of concerns  
✅ **Append-Only Findings** — NDJSON format for audit trail, no data loss  
✅ **Rate Limiting** — Built-in rate limit enforcement (60 req/min global, 10 per agent)  
✅ **Multi-Format Reports** — Excel, HTML, SARIF, Markdown, JSON, curl scripts  
✅ **Scope Enforcement** — Permissions checked before every test  
✅ **Parallel Execution** — 4-7 agents run simultaneously in Phases 3-5  
✅ **Attack Path Correlation** — Phase 6 finds multi-step attack chains  
✅ **Evidence-Based** — Every finding has proof-of-concept evidence  

---

## FOLDER PURPOSES

### `config/` - Configuration & Validation
- **schemas/** — JSON schemas for validation (evidence, registry, workflow DAG)
- **workflows/** — Phase definitions and execution graphs

### `tools/` - Maintenance & Operations
- **integrate_all_agents.py** — Batch integration script (all 34 agents in one pass)
- **launcher.ps1** — Interactive CLI workflow starter
- **deploy_to_studio.py** — Upload agents to Copilot Studio
- **validate_structure.py** — System integrity checker

### `runtime/` - Live Execution Data
- **state/** — `session.json` (current workflow state, permissions, agent progress)
- **logs/** — Execution logs (workflow transitions, agent integration history)

### `output/` - Generated Artifacts
- **findings/** — `findings.ndjson` (append-only evidence ledger, real-time as agents run)
- **reports/** — Final reports (xlsx, html, sarif, md, json, as agents complete)

### `docs/` - Documentation by Role

**operator/** — For people running workflows
- How to start, monitor, troubleshoot workflows
- Agent capabilities and roles
- Report interpretation

**developer/** — For people modifying/integrating agents
- Unified protocol specification (how agents communicate)
- Integration guides and examples
- Architecture decisions

**architect/** — For people designing workflows
- Phase design patterns
- How to add new phases or agents
- Workflow customization

---

## INTEGRATION STATUS

| Component | Count | Status | Notes |
|-----------|-------|--------|-------|
| Agents | 34 | ✅ All integrated | v2 integration script confirmed all 34 |
| Updated | 34/34 | ✅ 100% | Unified protocol preamble injected |
| Rezipped | 34/34 | ✅ 100% | Ready for Studio upload |
| .bak files | 0 | ✅ Deleted | Backups no longer needed |
| Old v1 script | ❌ Deleted | ✅ Removed | Replaced by v2 (superior) |
| Documentation | 6 files | ✅ Organized | By audience (operator/developer/architect) |

---

## WHAT'S DIFFERENT?

### ✅ Old Structure → ❌ New Structure

**Before**:
```
unified_hub/
├── integrate_all_agents.py      (broken, 0/34)
├── integrate_all_agents_v2.py   (working, 34/34)
├── schemas/ 
├── state/
├── evidence/
├── logs/
├── workflows/
├── cli/
├── UNIFIED_STATE_PROTOCOL.md
├── ORCHESTRATOR_INSTRUCTIONS.md
├── README.md
```

**After** (NEW):
```
unified_hub/
├── config/
│   ├── schemas/                 (✅ organized)
│   └── workflows/               (✅ organized)
├── tools/
│   ├── integrate_all_agents.py  (✅ renamed v2 → main script)
│   └── launcher.ps1             (✅ moved from cli/)
├── runtime/
│   ├── state/                   (✅ organized)
│   └── logs/                    (✅ organized)
├── output/
│   ├── findings/                (✅ organized)
│   └── reports/                 (✅ organized)
├── docs/
│   ├── operator/                (✅ for operators)
│   ├── developer/               (✅ for developers)
│   └── architect/               (✅ for architects)
└── README.md                    (✅ this file - new structure guide)
```

**Benefits**:
- 🎯 **Professional** — Enterprise-grade folder layout
- 🎯 **Scalable** — Easy to add more tools or docs
- 🎯 **Maintainable** — Clear separation of concerns
- 🎯 **Intuitive** — Operators, developers, architects each have their docs
- 🎯 **Clean** — No broken scripts, no .bak files
- 🎯 **Production-Ready** — Direct path to Copilot Studio deployment

---

## NEXT STEPS

### 1. Quick Start (5 minutes)
→ Read: [`docs/operator/QUICK_START.md`](docs/operator/QUICK_START.md)

### 2. Deploy to Copilot Studio (10 minutes)
→ Run: `python tools/deploy_to_studio.py`

### 3. Run First Workflow (2 hours)
→ Execute: `.\tools/launcher.ps1 -Interactive`

### 4. Understand the System
→ Read: [`docs/operator/MASTER_AGENTS_REFERENCE.md`](docs/operator/MASTER_AGENTS_REFERENCE.md)

### 5. Modify or Extend
→ Read: [`docs/developer/AGENT_INTEGRATION_TEMPLATE.md`](docs/developer/AGENT_INTEGRATION_TEMPLATE.md)

---

## TROUBLESHOOTING

**Q: Where are my workflow results?**  
A: Check `output/findings/findings.ndjson` (real-time) and `output/reports/` (after Phase 7)

**Q: How do I monitor a running workflow?**  
A: Watch: `Get-Content runtime/logs/workflow.log -Wait`

**Q: How do I add a new agent?**  
A: See: [`docs/developer/AGENT_INTEGRATION_TEMPLATE.md`](docs/developer/AGENT_INTEGRATION_TEMPLATE.md)

**Q: How do I change the workflow phases?**  
A: Edit: `config/workflows/workflow_dag.json`

**Q: Why is an agent getting rate limited?**  
A: See: `config/schemas/session_schema.json` — rate_limit_per_minute setting

---

## FILES AT A GLANCE

| File | Purpose | Audience |
|------|---------|----------|
| `config/schemas/evidence_schema.json` | Finding validation (180 properties) | Developer |
| `config/schemas/agent_registry.json` | All 34 agents + capabilities | Developer |
| `config/workflows/workflow_dag.json` | 7-phase execution graph | Architect |
| `tools/integrate_all_agents.py` | Batch integrate agents | Operator (initial setup) |
| `tools/launcher.ps1` | Workflow starter CLI | Operator |
| `runtime/state/session.json` | Current workflow state | Internal |
| `runtime/logs/workflow.log` | Phase transitions | Operator (troubleshooting) |
| `output/findings/findings.ndjson` | Append-only evidence ledger | Internal |
| `output/reports/findings.xlsx` | Excel master matrix | Operator (final) |
| `output/reports/findings.html` | Interactive dashboard | Operator (final) |
| `docs/operator/QUICK_START.md` | Getting started (5 min) | Operator |
| `docs/operator/MASTER_AGENTS_REFERENCE.md` | All 34 agents explained | Operator |
| `docs/developer/UNIFIED_STATE_PROTOCOL.md` | 73-section protocol spec | Developer |
| `docs/developer/AGENT_INTEGRATION_TEMPLATE.md` | How to integrate agents | Developer |
| `docs/architect/WORKFLOW_DESIGN.md` | Phase design patterns | Architect |

---

## SUPPORT

For issues or questions, start with these:

1. **Documentation** — Check `docs/` for your role (operator/developer/architect)
2. **Logs** — Check `runtime/logs/workflow.log` for error details
3. **Schema Validation** — Check `config/schemas/` for expected format
4. **Agent Status** — Check `runtime/state/session.json` for agent progress

---

**Version**: 1.0 | **Status**: ✅ Production Ready | **34 Agents**: Integrated & Tested
