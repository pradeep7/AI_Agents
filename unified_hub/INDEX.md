# UNIFIED SECURITY AGENT HUB - COMPLETE FILE INDEX
## Master Directory of All Files, Their Purpose & Navigation

**Last Updated**: 2026-08-10  
**Total Files**: 40+ | **Organized By**: Purpose & Audience

---

## QUICK REFERENCE BY ROLE

### 👤 For Operators (Running Workflows)
**Start here:**
- [`README.md`](README.md) — System overview and getting started
- [`docs/operator/QUICK_START.md`](docs/operator/QUICK_START.md) — 5-minute guide

**Key References:**
- [`docs/operator/MASTER_AGENTS_REFERENCE.md`](docs/operator/MASTER_AGENTS_REFERENCE.md) — All 34 agents explained
- [`runtime/state/session.json`](runtime/state/session.json) — Current workflow state (check your progress)
- [`runtime/logs/workflow.log`](runtime/logs/workflow.log) — Live execution log
- [`output/findings/findings.ndjson`](output/findings/findings.ndjson) — Real-time findings stream

**Tools:**
- [`tools/launcher.ps1`](tools/launcher.ps1) — Start a new workflow

---

### 👨‍💻 For Developers (Integrating Agents)
**Start here:**
- [`docs/developer/AGENT_INTEGRATION_TEMPLATE.md`](docs/developer/AGENT_INTEGRATION_TEMPLATE.md) — Step-by-step integration guide

**Deep Dives:**
- [`docs/developer/UNIFIED_STATE_PROTOCOL.md`](docs/developer/UNIFIED_STATE_PROTOCOL.md) — 73-section protocol specification
- [`docs/developer/ORCHESTRATOR_INSTRUCTIONS.md`](docs/developer/ORCHESTRATOR_INSTRUCTIONS.md) — How the hub coordinates agents
- [`docs/developer/BUILD_SUMMARY.md`](docs/developer/BUILD_SUMMARY.md) — Architecture decisions & rationale

**Schemas (Validation):**
- [`config/schemas/evidence_schema.json`](config/schemas/evidence_schema.json) — 180-property finding schema
- [`config/schemas/agent_registry.json`](config/schemas/agent_registry.json) — All 34 agents with capabilities
- [`config/schemas/session_schema.json`](config/schemas/session_schema.json) — Workflow state validation

**Tools:**
- [`tools/integrate_all_agents.py`](tools/integrate_all_agents.py) — Batch integrate agents into .zip files
- [`tools/validate_structure.py`](tools/validate_structure.py) — Check system integrity

---

### 🏗️ For Architects (Designing Workflows)
**Start here:**
- [`docs/architect/WORKFLOW_DESIGN.md`](docs/architect/WORKFLOW_DESIGN.md) — Phase design patterns *(create this)*

**Workflow Definitions:**
- [`config/workflows/workflow_dag.json`](config/workflows/workflow_dag.json) — 7-phase execution graph
  - Phases: Sequential `[1,2,6,7]` + Parallel `[3,4,5]`
  - Rate limits: 60 req/min global, 10 per agent
  - Timeouts, retries, error handling

**Advanced Topics:**
- [`docs/developer/ORCHESTRATOR_INSTRUCTIONS.md`](docs/developer/ORCHESTRATOR_INSTRUCTIONS.md) — Phase orchestration logic
- [`docs/architect/PHASE_SPECIFICATIONS.md`](docs/architect/PHASE_SPECIFICATIONS.md) — Detailed phase blueprints *(create this)*

---

## COMPLETE FILE STRUCTURE

### 📋 ROOT DIRECTORY

```
unified_hub/
├── README.md                        ← START HERE (system overview)
└── INDEX.md                         ← You are here (file directory)
```

**Key Files**:
| File | Purpose |
|------|---------|
| `README.md` | System overview, navigation, next steps |
| `INDEX.md` | This file — complete directory |

---

### 📁 `config/` - Configuration & Validation Schemas

```
config/
├── schemas/
│   ├── evidence_schema.json         ← Find validation (180 properties)
│   ├── agent_registry.json          ← All 34 agents + metadata
│   └── session_schema.json          ← Workflow state validation
│
└── workflows/
    └── workflow_dag.json            ← 7-phase execution graph
```

**Key Files**:
| File | Purpose | Audience |
|------|---------|----------|
| `evidence_schema.json` | Validates finding JSON structure (180 properties) | Developer |
| `agent_registry.json` | Defines all 34 agents, capabilities, peer routing | Developer |
| `session_schema.json` | Validates workflow state and permissions | Developer |
| `workflow_dag.json` | Phase ordering, parallelization, rate limits | Architect |

**Sample Usage**:
```python
# Load agent registry
agents = json.load(open('config/schemas/agent_registry.json'))
print(agents['agents']['scanning'][0]['name'])  # "API Security Orchestrator"

# Check phase definition
workflow = json.load(open('config/workflows/workflow_dag.json'))
phases = workflow['phases']  # 7 total phases
```

---

### 🛠️ `tools/` - Maintenance & Deployment Scripts

```
tools/
├── integrate_all_agents.py          ← Batch integrate 34 agents
├── launcher.ps1                     ← CLI workflow starter
├── deploy_to_studio.py              ← Upload to Copilot Studio (plan)
└── validate_structure.py            ← System integrity check (plan)
```

**Key Files**:
| File | Purpose | When to Use |
|------|---------|------------|
| `integrate_all_agents.py` | Extract → Update instructions → Rezip all 34 agents | Initial setup only |
| `launcher.ps1` | Interactive CLI to start workflows | Before each assessment |
| `deploy_to_studio.py` | Upload agents to Copilot Studio | Deployment |
| `validate_structure.py` | Verify all files, schemas, agents are correct | Troubleshooting |

**Running Tools**:
```powershell
# Start a workflow
.\tools/launcher.ps1 -Interactive

# Check system health
python tools/validate_structure.py

# Integrate additional agents (rare)
python tools/integrate_all_agents.py
```

---

### ⏱️ `runtime/` - Live Execution State & Logs

```
runtime/
├── state/
│   ├── session.json                 ← ACTIVE workflow state
│   └── session_template.json        ← Template for new workflows
│
└── logs/
    ├── workflow.log                 ← Phase transitions & timings
    ├── agent_integration.log        ← Integration history
    └── errors.log                   ← Execution errors
```

**Key Files**:
| File | Purpose | Real-Time? |
|------|---------|------------|
| `state/session.json` | Current workflow state, permissions, agent progress | ✅ Updates live |
| `logs/workflow.log` | Phase transitions, timings, status changes | ✅ Appends live |
| `logs/agent_integration.log` | Result of last `tools/integrate_all_agents.py` run | ❌ Historical |
| `logs/errors.log` | Errors and warnings during execution | ✅ Appends live |

**Monitoring**:
```powershell
# Watch workflow in real-time
Get-Content runtime/logs/workflow.log -Wait

# Check current state
Get-Content runtime/state/session.json | ConvertFrom-Json | fl

# Check agent progress
Get-Content runtime/state/session.json | ConvertFrom-Json | 
  Select-Object -ExpandProperty agent_progress | sort status
```

---

### 📊 `output/` - Generated Artifacts & Reports

```
output/
├── findings/
│   └── findings.ndjson              ← Append-only evidence ledger (real-time)
│
└── reports/
    ├── findings.xlsx                ← Excel master matrix (32 sheets)
    ├── findings.html                ← Interactive HTML dashboard
    ├── findings.sarif               ← CI/CD format (GitHub, Azure)
    ├── findings.md                  ← Executive summary (Markdown)
    ├── summary.json                 ← Structured data export
    └── curl_commands.sh             ← Sanitized test scripts
```

**Key Files**:
| File | Purpose | Generated When | Format |
|------|---------|----------------|--------|
| `findings/findings.ndjson` | All findings from all agents (one JSON per line) | Real-time (Phase 2+) | NDJSON |
| `reports/findings.xlsx` | Master spreadsheet with 32 sheets (sortable, filterable) | Phase 7 complete | Excel |
| `reports/findings.html` | Interactive dashboard, severity colors, export buttons | Phase 7 complete | HTML |
| `reports/findings.sarif` | GitHub Actions / Azure DevOps integration format | Phase 7 complete | SARIF JSON |
| `reports/findings.md` | Executive summary (human-readable) | Phase 7 complete | Markdown |
| `reports/summary.json` | Findings in JSON array (automation-friendly) | Phase 7 complete | JSON |
| `reports/curl_commands.sh` | Bash script to reproduce each test | Phase 7 complete | Shell |

**Accessing Reports**:
```powershell
# Watch findings appear in real-time
Get-Content output/findings/findings.ndjson -Tail 10 -Wait

# Open Excel when done
Invoke-Item output/reports/findings.xlsx

# Open HTML dashboard
Start-Process output/reports/findings.html

# View summary
Get-Content output/reports/summary.json | ConvertFrom-Json | fl
```

---

### 📚 `docs/` - Documentation by Audience

```
docs/
├── operator/
│   ├── QUICK_START.md               ← 5-minute getting started guide
│   ├── MASTER_AGENTS_REFERENCE.md   ← All 34 agents, phases, interconnections
│   └── TROUBLESHOOTING.md           ← Common issues & fixes (plan)
│
├── developer/
│   ├── AGENT_INTEGRATION_TEMPLATE.md ← Step-by-step agent integration
│   ├── UNIFIED_STATE_PROTOCOL.md    ← 73-section protocol specification
│   ├── ORCHESTRATOR_INSTRUCTIONS.md ← Hub implementation details
│   ├── BUILD_SUMMARY.md             ← Architecture & design decisions
│   └── EXAMPLES.md                  ← Code samples (plan)
│
└── architect/
    ├── WORKFLOW_DESIGN.md           ← Phase design patterns (plan)
    ├── PHASE_SPECIFICATIONS.md      ← Detailed phase blueprints (plan)
    └── INTEGRATION_PATTERNS.md      ← How agents coordinate (plan)
```

**Navigation Guide**:

**For Operators:**
1. Start: [`operator/QUICK_START.md`](docs/operator/QUICK_START.md) (5 minutes)
2. Reference: [`operator/MASTER_AGENTS_REFERENCE.md`](docs/operator/MASTER_AGENTS_REFERENCE.md) (all 34 agents explained)
3. Troubleshooting: [`operator/TROUBLESHOOTING.md`](docs/operator/TROUBLESHOOTING.md) (resolve issues)

**For Developers:**
1. Start: [`developer/AGENT_INTEGRATION_TEMPLATE.md`](docs/developer/AGENT_INTEGRATION_TEMPLATE.md) (how to integrate)
2. Deep dive: [`developer/UNIFIED_STATE_PROTOCOL.md`](docs/developer/UNIFIED_STATE_PROTOCOL.md) (protocol spec)
3. Implementation: [`developer/ORCHESTRATOR_INSTRUCTIONS.md`](docs/developer/ORCHESTRATOR_INSTRUCTIONS.md) (how hub works)
4. Decisions: [`developer/BUILD_SUMMARY.md`](docs/developer/BUILD_SUMMARY.md) (why things are done this way)

**For Architects:**
1. Design: [`architect/WORKFLOW_DESIGN.md`](docs/architect/WORKFLOW_DESIGN.md) (phase design patterns)
2. Blueprints: [`architect/PHASE_SPECIFICATIONS.md`](docs/architect/PHASE_SPECIFICATIONS.md) (detailed specs)
3. Coordination: [`architect/INTEGRATION_PATTERNS.md`](docs/architect/INTEGRATION_PATTERNS.md) (agent interaction)

---

## FILE PURPOSES AT A GLANCE

### Setup & Configuration
| File | Purpose | Status |
|------|---------|--------|
| `config/schemas/agent_registry.json` | All 34 agents defined | ✅ Present |
| `config/schemas/evidence_schema.json` | Finding validation | ✅ Present |
| `config/workflows/workflow_dag.json` | Phase execution graph | ✅ Present |
| `tools/integrate_all_agents.py` | Batch integrate agents | ✅ Ready |

### Operations & Monitoring
| File | Purpose | Status |
|------|---------|--------|
| `tools/launcher.ps1` | Start workflows | ✅ Ready |
| `runtime/state/session.json` | Workflow state | ✅ Template present |
| `runtime/logs/workflow.log` | Execution logs | ✅ Created on run |
| `output/findings/findings.ndjson` | Evidence ledger | ✅ Created on run |

### Documentation
| File | Purpose | Status |
|------|---------|--------|
| `README.md` | System overview | ✅ Complete |
| `INDEX.md` | This directory | ✅ You are here |
| `docs/operator/QUICK_START.md` | Getting started | ✅ Complete |
| `docs/operator/MASTER_AGENTS_REFERENCE.md` | Agent reference | ✅ Complete |
| `docs/developer/AGENT_INTEGRATION_TEMPLATE.md` | Integration guide | ✅ Complete |
| `docs/developer/UNIFIED_STATE_PROTOCOL.md` | Protocol spec | ✅ Complete |
| `docs/developer/ORCHESTRATOR_INSTRUCTIONS.md` | Hub details | ✅ Complete |

### Reporting
| File | Purpose | Status |
|------|---------|--------|
| `output/reports/findings.html` | Dashboard | ✅ Created on completion |
| `output/reports/findings.xlsx` | Master matrix | ✅ Created on completion |
| `output/reports/findings.sarif` | CI/CD format | ✅ Created on completion |

---

## QUICK COMMANDS

### Operator Commands
```powershell
# Start a workflow
cd unified_hub
.\tools/launcher.ps1 -Interactive

# Watch workflow progress
Get-Content runtime/logs/workflow.log -Wait

# Check findings in real-time
Get-Content output/findings/findings.ndjson -Tail 5 -Wait

# View final reports
Invoke-Item output/reports/findings.html
```

### Developer Commands
```powershell
# Validate all agents integrated
python tools/validate_structure.py

# Check agent registry
Get-Content config/schemas/agent_registry.json | ConvertFrom-Json | 
  Select-Object -ExpandProperty agents

# Review protocol spec
Get-Content docs/developer/UNIFIED_STATE_PROTOCOL.md | head -50
```

### Architect Commands
```powershell
# View workflow phases
Get-Content config/workflows/workflow_dag.json | ConvertFrom-Json | 
  Select-Object -ExpandProperty phases

# Check phase ordering
Get-Content config/workflows/workflow_dag.json | ConvertFrom-Json | 
  Select-Object -ExpandProperty execution_order
```

---

## WHAT'S WHERE?

**I need to...**
| Goal | File |
|------|------|
| Start a workflow | `tools/launcher.ps1` |
| Understand the 7 phases | `docs/operator/MASTER_AGENTS_REFERENCE.md` |
| Monitor progress | `runtime/logs/workflow.log` |
| Find findings | `output/findings/findings.ndjson` |
| Get a report | `output/reports/findings.{html,xlsx,sarif,md,json}` |
| Integrate a new agent | `docs/developer/AGENT_INTEGRATION_TEMPLATE.md` |
| Understand the protocol | `docs/developer/UNIFIED_STATE_PROTOCOL.md` |
| Customize phases | `config/workflows/workflow_dag.json` |
| Validate findings schema | `config/schemas/evidence_schema.json` |
| Check all agents | `config/schemas/agent_registry.json` |

---

## FILES BY AUDIENCE

### 👤 Operators (Running Workflows)
✅ Read:
- `README.md`
- `docs/operator/QUICK_START.md`
- `docs/operator/MASTER_AGENTS_REFERENCE.md`

✅ Use:
- `tools/launcher.ps1`
- `runtime/logs/workflow.log` (monitor)
- `output/reports/findings.html` (results)

❌ Don't need:
- `config/schemas/` (internal validation)
- `docs/developer/` (developer docs)
- `docs/architect/` (architecture)

### 👨‍💻 Developers (Modifying Agents)
✅ Read:
- `docs/developer/AGENT_INTEGRATION_TEMPLATE.md`
- `docs/developer/UNIFIED_STATE_PROTOCOL.md`
- `docs/developer/ORCHESTRATOR_INSTRUCTIONS.md`

✅ Use:
- `config/schemas/` (understand structure)
- `tools/integrate_all_agents.py` (integrate)
- `tools/validate_structure.py` (verify)

✅ May tweak:
- `config/workflows/workflow_dag.json` (phase logic)

### 🏗️ Architects (Designing Workflows)
✅ Read:
- `docs/architect/WORKFLOW_DESIGN.md`
- `config/workflows/workflow_dag.json`

✅ Modify:
- `config/workflows/workflow_dag.json` (phase ordering, parallelization)
- `config/schemas/agent_registry.json` (agent routing)

✅ Reference:
- `docs/developer/ORCHESTRATOR_INSTRUCTIONS.md` (how phases work)

---

## STATISTICS

| Category | Count | Notes |
|----------|-------|-------|
| **Agents** | 34 | All integrated with unified protocol |
| **Phases** | 7 | Sequential: 1,2,6,7 / Parallel: 3,4,5 |
| **Documentation Files** | 6+ | Organized by audience |
| **Configuration Files** | 4 | Schemas + workflows |
| **Report Formats** | 6 | HTML, Excel, SARIF, Markdown, JSON, Shell |
| **Total Files** | 40+ | Growing |

---

## GETTING STARTED

1. **First Time?** → Read [`README.md`](README.md)
2. **Want to run workflow?** → Read [`docs/operator/QUICK_START.md`](docs/operator/QUICK_START.md)
3. **Need to integrate agent?** → Read [`docs/developer/AGENT_INTEGRATION_TEMPLATE.md`](docs/developer/AGENT_INTEGRATION_TEMPLATE.md)
4. **Designing custom flow?** → Read [`docs/architect/WORKFLOW_DESIGN.md`](docs/architect/WORKFLOW_DESIGN.md) + [`config/workflows/workflow_dag.json`](config/workflows/workflow_dag.json)

---

**Version**: 1.0 | **Status**: ✅ Complete | **Last Updated**: 2026-08-10
