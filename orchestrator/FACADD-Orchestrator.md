# FACADD Orchestrator — Trident Audit Workflow

## Overview

The FACADD Orchestrator is the central coordinator for forensic architecture code audits within the Trident stack. It manages the lifecycle of an audit from scope definition through remediation tracking.

**Responsibility**: Route findings to the correct Trident pipeline (FDD / SHDD / SDD) based on audit type and severity.

---

## Trigger Conditions

The Orchestrator activates when any of these events occur:

1. **Post-Architecture Change** — After merging major refactors or new subsystems
2. **Pre-Deploy Gate** — Before promoting to production
3. **Security Incident** — After any security-related event or vulnerability disclosure
4. **Quarterly Debt Review** — Scheduled technical debt assessment
5. **Onboarding** — New team member needs codebase orientation
6. **Manual Trigger** — Human requests deep audit of specific component

---

## Workflow Phases

### Phase 1: Scope Definition

**Actor**: Orchestrator (Coordinator Agent)

1. **Load Context**
   - Query Engram for previous audits: `audit/{area}`
   - Identify CRITICAL / HIGH findings still open
   - Load project architecture docs and conventions

2. **Define Atomic Scopes**
   - Break audit into chunks <2000 tokens each
   - Each chunk targets 1-2 files OR 1 subsystem
   - Avoid overlapping scopes between specialists

3. **Select Specialists**
   - Type A (Security) → Auth, secrets, injection, permissions
   - Type B (Architecture) → Schema, API contracts, dependencies
   - Type C (Infrastructure) → Docker, env vars, pipelines
   - Type D (Code Quality) → Tests, dead code, types, docs

**Output**: `audit-plan.md` with scope assignments

---

### Phase 2: Parallel Forensics

**Actor**: Specialist Agents (3-4 launched simultaneously)

Each specialist receives:
- Assigned scope (specific files/subsystem)
- Previous findings as context
- jCodeMunch instructions (MANDATORY for .go files)
- Checklist of verification points

**Code Exploration Rules**:
```
1. NEVER use Read for .go files
2. NEVER use Grep/Bash for source exploration
3. ALWAYS use jCodeMunch:
   - search_symbols with detail_level=compact, token_budget=2000
   - get_symbol with context_lines=3
   - get_blast_radius before refactoring
4. Max 2000 tokens retrieved per call
```

**Specialist Checklist**:
- [ ] Existence — Does the component exist?
- [ ] Implementation — Is it implemented or stubbed?
- [ ] Security — Known vulnerabilities?
- [ ] Tests — Coverage exists?
- [ ] Documentation — Behavior documented?
- [ ] Dependencies — What depends on this? What does it depend on?
- [ ] Impact — What breaks if this changes?
- [ ] Compliance — Follows project conventions?

**Output**: Individual `audit-report-{type}.md` per specialist

---

### Phase 3: Synthesis & Scoring

**Actor**: Orchestrator (Coordinator Agent)

1. **Collect Findings**
   - Gather all specialist reports
   - Deduplicate overlapping findings

2. **Score Each Finding**
   | Score | Severity | Action |
   |-------|----------|--------|
   | 0-40 | CRITICAL | Immediate fix required |
   | 41-60 | HIGH | Fix within 1 sprint |
   | 61-75 | MEDIUM | Fix within 2 sprints |
   | 76-90 | LOW | Backlog |
   | 91-100 | Excellent | Document as reference |

3. **Trend Analysis**
   - Compare with previous audits (same `audit/{area}` prefix)
   - Flag regressions (previously fixed, now reappearing)
   - Track improvement velocity

4. **Generate Remediation Tasks**
   - Each finding becomes a concrete task
   - Tasks include: file path, symbol, specific fix, priority

**Output**: `audit-synthesis.md` with scored findings and remediation plan

---

### Phase 4: Roadmap Integration

**Actor**: Trident Orchestrator

Route each finding to the appropriate pipeline:

| Finding Type | Target Pipeline | Track Type |
|--------------|-----------------|------------|
| Security (Type A) | SHDD Orchestrator | `security-hardening` |
| Architecture (Type B) | SDD Orchestrator | `architecture-refactor` |
| Infrastructure (Type C) | SDD Orchestrator | `infrastructure-fix` |
| Code Quality (Type D) | FDD Orchestrator | `quality-improvement` |

**Persistence**:
- Save audit to Engram: `audit/{area}/{YYYY-MM-DD}`
- Type: `audit`
- Cross-reference: Link to `sdd/{change}` or `fdd/{feature}` when fixes are implemented

---

## Specialist Output Format

Each specialist must return findings in this structure:

```markdown
## Audit: {Component}
### Score: {X}/100

### Findings
1. **[SEVERITY]** {Finding}
   - Location: {file}::{symbol}
   - Evidence: {code snippet or jCodeMunch reference}
   - Impact: {what breaks}
   - Fix: {specific remediation}

### Verifications
- [x] Existence verified
- [x] Implementation inspected
- [ ] Security audit (skipped: out of scope)
- [x] Test coverage checked

### Recommendations
1. Priority P0: {critical fix}
2. Priority P1: {high fix}
```

---

## Orchestrator Rules

1. **Atomic Scope**: Each specialist audits 1-2 files or 1 subsystem max
2. **Parallel Execution**: Launch 3-4 specialists simultaneously
3. **No File Reading**: jCodeMunch ONLY for code exploration
4. **Evidence Required**: Every finding must reference a symbol_id or file_path
5. **Trend Analysis**: Compare with previous audits (same topic_key prefix)
6. **Actionable Output**: Every finding must have a specific remediation
7. **No Direct Fixes**: Orchestrator routes fixes to Trident pipelines, never implements directly

---

## Integration Points

### Engram Queries
- Read: `audit/{area}` — previous audit results
- Write: `audit/{area}/{YYYY-MM-DD}` — current audit
- Cross-ref: `sdd/{change}` or `fdd/{feature}` — implemented fixes

### jCodeMunch Commands
- `search_symbols` — find relevant code
- `get_symbol` — inspect implementation
- `get_blast_radius` — assess impact
- `get_context_bundle` — understand dependencies

### Trident Pipelines
- FDD Orchestrator — feature-driven fixes
- SHDD Orchestrator — security hardening
- SDD Orchestrator — architecture refactoring

---

## Setup & Execution

```bash
# From repo root
cd ~/Projectos/facadd

# Phase 1: Define scope (Orchestrator)
# → Produces audit-plan.md

# Phase 2: Launch specialists in parallel
# → Each produces audit-report-{type}.md

# Phase 3: Synthesize (Orchestrator)
# → Produces audit-synthesis.md

# Phase 4: Route to Trident
# → Creates tracks in appropriate orchestrators
```

---

## License

Privado — zdknet-0rgon.
