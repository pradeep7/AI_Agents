#!/usr/bin/env python3
"""
Unified Security Agent Hub - Agent Integration Script v2 (SIMPLIFIED & DEBUGGED)
Fast agent integration with explicit per-agent error handling and validation.
"""

import json
import zipfile
from pathlib import Path
from datetime import datetime
from typing import Dict, List, Tuple

# ============================================================================
# CONFIGURATION
# ============================================================================

HUB_PATH = Path(__file__).parent
AGENTS_ROOT = HUB_PATH.parent
EXTRACT_DIR = HUB_PATH / "_agents_work"
INTEGRATION_LOG = HUB_PATH / "logs" / "agent_integration.log"

# Simple agent → phases mapping
AGENTS = {
    "Security Orchestrator.zip": ["1_scope_auth", "6_correlation"],
    "Security Recon Analyst.zip": ["2_discovery"],
    "ReconForge Orchestrator.zip": ["2_discovery"],
    "Surface Input Mapper.zip": ["3_recon_parallel"],
    "Security Arch Intel.zip": ["3_recon_parallel"],
    "Web Security Architect.zip": ["3_recon_parallel"],
    "Security Intel Hub.zip": ["3_recon_parallel"],
    "API Security Orchestrator.zip": ["4_scanning_parallel"],
    "HTTP Security Tester.zip": ["4_scanning_parallel"],
    "Secure Code Reviewer.zip": ["4_scanning_parallel"],
    "Multi-Cloud Security.zip": ["4_scanning_parallel"],
    "System Security Intel.zip": ["4_scanning_parallel"],
    "Network Security Intel.zip": ["4_scanning_parallel"],
    "Web Security Analyst.zip": ["4_scanning_parallel"],
    "Salesforce Security AI.zip": ["5_specialized_optional"],
    "IoT Security Intel.zip": ["5_specialized_optional"],
    "Wireless Security Intel.zip": ["5_specialized_optional"],
    "AI ML Security Mentor.zip": ["5_specialized_optional"],
    "Abuse Crypto Reviewer.zip": ["5_specialized_optional"],
    "Voice AI Red Team.zip": ["5_specialized_optional"],
    "Prompt Scenario Agent.zip": ["5_specialized_optional"],
    "Threat Model Mentor.zip": ["6_correlation"],
    "Zero Trust Enforcer.zip": ["6_correlation"],
    "Security Drift Monitor.zip": ["6_correlation"],
    "Auth Access Playbook.zip": ["6_correlation"],
    "Security Report Critic.zip": ["7_reporting"],
    "Security Report Griller.zip": ["7_reporting"],
    "Pentest Evidence Coach.zip": ["7_reporting"],
    "Security Scenario Planner.zip": ["7_reporting"],
    "Attack Simulation Agent.zip": ["5_specialized_optional"],
    "Security IR Playbook.zip": ["5_specialized_optional"],
    "Device Trust Architect.zip": ["6_correlation"],
    "Security Prompt Architect.zip": ["7_reporting"],
    "Expert Answers Agent.zip": ["support"],
}

PROTOCOL_PREAMBLE = """You are part of a unified 34-agent security assessment system.

CRITICAL AT STARTUP:
1. Read: unified_hub/state/session.json (target, permissions, scope)
2. Read: unified_hub/evidence/findings.ndjson (prior findings context)
3. Check: Authorized domains, rate limits, PII restrictions

SCOPE ENFORCEMENT (NON-NEGOTIABLE):
- DO NOT test unauthorized domains
- DO NOT capture PII unless permitted
- DO NOT exceed rate limits (backoff on 429)
- DO NOT run destructive tests unless allowed

FINDINGS FORMAT (NDJSON - one JSON per line):
{
  "id": "AGENT_NAME-001",
  "timestamp": "2026-08-10T14:35:22Z",
  "agent": "Your Agent Name",
  "severity": "CRITICAL|HIGH|MEDIUM|LOW|INFO",
  "confidence": "HIGH|MEDIUM|LOW",
  "title": "Vulnerability title",
  "target": {"type": "endpoint", "url": "...", "method": "GET", "path": "...", "line": 42},
  "evidence": {"http_request": "...", "http_response": "...", "status_code": 200},
  "remediation": {"priority": 1, "recommendation": "...", "cwe_id": "CWE-639"}
}

Append to: unified_hub/evidence/findings.ndjson

WORKFLOW PHASES:
- Phase 1: Scope & Auth (Orchestrator only)
- Phase 2: Discovery (mapping)
- Phase 3: Recon Parallel (4 agents)
- Phase 4: Scanning Parallel (7 agents, rate-limited)
- Phase 5: Specialized (tech-specific)
- Phase 6: Correlation (attack paths)
- Phase 7: Reporting (validation & synthesis)
"""

# ============================================================================
# HELPER FUNCTIONS
# ============================================================================

def find_declarative_agent_json(extracted_dir: Path) -> Path | None:
    """Find declarativeAgent_*.json in extracted directory."""
    for file in extracted_dir.rglob("declarativeAgent_*.json"):
        return file
    return None


def update_agent_instructions(zip_path: Path, extracted_dir: Path, agent_name: str) -> Tuple[bool, str]:
    """
    Update agent instructions with unified protocol preamble.
    Returns: (success, message)
    """
    try:
        # Find the JSON file
        agent_json = find_declarative_agent_json(extracted_dir)
        if not agent_json:
            return False, f"No declarativeAgent JSON found"
        
        # Read JSON
        with open(agent_json, 'r', encoding='utf-8') as f:
            agent_def = json.load(f)
        
        # Get existing instructions
        existing_instructions = agent_def.get("instructions", "")
        
        # Prepend protocol
        new_instructions = PROTOCOL_PREAMBLE + "\n\n" + existing_instructions
        agent_def["instructions"] = new_instructions
        
        # Write back
        with open(agent_json, 'w', encoding='utf-8') as f:
            json.dump(agent_def, f, indent=2, ensure_ascii=False)
        
        return True, f"✓ Instructions updated: {agent_json.name}"
    
    except json.JSONDecodeError as e:
        return False, f"JSON parse error: {e}"
    except Exception as e:
        return False, f"Update error: {e}"


def integrate_agent(agent_zip: Path) -> Dict:
    """Extract, update, and rezip a single agent."""
    agent_name = agent_zip.name
    result = {
        "agent": agent_name,
        "extracted": False,
        "updated": False,
        "rezipped": False,
        "errors": []
    }
    
    # Create temp extract directory
    extract_path = EXTRACT_DIR / agent_name.replace(".zip", "")
    
    try:
        # Extract
        with zipfile.ZipFile(agent_zip, 'r') as zf:
            zf.extractall(extract_path)
        result["extracted"] = True
        
        # Update
        success, msg = update_agent_instructions(agent_zip, extract_path, agent_name)
        if success:
            result["updated"] = True
        else:
            result["errors"].append(msg)
        
        # Rezip (always, even if update failed - for cleanliness)
        # Backup original
        backup_zip = agent_zip.with_suffix('.zip.bak')
        if not backup_zip.exists():
            agent_zip.rename(backup_zip)
        
        # Create new zip from extracted contents
        with zipfile.ZipFile(agent_zip, 'w', zipfile.ZIP_DEFLATED) as zf:
            for file_path in extract_path.rglob('*'):
                if file_path.is_file():
                    arcname = file_path.relative_to(extract_path)
                    zf.write(file_path, arcname)
        result["rezipped"] = True
        
        return result
    
    except Exception as e:
        result["errors"].append(f"Critical error: {str(e)}")
        return result
    
    finally:
        # Cleanup extract directory
        if extract_path.exists():
            import shutil
            shutil.rmtree(extract_path, ignore_errors=True)


def run_integration():
    """Main integration routine for all 34 agents."""
    
    # Setup
    EXTRACT_DIR.mkdir(parents=True, exist_ok=True)
    INTEGRATION_LOG.parent.mkdir(parents=True, exist_ok=True)
    
    # Stats
    stats = {
        "total": len(AGENTS),
        "extracted": 0,
        "updated": 0,
        "rezipped": 0,
        "failed": 0,
        "errors": []
    }
    
    results = []
    
    print("\n" + "="*70)
    print("UNIFIED AGENT INTEGRATION - v2 (SIMPLIFIED)")
    print("="*70 + "\n")
    
    # Process each agent
    for agent_name in sorted(AGENTS.keys()):
        agent_zip = AGENTS_ROOT / agent_name
        
        if not agent_zip.exists():
            print(f"[!] {agent_name:45} NOT FOUND (skipped)")
            stats["errors"].append(f"{agent_name}: zip not found")
            continue
        
        print(f"[*] {agent_name:45} ", end="", flush=True)
        
        # Integrate
        result = integrate_agent(agent_zip)
        results.append(result)
        
        # Update stats
        if result["extracted"]:
            stats["extracted"] += 1
        if result["updated"]:
            stats["updated"] += 1
        if result["rezipped"]:
            stats["rezipped"] += 1
        if result["errors"]:
            stats["failed"] += 1
            stats["errors"].extend(result["errors"])
        
        # Report
        status = "[OK]" if result["updated"] else "[?]"
        print(f"{status} [Extracted:{result['extracted']} Updated:{result['updated']} Rezipped:{result['rezipped']}]")
        if result["errors"]:
            for error in result["errors"]:
                print(f"     ERROR: {error}")
    
    # Summary
    print("\n" + "="*70)
    print(f"STATISTICS:")
    print(f"  Total:       {stats['total']}")
    print(f"  Extracted:   {stats['extracted']}/{stats['total']}")
    print(f"  Updated:     {stats['updated']}/{stats['total']}  ← KEY METRIC")
    print(f"  Rezipped:    {stats['rezipped']}/{stats['total']}")
    print(f"  Failed:      {stats['failed']}/{stats['total']}")
    print("="*70 + "\n")
    
    # Write log
    log_content = f"""UNIFIED AGENT INTEGRATION REPORT - v2
Timestamp: {datetime.now().isoformat()}

SUMMARY:
- Total Agents:     {stats['total']}
- Extracted:        {stats['extracted']}/{stats['total']}
- Updated:          {stats['updated']}/{stats['total']}
- Rezipped:         {stats['rezipped']}/{stats['total']}
- Failed:           {stats['failed']}/{stats['total']}

DETAILED RESULTS:
"""
    
    for result in results:
        status = "✓" if result["updated"] else "✗"
        log_content += f"\n{status} {result['agent']}\n"
        log_content += f"   Extracted: {result['extracted']}\n"
        log_content += f"   Updated:   {result['updated']}\n"
        log_content += f"   Rezipped:  {result['rezipped']}\n"
        if result["errors"]:
            for error in result["errors"]:
                log_content += f"   ERROR: {error}\n"
    
    if stats["errors"]:
        log_content += f"\nGLOBAL ERRORS:\n"
        for error in stats["errors"]:
            log_content += f"  - {error}\n"
    
    with open(INTEGRATION_LOG, 'w', encoding='utf-8') as f:
        f.write(log_content)
    
    print(f"[+] Log written: {INTEGRATION_LOG}")
    print(f"\nKEY RESULT: {stats['updated']} agents updated with unified protocol")
    
    # Cleanup
    if EXTRACT_DIR.exists():
        import shutil
        shutil.rmtree(EXTRACT_DIR, ignore_errors=True)


if __name__ == "__main__":
    run_integration()
