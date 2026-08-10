# QUICK START GUIDE - Running Your First Workflow
## For Operators - Get Up & Running in 5 Minutes

**Status**: ✅ Ready to go | **Time**: 5 minutes | **Prerequisites**: Python 3.13+, agents already integrated

---

## TL;DR - 3 Step Quick Start

### Step 1: Prepare Your Target
```
Target URL: https://your-target.com
Authorization:
  - Method: Bearer token / API key / OAuth
  - Token: Your actual auth credentials
Scope: *.your-target.com (authorized domains)
```

### Step 2: Start Workflow
```powershell
cd unified_hub
.\tools\launcher.ps1 -Interactive
```

### Step 3: Answer Questions
```
Target URL?           https://your-target.com
Environment?          staging / production
Authorization token?  paste_your_token_here
Scope boundaries?     *.your-target.com
Compliance?           PCI-DSS, SOC2, etc.
Destructive tests?    No (recommended)
PII access?           No (recommended)
```

**Done!** Workflow starts automatically. Monitor progress:
```powershell
Get-Content runtime/logs/workflow.log -Wait
```

---

## WHAT HAPPENS NEXT (2 Hours)

The 34 agents run through **7 phases**:

| Phase | Time | What's Happening |
|-------|------|------------------|
| **1** | 2 min | Security Orchestrator validates your target & permissions |
| **2** | 10 min | Recon Analyst & ReconForge map all surfaces + tech stack |
| **3** | 15 min | 4 agents in parallel: input analysis, architecture review, threat intel |
| **4** | 30 min | 7 scanners in parallel: API testing, HTTP attacks, code review, cloud, system, network, web |
| **5** | 20 min | Optional: 9 specialized agents (Salesforce, IoT, AI/ML, crypto, voice, etc.) |
| **6** | 10 min | 6 correlators find attack chains and systemic risks |
| **7** | 15 min | 6 reporters validate, filter, synthesize → generate final reports |

**Real-time status**: Watch `runtime/logs/workflow.log` or `runtime/state/session.json`

---

## MONITORING YOUR WORKFLOW

### Watch Live Logs
```powershell
# Real-time phase transitions
Get-Content runtime/logs/workflow.log -Wait

# Real-time findings (NDJSON format - one finding per line)
Get-Content output/findings/findings.ndjson -Wait

# Check current state
Get-Content runtime/state/session.json | ConvertFrom-Json | fl
```

### Check Agent Progress
```powershell
# Which agents have completed?
Get-Content runtime/state/session.json | ConvertFrom-Json | 
  Select-Object -ExpandProperty agent_progress | fl
```

### Handle Rate Limiting
If you see `429 Too Many Requests` errors:
- ✅ Normal behavior — agents backoff exponentially
- ✅ Global limit: 60 req/min (per workflow)
- ✅ Per-agent limit: 10 req/min (per agent)
- Agent will retry automatically

---

## AFTER WORKFLOW COMPLETES (Reports)

### 2 Hour Mark - Check Reports
```powershell
# All reports are here:
Get-ChildItem output/reports/

# Open interactive dashboard
Start-Process output/reports/findings.html

# Or view Excel master matrix
Invoke-Item output/reports/findings.xlsx
```

### Available Report Formats

| Format | Best For | Location |
|--------|----------|----------|
| **HTML** | Interactive exploration | `output/reports/findings.html` |
| **Excel** | Sorting, filtering, metrics | `output/reports/findings.xlsx` |
| **SARIF** | GitHub Actions, Azure DevOps | `output/reports/findings.sarif` |
| **Markdown** | Executive summary | `output/reports/findings.md` |
| **JSON** | Automation, scripting | `output/reports/summary.json` |
| **Shell** | Reproduce tests | `output/reports/curl_commands.sh` |

---

## UNDERSTANDING YOUR RESULTS

### Finding Severity Levels
```
🔴 CRITICAL   - Exploitable now, high business impact (fix immediately)
🟠 HIGH       - Likely exploitable, concerning (fix within 1 week)
🟡 MEDIUM     - Possible exploitation path, monitor (fix within 2 weeks)
🔵 LOW        - Low impact or hard to exploit (document & plan)
⚪ INFO       - Configuration notes & enrichment (reference only)
```

### Finding Confidence Levels
```
✅ HIGH       - Multiple agents confirmed, reproducible, well-evidenced
⚠️  MEDIUM    - One or two agents found it, good evidence
❓ LOW        - Single agent reported, needs manual verification
```

### Attack Path Example
Phase 6 Correlation finds:
```
1. Weak API auth token (Phase 4 API Scanner)
   + No rate limiting on login (Phase 4 HTTP Tester)
   + Hardcoded secret in code (Phase 4 Code Reviewer)
   = Attacker can brute-force account → full system access
```

These **correlated findings** are the most valuable!

---

## COMMON QUESTIONS

### Q: Can I restart if it fails?
**A**: Yes! 
- `session.json` tracks which phases completed
- Re-run `launcher.ps1` — it'll resume from where it stopped
- Or edit `runtime/state/session.json` to reset a phase

### Q: Can I modify the target during workflow?
**A**: Yes, but carefully:
- Edit `runtime/state/session.json` — change `target_url` or `authorized_domains`
- Agents read this on startup
- Existing phases won't re-run

### Q: Can I skip Phase 5 (Specialized)?
**A**: Yes:
- Edit `runtime/state/session.json` — set `skip_phases: ["5_specialized"]`
- Saves ~20 minutes, but misses domain-specific findings

### Q: How do I add a custom payload?
**A**: Edit `config/workflows/workflow_dag.json`:
- Find Phase 4 scanning agents
- Add your payload to their `attack_vectors` array
- They'll test it automatically

### Q: Where's the evidence for a finding?
**A**: In `output/findings/findings.ndjson`:
- Each line is one finding (JSON format)
- Includes: HTTP request, response, status code, payload, code snippet
- Open with: `cat output/findings/findings.ndjson | jq .`

### Q: Can I use this for compliance reports?
**A**: Yes!
- `findings.sarif` → GitHub Actions / Azure DevOps integration
- `findings.md` → Executive summary for stakeholders
- `findings.xlsx` → Detailed matrix for auditors
- All findings timestamped and agent-attributed

---

## TROUBLESHOOTING

### Issue: Workflow Stuck on Phase X
```powershell
# Check which agent is blocked
Get-Content runtime/logs/workflow.log | Select-String -Pattern "ERROR|WARN"

# Check agent state
Get-Content runtime/state/session.json | ConvertFrom-Json | 
  Select-Object -ExpandProperty agent_progress | 
  Where-Object status -eq "blocked"
```

**Solution**: 
1. Read the error message in logs
2. Check authorization token hasn't expired
3. Verify target is still reachable
4. Re-run `launcher.ps1` to resume

### Issue: No Findings Generated
Check:
1. **Authorization**: Is your token valid? (Phase 1 validates)
2. **Scope**: Are endpoints in `authorized_domains`? (Phase 2 discovers)
3. **Tech stack**: Is your tech detected? (Phase 3 intelligence)
4. **Access**: Can agent actually invoke endpoints?

View findings in real-time:
```powershell
# Live NDJSON stream
Get-Content output/findings/findings.ndjson -Tail 10 -Wait
```

### Issue: Rate Limited (429 Errors)
✅ **Expected behavior** — agents backoff automatically  
⚠️ **If happening too often**:
1. Increase `rate_limit_per_minute` in `runtime/state/session.json`
2. Or run phases at different times (sequential instead of parallel)

---

## PERFORMANCE TIPS

### Speed Up Workflow
1. **Skip Phase 5** — If you know your tech stack (removes ~20 min)
   - Edit `runtime/state/session.json` → `skip_phases: ["5"]`

2. **Reduce Scope** — Smaller target = faster scanning
   - Edit `runtime/state/session.json` → narrower `authorized_domains`

3. **Selective Scanning** — Only critical endpoints
   - Edit `config/workflows/workflow_dag.json` → Phase 4 agents with filter

### Slow Down for Stealth
1. **Reduce Rate Limit** — More time between requests
   - Edit `runtime/state/session.json` → lower `rate_limit_per_minute`

2. **Add Delays** — Between agent startup
   - Edit `config/workflows/workflow_dag.json` → `phase_delays`

---

## NEXT STEPS

### 1. Read Agent Reference
See all 34 agents: [`MASTER_AGENTS_REFERENCE.md`](MASTER_AGENTS_REFERENCE.md)

### 2. Understand Phases in Detail
Read: [`../../docs/developer/ORCHESTRATOR_INSTRUCTIONS.md`](../../docs/developer/ORCHESTRATOR_INSTRUCTIONS.md)

### 3. Customize Your Workflow
Edit: `runtime/state/session.json` and `config/workflows/workflow_dag.json`

### 4. Add Custom Agents or Payloads
See: [`../../docs/developer/AGENT_INTEGRATION_TEMPLATE.md`](../../docs/developer/AGENT_INTEGRATION_TEMPLATE.md)

### 5. Deploy to Copilot Studio
Run: `python ../../tools/deploy_to_studio.py`

---

## SUCCESS CRITERIA

Your workflow succeeded when you have:
- ✅ All 7 phases completed (check `runtime/logs/workflow.log`)
- ✅ Findings in `output/findings/findings.ndjson` (grep for your target)
- ✅ Reports generated in `output/reports/` (xlsx, html, sarif, md, json)
- ✅ No critical errors in `runtime/logs/errors.log`
- ✅ Agent correlation findings in Phase 6 (attack paths)

---

**Time to completion**: ~2 hours  
**Hands-on time**: ~5 minutes (launch + monitor)  
**Report quality**: Enterprise-grade, multi-format, evidence-backed

Good luck! 🚀
