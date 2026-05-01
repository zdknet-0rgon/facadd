# FACADD — Forensic Architecture Code Auditing Driven Development

## Purpose

FACADD is the forensic auditing layer of the Trident stack. It performs recursive, point-by-point audits using specialist agents, where each finding feeds directly into the development roadmap.

**Core principle**: Deep inspection beats shallow scanning. Every critical point is audited recursively until the root cause is identified at the code level.

## When to Use

- After any major architecture change
- Before production deployments
- When security incidents occur
- During quarterly technical debt reviews
- When onboarding to unfamiliar codebases

## Audit Types

### Type A: Security Forensics (Security Engineer)
- Auth/JWT implementation
- Secret management
- CORS/middleware gaps
- Injection vulnerabilities
- Permission models

### Type B: Architecture Forensics (Backend Architect)
- Database schema integrity
- API contract consistency
- Dependency graph health
- Performance bottlenecks
- Design pattern compliance

### Type C: Infrastructure Forensics (DevOps Automator)
- Docker/container configuration
- Environment variable management
- Secret rotation
- Network topology
- Deployment pipeline security

### Type D: Code Quality Forensics (Code Reviewer)
- Test coverage gaps
- Dead code detection
- Error handling completeness
- Documentation accuracy
- Type safety

## Workflow

### Phase 1: Scope Definition (Orchestrator)
1. Load previous audit results from Engram (topic_key: `audit/{area}`)
2. Identify CRITICAL and HIGH findings not yet addressed
3. Define atomic audit scope (<2000 tokens per specialist)
4. Select appropriate specialist agent type

### Phase 2: Parallel Forensics (Specialists)
1. Launch 3-4 specialist agents simultaneously
2. Each agent receives:
   - Specific audit scope (1-2 files or 1 subsystem)
   - Previous findings as context
   - jCodeMunch instructions for code exploration
   - Checklist of points to verify
3. Agents use jCodeMunch tools (NEVER Read full files):
   - `search_symbols` → find relevant code
   - `get_symbol` → inspect implementation
   - `get_blast_radius` → assess impact
   - `get_context_bundle` → understand dependencies

### Phase 3: Synthesis (Orchestrator)
1. Collect findings from all specialists
2. Score each finding: CRITICAL / HIGH / MEDIUM / LOW
3. Cross-reference with previous audits for trend analysis
4. Generate actionable remediation tasks

### Phase 4: Roadmap Integration
1. Convert findings into FDD/SHDD tasks
2. Save to Engram with topic_key: `audit/{area}/{date}`
3. Update project backlog with prioritized fixes

## Checklist Template

Each specialist must verify:

- [ ] **Existence**: Does the component actually exist?
- [ ] **Implementation**: Is it implemented or just stubbed?
- [ ] **Security**: Are there known vulnerabilities?
- [ ] **Tests**: Is there test coverage?
- [ ] **Documentation**: Is behavior documented?
- [ ] **Dependencies**: What depends on this? What does it depend on?
- [ ] **Impact**: What breaks if this changes?
- [ ] **Compliance**: Does it follow project conventions?

## jCodeMunch Integration

**MANDATORY**: All FACADD specialists MUST use jCodeMunch for code exploration.

```markdown
## Code Exploration Rules
1. NEVER use Read for .go files
2. NEVER use Grep/Bash for source exploration
3. ALWAYS use jCodeMunch:
   - search_symbols with detail_level=compact, token_budget=2000
   - get_symbol with context_lines=3
   - get_blast_radius before refactoring
4. Max 2000 tokens retrieved per call
```

## Scoring Rubric

| Score | Description | Action |
|-------|-------------|--------|
| 0-40 | CRITICAL — System broken or insecure | Immediate fix required |
| 41-60 | HIGH — Major gaps, workaround exists | Fix within 1 sprint |
| 61-75 | MEDIUM — Notable issues | Fix within 2 sprints |
| 76-90 | LOW — Minor improvements | Backlog |
| 91-100 | Excellent — Exceeds standards | Document as reference |

## Output Format

Each specialist returns:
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

## Integration with Trident Orchestrator

FACADD feeds into:
- **FDD Orchestrator**: Feature fixes from audit findings
- **SHDD Orchestrator**: Security hardening tasks
- **SDD Orchestrator**: Architecture refactoring tasks

The Trident Orchestrator coordinates which findings go to which pipeline based on severity and type.

## Engram Persistence

Save all audits with:
- topic_key: `audit/{area}/{YYYY-MM-DD}`
- type: `audit`
- Cross-reference: Link to `sdd/{change}` or `fdd/{feature}` when fixes are implemented

## Rules

1. **Atomic Scope**: Each specialist audits 1-2 files or 1 subsystem max
2. **Parallel Execution**: Launch 3-4 specialists simultaneously
3. **No File Reading**: jCodeMunch ONLY for code exploration
4. **Evidence Required**: Every finding must reference a symbol_id or file_path
5. **Trend Analysis**: Compare with previous audits (same topic_key prefix)
6. **Actionable Output**: Every finding must have a specific remediation
