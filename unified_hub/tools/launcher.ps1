#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Security Agent Hub Launcher - Start unified 34-agent security assessment workflows
.DESCRIPTION
    CLI entry point for initiating comprehensive security assessments using the unified
    protocol. Manages workflow initialization, phase orchestration, and result reporting.
.PARAMETER TargetUrl
    The target URL to assess (e.g., https://api.example.com)
.PARAMETER Environment
    Environment type: staging, production, test
.PARAMETER BearerToken
    Bearer token for authentication (will be hashed, not stored in plain text)
.PARAMETER Scope
    Scope description (domains, endpoints, resources)
.PARAMETER ComplianceFrameworks
    Comma-separated compliance frameworks (PCI-DSS, SOC2, HIPAA)
.PARAMETER AllowDestructiveTests
    Allow destructive tests (DELETE, PUT on production data)
.PARAMETER AllowPiiAccess
    Allow capturing PII in findings
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory=$false)]
    [string]$TargetUrl,

    [Parameter(Mandatory=$false)]
    [string]$Environment = "staging",

    [Parameter(Mandatory=$false)]
    [string]$BearerToken,

    [Parameter(Mandatory=$false)]
    [string]$Scope = "Full stack API assessment",

    [Parameter(Mandatory=$false)]
    [string]$ComplianceFrameworks = "none",

    [Parameter(Mandatory=$false)]
    [switch]$AllowDestructiveTests,

    [Parameter(Mandatory=$false)]
    [switch]$AllowPiiAccess,

    [Parameter(Mandatory=$false)]
    [switch]$Interactive = $true
)

# ============================================================================
# CONFIGURATION
# ============================================================================

$HubPath = Split-Path -Parent $PSScriptRoot
$UnifiedHubPath = Join-Path $HubPath "unified_hub"
$StatePath = Join-Path $UnifiedHubPath "state"
$EvidencePath = Join-Path $UnifiedHubPath "evidence"
$SchemasPath = Join-Path $UnifiedHubPath "schemas"
$WorkflowsPath = Join-Path $UnifiedHubPath "workflows"
$LogsPath = Join-Path $UnifiedHubPath "logs"
$ReportsPath = Join-Path $UnifiedHubPath "reports"

$SessionFile = Join-Path $StatePath "session.json"
$EvidenceFile = Join-Path $EvidencePath "findings.ndjson"
$RegistryFile = Join-Path $SchemasPath "agent_registry.json"
$DagFile = Join-Path $WorkflowsPath "workflow_dag.json"
$LogFile = Join-Path $LogsPath "workflow.log"

# ============================================================================
# FUNCTIONS
# ============================================================================

function Initialize-Hub {
    <#
    .SYNOPSIS
        Ensure all required directories and files exist
    #>
    Write-Host "📁 Initializing hub structure..." -ForegroundColor Cyan

    $paths = @($StatePath, $EvidencePath, $SchemasPath, $WorkflowsPath, $LogsPath, $ReportsPath)
    foreach ($path in $paths) {
        if (-not (Test-Path $path)) {
            New-Item -ItemType Directory -Path $path -Force | Out-Null
        }
    }

    Write-Host "✅ Hub structure ready" -ForegroundColor Green
}

function Get-UserInputInteractive {
    <#
    .SYNOPSIS
        Prompt user for workflow parameters
    #>
    Write-Host "`n" -ForegroundColor Cyan
    Write-Host "╔════════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
    Write-Host "║     SECURITY AGENT HUB - UNIFIED ASSESSMENT LAUNCHER            ║" -ForegroundColor Cyan
    Write-Host "╚════════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan

    Write-Host "`n📋 WORKFLOW CONFIGURATION" -ForegroundColor Yellow

    # Target URL
    if (-not $TargetUrl) {
        $TargetUrl = Read-Host "Target URL (e.g., https://api.example.com)"
    }

    # Environment
    Write-Host "`nEnvironment type:"
    Write-Host "  1) staging (default)"
    Write-Host "  2) production"
    Write-Host "  3) test"
    $envChoice = Read-Host "Select [1-3]" -Default "1"
    $Environment = @("staging", "production", "test")[$envChoice - 1]

    # Authorization
    Write-Host "`nAuthorization type:"
    Write-Host "  1) Bearer token"
    Write-Host "  2) API Key"
    Write-Host "  3) OAuth"
    Write-Host "  4) Basic auth"
    Write-Host "  5) None"
    $authChoice = Read-Host "Select [1-5]" -Default "1"

    $AuthType = @("bearer_token", "api_key", "oauth", "basic_auth", "none")[$authChoice - 1]
    
    if ($AuthType -ne "none") {
        $BearerToken = Read-Host "Enter credentials (will be hashed)" -AsSecureString
    }

    # Scope
    if (-not $Scope) {
        $Scope = Read-Host "Scope description (e.g., Full API assessment)" -Default "Full stack API assessment"
    }

    # Compliance
    Write-Host "`nCompliance frameworks (comma-separated):"
    Write-Host "  Examples: PCI-DSS, SOC2, HIPAA, NIST, CIS, GDPR"
    if (-not $ComplianceFrameworks) {
        $ComplianceFrameworks = Read-Host "Enter frameworks" -Default "none"
    }

    # Destructive tests
    Write-Host "`n"
    $destructive = Read-Host "Allow destructive tests (DELETE/PUT)? [y/n]" -Default "n"
    $AllowDestructiveTests = $destructive -eq "y"

    # PII access
    $piiAccess = Read-Host "Allow PII capture in findings? [y/n]" -Default "n"
    $AllowPiiAccess = $piiAccess -eq "y"

    return @{
        TargetUrl = $TargetUrl
        Environment = $Environment
        AuthType = $AuthType
        BearerToken = $BearerToken
        Scope = $Scope
        Compliance = $ComplianceFrameworks.Split(',') | ForEach-Object { $_.Trim() }
        AllowDestructiveTests = $AllowDestructiveTests
        AllowPiiAccess = $AllowPiiAccess
    }
}

function New-SessionId {
    <#
    .SYNOPSIS
        Generate unique session ID
    #>
    $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $random = Get-Random -Minimum 100 -Maximum 999
    return "sess_${timestamp}_${random}"
}

function New-SessionJson {
    <#
    .SYNOPSIS
        Create session.json from user input
    #>
    param($Config)

    $sessionId = New-SessionId
    $now = (Get-Date).ToUniversalTime().ToString("o")

    # Hash bearer token if provided
    $tokenHash = ""
    if ($Config.BearerToken) {
        $tokenBytes = [System.Text.Encoding]::UTF8.GetBytes($Config.BearerToken)
        $hashAlgo = [System.Security.Cryptography.SHA256]::Create()
        $hashBytes = $hashAlgo.ComputeHash($tokenBytes)
        $tokenHash = "sha256:" + [Convert]::ToBase64String($hashBytes).Substring(0, 20) + "..."
    }

    # Extract domain from URL
    $uri = [System.Uri]::new($Config.TargetUrl)
    $authorizedDomains = @($uri.Host, "*.$($uri.Host)")

    $session = @{
        session_id = $sessionId
        workflow_name = "comprehensive_security_assessment"
        started_at = $now
        status = "ACTIVE"
        current_phase = "phase_1_scope_auth"
        current_agent = "Security Orchestrator"
        scope = @{
            target_url = $Config.TargetUrl
            target_type = if ($Config.TargetUrl -match "/api") { "api" } else { "web" }
            environments = @($Config.Environment)
            auth_type = $Config.AuthType
            auth_token_hash = $tokenHash
            scope_description = $Config.Scope
        }
        permissions = @{
            authorized_domains = $authorizedDomains
            authorized_methods = @("GET", "POST", "PUT", "DELETE", "PATCH", "HEAD", "OPTIONS")
            rate_limit_per_minute = 60
            rate_limit_per_hour = 1000
            do_not_touch_endpoints = @()
            do_not_access_pii = -not $Config.AllowPiiAccess
            destructive_tests_allowed = $Config.AllowDestructiveTests
        }
        execution_plan = @{
            phases = @(
                "phase_1_scope_auth",
                "phase_2_discovery",
                "phase_3_recon_parallel",
                "phase_4_scanning_parallel",
                "phase_5_specialized_optional",
                "phase_6_correlation",
                "phase_7_reporting"
            )
            next_phase = "phase_2_discovery"
            agents_in_phase = @("Security Recon Analyst", "ReconForge Orchestrator")
            estimated_duration_minutes = 120
        }
        findings_summary = @{
            total_findings = 0
            critical = 0
            high = 0
            medium = 0
            low = 0
            info = 0
            evidence_ndjson_path = "evidence/findings.ndjson"
        }
        agent_progress = @{
            "Security Orchestrator" = @{
                status = "ACTIVE"
                started_at = $now
                findings_count = 0
                last_heartbeat = $now
            }
        }
        contextual_knowledge = @{
            organization = "Assessment Target"
            industry = "unknown"
            compliance_frameworks = $Config.Compliance
            internal_standards = @()
            threat_models = @()
        }
        state_metadata = @{
            created_by = "CLI Launcher"
            last_updated = $now
            version = "1.0"
            locked_for_editing = $false
        }
    }

    return $session | ConvertTo-Json -Depth 10
}

function Confirm-Workflow {
    <#
    .SYNOPSIS
        Display confirmation before starting workflow
    #>
    param($Config, $Session)

    Write-Host "`n" -ForegroundColor Cyan
    Write-Host "╔════════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
    Write-Host "║                  WORKFLOW CONFIRMATION                          ║" -ForegroundColor Cyan
    Write-Host "╚════════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan

    $sessionData = $Session | ConvertFrom-Json

    Write-Host "`n📍 TARGET"
    Write-Host "  URL:            $($Config.TargetUrl)" -ForegroundColor White
    Write-Host "  Environment:    $($Config.Environment)" -ForegroundColor White
    Write-Host "  Type:           $($sessionData.scope.target_type)" -ForegroundColor White

    Write-Host "`n🔐 PERMISSIONS"
    Write-Host "  Auth Type:      $($Config.AuthType)" -ForegroundColor White
    Write-Host "  Destructive:    $($Config.AllowDestructiveTests)" -ForegroundColor $(if ($Config.AllowDestructiveTests) { "Red" } else { "Green" })
    Write-Host "  PII Access:     $($Config.AllowPiiAccess)" -ForegroundColor $(if ($Config.AllowPiiAccess) { "Red" } else { "Green" })

    Write-Host "`n📋 SCOPE"
    Write-Host "  Domains:        $($sessionData.permissions.authorized_domains -join ', ')" -ForegroundColor White
    Write-Host "  Scope:          $($sessionData.scope.scope_description)" -ForegroundColor White
    Write-Host "  Compliance:     $($sessionData.contextual_knowledge.compliance_frameworks -join ', ')" -ForegroundColor White

    Write-Host "`n⏱️  WORKFLOW"
    Write-Host "  Phases:         7 (discovery → scanning → correlation → reporting)" -ForegroundColor White
    Write-Host "  Duration:       ~2 hours (with parallelization)" -ForegroundColor White
    Write-Host "  Max Concurrent: 7 agents (phase 4)" -ForegroundColor White
    Write-Host "  Rate Limit:     60 req/min global, 10 req/min per agent" -ForegroundColor White

    Write-Host "`n🟢 SESSION ID: $($sessionData.session_id)" -ForegroundColor Green

    Write-Host "`n" 
    $confirm = Read-Host "Start workflow? [y/n]" -Default "y"
    
    return $confirm -eq "y"
}

function Start-Workflow {
    <#
    .SYNOPSIS
        Initialize workflow and invoke Security Orchestrator
    #>
    param($Config, $Session)

    $sessionData = $Session | ConvertFrom-Json

    Write-Host "`n✅ WORKFLOW INITIALIZED" -ForegroundColor Green
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Green

    Write-Host "`nSession ID:    $($sessionData.session_id)" -ForegroundColor Cyan
    Write-Host "Target:        $($Config.TargetUrl)" -ForegroundColor Cyan
    Write-Host "Phase 1:       Scope & Authorization (gate-keeper validation)" -ForegroundColor Cyan
    Write-Host "Estimated:     ~2 hours total" -ForegroundColor Cyan

    Write-Host "`n📊 Phase Breakdown:" -ForegroundColor Yellow
    Write-Host "  Phase 1:  Scope & Auth          [Sequential]   ~2 min   🔐 Gate-keeper" -ForegroundColor White
    Write-Host "  Phase 2:  Discovery             [Sequential]   ~10 min  🗺️  Asset mapping" -ForegroundColor White
    Write-Host "  Phase 3:  Recon (4 parallel)    [Parallel]     ~15 min  🚀 Intelligence" -ForegroundColor White
    Write-Host "  Phase 4:  Scanning (7 parallel) [Parallel]     ~30 min  ⚠️  Rate limited" -ForegroundColor White
    Write-Host "  Phase 5:  Specialized (cond)    [Parallel]     ~20 min  🔧 Domain-specific" -ForegroundColor White
    Write-Host "  Phase 6:  Correlation           [Sequential]   ~10 min  🎯 Systemic risks" -ForegroundColor White
    Write-Host "  Phase 7:  Reporting             [Sequential]   ~15 min  📊 Generate reports" -ForegroundColor White

    Write-Host "`n🔗 UNIFIED STATE FILES:" -ForegroundColor Yellow
    Write-Host "  Session:      $SessionFile" -ForegroundColor White
    Write-Host "  Evidence:     $EvidenceFile" -ForegroundColor White
    Write-Host "  Registry:     $RegistryFile" -ForegroundColor White
    Write-Host "  DAG:          $DagFile" -ForegroundColor White
    Write-Host "  Logs:         $LogFile" -ForegroundColor White

    Write-Host "`n→ NEXT STEP: Invoke Security Orchestrator with session.json" -ForegroundColor Cyan
    Write-Host "   The orchestrator will coordinate 34 agents through 7 phases" -ForegroundColor Cyan
    Write-Host "   and generate unified findings in evidence.ndjson" -ForegroundColor Cyan

    # Log workflow start
    Add-Content -Path $LogFile -Value "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] Workflow started: $($sessionData.session_id)"
    Add-Content -Path $LogFile -Value "  Target: $($Config.TargetUrl)"
    Add-Content -Path $LogFile -Value "  Environment: $($Config.Environment)"
    Add-Content -Path $LogFile -Value "  Compliance: $($sessionData.contextual_knowledge.compliance_frameworks -join ', ')"
}

function Display-PhaseGuide {
    <#
    .SYNOPSIS
        Show user guidance for what happens in each phase
    #>
    Write-Host "`n📚 PHASE GUIDE" -ForegroundColor Cyan
    Write-Host ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan

    $guide = @"

🔐 PHASE 1: Scope & Authorization Check (Gate-keeper)
   • Validate target accessibility
   • Lock scope (domains, endpoints, resources)
   • Verify permissions (destructive tests? PII access?)
   • Check compliance constraints
   Status: SEQUENTIAL | Duration: ~2 min

🗺️  PHASE 2: Asset & Surface Discovery
   • Map all API endpoints
   • Discover web pages and forms
   • Enumerate cloud resources
   • Identify technology stack
   Agents: Security Recon Analyst, ReconForge Orchestrator
   Status: SEQUENTIAL | Duration: ~10 min

🚀 PHASE 3: Reconnaissance (4 Parallel Streams)
   • Map input validation boundaries
   • Analyze architecture & trust boundaries
   • Review web application structure
   • Enrich with threat intelligence
   Agents: 4 parallel (Surface Input Mapper, Sec Arch Intel, Web Architect, Intel Hub)
   Status: PARALLEL | Duration: ~15 min

⚠️  PHASE 4: Active Scanning (7 Parallel Streams - RATE LIMITED)
   • API security testing (auth, autho, injection)
   • HTTP-level attacks (headers, CRLF, race conditions)
   • Code analysis (injection, crypto, secrets)
   • Cloud config review (IAM, buckets, encryption)
   • System hardening check (patch gaps, privilege escalation)
   • Network segmentation (firewall, lateral movement)
   • Web application testing (XSS, CSRF, clickjacking)
   Agents: 7 parallel (API, HTTP, Code, Cloud, System, Network, Web)
   Status: PARALLEL | Duration: ~30 min | Rate: 60 req/min global, 10 req/min per agent

🔧 PHASE 5: Specialized Domain Scanning (Conditional)
   • Salesforce Apex/LWC (if Salesforce found)
   • IoT firmware analysis (if IoT found)
   • Wireless protocols (if WiFi/BLE found)
   • AI/ML model security (if models found)
   • Cryptography implementation (if custom crypto found)
   • Voice interface testing (if voice interface found)
   • LLM prompt injection (if LLM found)
   Status: PARALLEL | Duration: ~20 min

🎯 PHASE 6: Cross-Domain Correlation & Risk Aggregation
   • Build vulnerability correlation graph
   • Identify attack chains (e.g., IDOR + missing rate limiting)
   • Find privilege escalation paths
   • Model business impact cascade
   • Validate Zero Trust principles
   • Score systemic risks
   Agents: Security Orchestrator, Threat Modeler, Zero Trust Enforcer (this is THE big phase)
   Status: SEQUENTIAL | Duration: ~10 min

📊 PHASE 7: Validation & Report Generation
   • Validate all findings (confidence scoring)
   • Filter false positives
   • Verify proof-of-concepts
   • Generate reports (Excel, HTML, SARIF, Markdown, JSON)
   • Create business impact scenarios
   Agents: Report Critic, Report Griller, Evidence Coach, Scenario Planner
   Status: SEQUENTIAL | Duration: ~15 min

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Total: ~2 hours (parallelization speeds phases 3-5)
"@

    Write-Host $guide -ForegroundColor White
}

# ============================================================================
# MAIN
# ============================================================================

try {
    Initialize-Hub

    # Collect configuration
    if ($Interactive) {
        $Config = Get-UserInputInteractive
    } else {
        $Config = @{
            TargetUrl = $TargetUrl
            Environment = $Environment
            AuthType = if ($BearerToken) { "bearer_token" } else { "none" }
            BearerToken = $BearerToken
            Scope = $Scope
            Compliance = $ComplianceFrameworks.Split(',') | ForEach-Object { $_.Trim() }
            AllowDestructiveTests = $AllowDestructiveTests
            AllowPiiAccess = $AllowPiiAccess
        }
    }

    # Create session
    $Session = New-SessionJson -Config $Config
    
    # Confirm
    if (-not (Confirm-Workflow -Config $Config -Session $Session)) {
        Write-Host "`n❌ Workflow cancelled" -ForegroundColor Red
        exit 0
    }

    # Save session.json
    $Session | Out-File -FilePath $SessionFile -Encoding UTF8 -Force
    Write-Host "✅ session.json created: $SessionFile" -ForegroundColor Green

    # Initialize evidence file
    Out-File -FilePath $EvidenceFile -Encoding UTF8 -Force
    Write-Host "✅ evidence.ndjson initialized: $EvidenceFile" -ForegroundColor Green

    # Start workflow
    Start-Workflow -Config $Config -Session $Session

    # Display phase guide
    Display-PhaseGuide

    Write-Host "`n→ To view workflow progress:" -ForegroundColor Cyan
    Write-Host "   1. Check session.json for current phase"
    Write-Host "   2. Monitor evidence/findings.ndjson for findings"
    Write-Host "   3. Watch logs/workflow.log for phase transitions" -ForegroundColor Cyan

    Write-Host "`n→ Reports will be saved to: $ReportsPath" -ForegroundColor Cyan

}
catch {
    Write-Host "`n❌ Error: $_" -ForegroundColor Red
    exit 1
}
