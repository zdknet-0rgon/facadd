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

### Why jCodeMunch?

Sub-agentes se petan con JSON EOF al leer ficheros Go completos (miles de líneas). jCodeMunch recupera por byte offset exacto — solo la función necesaria (50-200 líneas), manteniendo cada llamada < 2000 tokens.

### Workflow Obligatorio para Código Go

```
list_repos → index_folder (si falta) → search_symbols → get_symbol_source → get_blast_radius → Edit
```

### Formatos de ID de Símbolos Go

Los IDs siguen el patrón: `{ruta-relativa}::{nombre-símbolo}#{kind}`

| Tipo | Ejemplo |
|------|---------|
| Función | `pkg/jwt/jwt.go::ValidateToken#function` |
| Método | `pkg/jwt/jwt.go::ValidateToken#method` |
| Struct | `internal/server/server.go::Server#struct` |
| Interface | `internal/auth/service.go::Authenticator#interface` |
| Test | `config/config_test.go::TestValidate_Production_RequiresAuthToken#function` |

**Nota**: El `kind` real puede variar. Usa `search_symbols` para descubrir el ID exacto de cualquier símbolo.

### Tools Clave y Configuración Óptima

```yaml
search_symbols:
  repo: "local/brAIngram-1b5c9d6e"  # Obtener de list_repos
  query: "nombreFuncion"
  detail_level: "compact"           # Siempre compact para auditorías
  max_results: 5                    # Limitar para no saturar contexto
  token_budget: 2000                # Hard limit por llamada

get_symbol_source:
  repo: "local/brAIngram-1b5c9d6e"
  symbol_id: "pkg/jwt/jwt.go::ValidateToken#method"
  detail_level: "compact"
  context_lines: 3                  # 3 líneas antes/después es suficiente

get_blast_radius:
  repo: "local/brAIngram-1b5c9d6e"
  symbol_id: "pkg/jwt/jwt.go::ValidateToken#method"
  depth: 1                          # 1 nivel de profundidad para auditorías rápidas

get_context_bundle:
  repo: "local/brAIngram-1b5c9d6e"
  symbol_id: "pkg/jwt/jwt.go::ValidateToken#method"
  max_related: 5                    # Símbolos relacionados relevantes
```

### Reglas de Exploración de Código

1. **NUNCA** usar `Read` para archivos `.go` — siempre jCodeMunch
2. **NUNCA** usar `Grep`/`Bash` (`rg`, `cat`, etc.) para explorar código fuente
3. **SIEMPRE** empezar con `list_repos` para verificar que el repo está indexado
4. **SIEMPRE** usar `detail_level=compact` y `token_budget=2000`
5. **SIEMPRE** verificar que tokens recuperados < 2000 antes de proseguir
6. **SIEMPRE** usar `get_blast_radius` antes de sugerir refactorizaciones

### Template de Prompt de Delegación para Sub-agentes

Cuando delegues una tarea de auditoría Go a un sub-agente, usa este template:

```markdown
SKILL: Load `~/.config/opencode/skills/facadd-auditor/SKILL.md` before starting.

## Contexto
- Proyecto: brAIngram (Go)
- Repo jCodeMunch: local/brAIngram-1b5c9d6e
- Área de auditoría: {auth/jwt/performance/etc}

## Workflow Obligatorio jCodeMunch
1. `list_repos` — confirmar repo indexado
2. `search_symbols` — encontrar símbolos relevantes
   - detail_level=compact, max_results=5, token_budget=2000
3. `get_symbol_source` — inspeccionar implementación
   - symbol_id="{ruta}::{nombre}#{kind}", context_lines=3
4. `get_blast_radius` — evaluar impacto de cambios (depth=1)
5. `get_context_bundle` — entender dependencias (max_related=5)

## Restricciones
- ❌ NO usar Read para archivos .go
- ❌ NO usar Grep/Bash para código fuente
- ❌ NO recuperar >2000 tokens en una sola llamada
- ✅ SIEMPRE citar symbol_id en cada hallazgo

## Entregable
Devolver hallazgos en formato FACADD con evidencia jCodeMunch.
```

### Troubleshooting

| Problema | Causa | Solución |
|----------|-------|----------|
| `repo not found` | Repo no indexado | Ejecutar `index_folder` con `use_ai_summaries=false` |
| `symbol not found` | ID incorrecto | Usar `search_symbols` primero para obtener ID exacto |
| Tokens > 2000 | detail_level too high | Cambiar a `compact`, reducir `context_lines` |
| Salida truncada | JSON muy largo | El output usa formato `#MUNCH/1 enc=ss1`, parsear con cuidado |

---

## TypeScript Support (v1.2)

### Workflow Obligatorio para Código TypeScript

```
list_repos → index_folder (si falta) → search_symbols → get_symbol_source → get_blast_radius → Edit
```

### Formatos de ID de Símbolos TypeScript

Los IDs siguen el patrón: `{ruta-relativa}::{nombre-símbolo}#{kind}`

| Tipo | Ejemplo |
|------|---------|
| Función | `src/core/bdi/belief-state.ts::createEmptyBeliefState#function` |
| Método | `src/engine/cvss.ts::classifyEQ1#method` |
| Clase | `src/engine/executor.ts::ToolRegistry#class` |
| Interface | `src/core/types.ts::BeliefState#type` |
| Constante | `src/core/types.ts::AUTH_LEVEL_ORDER#constant` |
| Enum | `src/core/types.ts::AuthLevelSchema#constant` |
| Test | `src/core/bdi/__tests__/belief-state.test.ts::TestBeliefState#function` |

### Context7 Integration (MANDATORY para TypeScript)

Cada especialista TypeScript DEBE consultar Context7 antes de implementar:

```yaml
# Context7 queries por tipo de auditoría
security_audit:
  - context7_query_docs("/websites/zod_dev_v4", "z.string z.object schema validation security")
  - context7_query_docs("/microsoft/typescript", "TypeScript security patterns input validation")

architecture_audit:
  - context7_query_docs("/microsoft/typescript", "TypeScript module boundaries dependency inversion")
  - context7_query_docs("/websites/zod_dev_v4", "schema composition avoiding circular imports")

infrastructure_audit:
  - context7_query_docs("/vitest-dev/vitest", "vitest coverage thresholds configuration 2025")
  - context7_query_docs("/typescript-eslint/typescript-eslint", "strictTypeChecked configuration")

quality_audit:
  - context7_query_docs("/microsoft/typescript", "TypeScript strict mode noImplicitAny")
  - context7_query_docs("/vitest-dev/vitest", "vitest describe it expect TypeScript test patterns")
```

### TypeScript-Specific Checklist

Además del checklist general, cada especialista TypeScript debe verificar:

- [ ] **Type Safety**: No `any` types in production code
- [ ] **Zod Validation**: All external inputs validated with Zod schemas
- [ ] **Import Extensions**: All imports use `.js` extension (nodenext requirement)
- [ ] **Strict Mode**: tsconfig has `strict: true`
- [ ] **Barrel Exports**: index.ts files export all public API
- [ ] **Test Coverage**: Coverage thresholds configured and enforced
- [ ] **ESLint**: Type-checked rules enabled (recommendedTypeChecked or strictTypeChecked)
- [ ] **Error Handling**: All async operations have try/catch
- [ ] **Null Safety**: No non-null assertions (`!`) in production code

### Template de Prompt de Delegación para Sub-agentes TypeScript

```markdown
SKILL: Load `~/.config/opencode/skills/facadd-auditor/SKILL.md` before starting.

## Contexto
- Proyecto: {project-name} (TypeScript)
- Repo jCodeMunch: {repo-id}
- Área de auditoría: {security/architecture/quality/infrastructure}

## Context7 Obligatorio
ANTES de auditar, consultar:
1. context7_query_docs("/websites/zod_dev_v4", "z.object schema validation best practices")
2. context7_query_docs("/microsoft/typescript", "TypeScript strict mode module boundaries")

## Workflow Obligatorio jCodeMunch
1. `list_repos` — confirmar repo indexado
2. `search_symbols` — encontrar símbolos relevantes
   - detail_level=compact, max_results=5, token_budget=2000
3. `get_symbol_source` — inspeccionar implementación
   - symbol_id="{ruta}::{nombre}#{kind}", context_lines=3
4. `get_blast_radius` — evaluar impacto de cambios (depth=1)
5. `get_context_bundle` — entender dependencias (max_related=5)

## Restricciones
- ❌ NO usar Read para archivos .ts grandes (>200 líneas)
- ❌ NO usar Grep/Bash para código fuente
- ❌ NO recuperar >2000 tokens en una sola llamada
- ✅ SIEMPRE citar symbol_id en cada hallazgo
- ✅ SIEMPRE usar Context7 antes de implementar

## Entregable
Devolver hallazgos en formato FACADD con evidencia jCodeMunch + Context7.
```

### TypeScript Audit Patterns

#### Type Safety Audit
```typescript
// Check for: any types, non-null assertions, type assertions
grep -r ": any\|as any\|<any>\|!." --include="*.ts" src/
```

#### Zod Validation Audit
```typescript
// Check for: bare z.string() without .max(), missing validation
grep -r "z\.string()\b" --include="*.ts" src/ | grep -v ".max("
```

#### Import Hygiene Audit
```typescript
// Check for: missing .js extensions, circular imports
grep -r "from '\.\./" --include="*.ts" src/ | grep -v "\.js'"
```

#### Test Coverage Audit
```typescript
// Run coverage and check thresholds
npm run coverage -- --reporter=text
```

---

## Scoring Rubric

| Score | Description | Action |
|-------|-------------|--------|
| 0-40 | CRITICAL — System broken or insecure | Immediate fix required |
| 41-60 | HIGH — Major gaps, workaround exists | Fix within 1 sprint |
| 61-75 | MEDIUM — Notable issues | Fix within 2 sprints |
| 76-90 | LOW — Minor improvements | Backlog |
| 91-100 | Excellent — Exceeds standards | Document as reference |

## Advanced Audit Methodologies (Research-Based)

### OWASP Secure Code Review Framework

**Phase 1: Preparation** (Mandatory before any audit)
1. Understand application architecture and business requirements
2. Gather threat models and previous security findings
3. Identify critical assets and high-risk functions
4. Review security requirements and documentation
5. Map application boundaries and dependencies
6. Analyze overall security architecture
7. Review security incident history
8. Audit all third-party libraries

**Phase 2: Review Process**
- **Baseline Review**: Full codebase examination
- **Diff-Based Review**: Analyze impact on existing security controls
  - Identify modified files and affected components
  - Assess impact on existing security controls
  - Understand the purpose of changes
  - Prioritize high-risk modifications
  - Verify security at modified trust boundaries
  - Check new integrations
  - Ensure no security regression
  - Apply relevant security patterns

**Phase 3: Evidence Collection**
- Static code analysis reveals implementation weaknesses
- Dynamic analysis (fuzz testing) validates input handling
- Timing-based side-channel evaluation for crypto/performance
- Trace reconstruction from audit logs
- Differential forensic analysis between versions

### Multi-Vector Analysis (Papers-Based)

Inspired by "Security Audit of Intel ICE Driver" and "TraceLLM":

| Vector | Tool/Method | Purpose |
|--------|-------------|---------|
| **Static Analysis** | AST parsing, dependency graph | Find structural vulnerabilities |
| **Dynamic Analysis** | Fuzz testing, runtime checks | Validate input handling |
| **Behavioral Analysis** | Timing side-channels, resource usage | Detect covert channels |
| **Trace Analysis** | Audit log correlation, execution paths | Reconstruct attack scenarios |
| **Differential** | Version comparison, blame attribution | Identify when bugs introduced |

### Audit Trail & Logging (OWASP-Based)

**Immutable Audit Logs**:
```json
{
  "id": "secure-random-token",
  "tenant_id": "tenant-context",
  "user_id": "actor-id",
  "action": "audit_action_name",
  "details": {"component": "pkg/jwt", "finding": "CRIT-01"},
  "timestamp": "2026-05-01T18:00:00Z",
  "ip_address": "source-ip",
  "user_agent": "agent-info"
}
```

**Critical Events to Log**:
- SQL injection attempts (CRITICAL level)
- Auth bypass attempts
- Schema migrations
- Configuration changes
- Token validation failures

### Community Transparency (Reddit-Based)

- Publish audit methodologies openly (like CipherShed)
- Maintain healthy skepticism — verify, don't trust
- Pre-production audits are mandatory, not optional
- Security whitepapers document decisions
- Volumetric auditing: scan everything, verify responses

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
   - OWASP Category: {A01/A05/etc} (if applicable)

### Verifications
- [x] Preparation phase completed
- [x] Existence verified
- [x] Implementation inspected
- [x] Static analysis performed
- [ ] Dynamic analysis (skipped: out of scope)
- [ ] Behavioral analysis (skipped: out of scope)
- [x] Security audit (OWASP-based)
- [x] Test coverage checked
- [x] Audit trail reviewed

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
7. **Preparation Phase**: Mandatory OWASP-style preparation before any audit
8. **Multi-Vector Analysis**: Combine static + dynamic + behavioral analysis
9. **Audit Trail**: All findings logged to immutable audit trail with tenant isolation
10. **Diff-Based Reviews**: For incremental changes, analyze security impact on existing controls
11. **Pre-Production Gate**: No deploy without passing FACADD audit
12. **Community Transparency**: Publish methodologies, maintain skepticism, verify everything
