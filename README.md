# FACADD — Forensic Architecture Code Auditing Driven Development

## ¿Qué es FACADD?

FACADD es un framework de auditoría forense de código que opera sobre la arquitectura de un proyecto, no solo sobre su superficie. Cada componente del sistema tiene asociada una **skill de auditoría** que verifica patrones, anti-patrones, reglas de coupling y cohesión, y documenta hallazgos con trazabilidad completa.

## Arquitectura de Skills por Componente

```
skills/
├── facadd-auditor/          # Skill principal de auditoría forense
│   └── SKILL.md             # Motor de análisis y reglas
├── {component}-auditor/     # Una skill por cada componente crítico
│   └── SKILL.md             # Reglas específicas del dominio
└── _shared/                 # Convenciones y contratos globales
    └── conventions.md
```

Cada skill contiene:
- **Reglas de arquitectura**: qué patrones DEBEN y qué anti-patrones NO DEBEN existir.
- **Métricas de coupling**: límites máximos de dependencias entrantes/salientes.
- **Checks de cohesión**: criterios para determinar si un módulo es una unidad lógica.
- **Formato de hallazgos**: template estructurado para reportar problemas.

## Workflow de Auditoría

1. **Trigger**: El auditor (humano o agente) identifica un componente sospechoso.
2. **Skill Lookup**: Se carga la skill específica del componente.
3. **Análisis Forense**: La skill ejecuta su batería de reglas contra el código.
4. **Hallazgo**: Si hay violación, se genera un reporte con:
   - Severidad (CRITICAL / WARNING / INFO)
   - Línea exacta o rango
   - Regla violada
   - Recomendación de refactor
   - Referencia arquitectónica
5. **Trident Orchestrator**: El hallazgo se registra como un track de Conductor para planificación y ejecución del fix.

## Integración con Trident Orchestrator

FACADD no opera en el vacío. Los hallazgos de auditoría se alimentan al **Trident Orchestrator** como tracks de tipo `audit-fix`, permitiendo:
- Priorización basada en severidad × impacto
- Batch de fixes relacionados
- Verificación post-fix con re-auditoría automática

## Estado del Repo

Este repositorio usa **git-crypt** para proteger skills que contienen reglas sensibles o configuraciones de auditoría internas.

- `.gitattributes` define los filtros de encriptación.
- `secrets/` está encriptado.
- Algunas skills críticas pueden estar encriptadas según configuración.

## Setup Local (requerido una vez)

```bash
# 1. Instalar git-crypt
brew install git-crypt   # macOS
# sudo apt-get install git-crypt  # Linux

# 2. Inicializar encriptación
cd ~/Projectos/facadd
git-crypt init

# 3. Agregar la skill principal (si no está)
cp ~/.config/opencode/skills/facadd-auditor/SKILL.md skills/facadd-auditor/SKILL.md

# 4. Commit y push
git add .
git commit -m "feat: FACADD v1.0 - forensic architecture code auditing framework"
git branch -M main
git push -u origin main
```

## Licencia

Privado — zdknet-0rgon.
