# Agentic AWS Deployment Pipeline with Hook-Based Safety Guardrails

A production-grade agentic DevOps pipeline built with Claude Code, Terraform, Model Context Protocol (MCP), and deterministic shell-hook guardrails to automate AWS static hosting (S3 + CloudFront) without exposing cloud infrastructure to unreviewed or destructive AI actions.

---

## Problem Statement

Giving AI coding assistants direct access to infrastructure-as-code and cloud credentials introduces serious operational risk: an ambiguous prompt or hallucinated command can run `terraform destroy`, modify IAM policies, or leak secrets. Relying solely on prompt instructions is not sufficient for production engineering.

**Goal:** Build an automated AWS provisioning and deployment pipeline where an AI agent can scaffold, validate, plan, audit, and deploy real cloud infrastructure while deterministic safety hooks and scoped sub-agents enforce strict least-privilege boundaries at runtime.

---

## Architecture Overview

> **Execution Flow:** `Environment & CLAUDE.md` -> `Scoped Skills` -> `Isolated SubAgents` -> `Live MCP Terraform Schemas` -> `Deterministic Safety Hooks` -> `AWS (S3 + CloudFront)`

### 1. Persistent Project Context (`CLAUDE.md`)
Defines repository conventions, naming standards, AWS region rules, and mandatory verification steps so every session starts with deterministic architectural context.

### 2. Minimal-Permission Skills
| Skill | Purpose | Permission Scope |
|---|---|---|
| `/scaffold-terraform` | Generates modular Terraform configuration from a target specification | Write local `.tf` files only |
| `/tf-plan` | Runs `terraform init`, `validate`, and `plan`, scanning output for resource destructions | Read-only + local plan file |
| `/tf-apply` | Applies a verified, saved Terraform plan to provision AWS infrastructure | Restricted to approved plan execution |
| `/deploy` | Syncs build artifacts to S3, invalidates CloudFront cache, and outputs the live endpoint | Scoped S3 sync + CloudFront invalidation |

### 3. Isolated SubAgents
| SubAgent | Access Mode | Responsibility |
|---|---|---|
| `security-auditor` | Read-only | Audits Terraform code for public bucket exposure, missing encryption, and overly broad IAM |
| `tf-writer` | Read-write (`.tf` only) | Generates HCL using live AWS provider schemas queried via Model Context Protocol (MCP) |
| `cost-optimizer` | Read-only | Identifies oversized resources, missing lifecycle rules, and unnecessary data transfer costs |

---

## Security & Reliability Decisions

* **Deterministic Three-Hook Guardrail System:**
  * **SAY Hook (Pre-Prompt Inspection):** Intercepts and blocks destructive user intents before the model processes the request.
  * **DO Hook (Pre-Tool Execution Gate):** Inspects shell and tool invocations before execution, blocking dangerous flags (`destroy`, `--auto-approve` on unverified plans, `rm -rf`, credential exports).
  * **LOG Hook (Immutable Audit Trail):** Appends a timestamped audit record to `deploy.log` on every `terraform apply` for post-deployment traceability.
* **Infrastructure Security Defaults:** Provisions private Amazon S3 origin buckets with Origin Access Control (OAC), server-side encryption (`SSE-AES256`), versioning enabled, and HTTPS-only CloudFront distribution.
* **Architectural Least Privilege:** Safety is enforced structurally through isolated tool permissions and shell hooks rather than trusting the LLM to follow natural-language warnings.

---

## How to Run & Verify

### Prerequisites
* Terraform `>= 1.6`
* AWS CLI configured with scoped IAM credentials
* Claude Code CLI with MCP server enabled

### Execution Workflow
1. **Initialize and scaffold infrastructure:** Run `/scaffold-terraform` inside Claude Code to generate the S3 and CloudFront Terraform configuration.
2. **Audit security and cost:** Invoke the `security-auditor` and `cost-optimizer` SubAgents to verify encryption, OAC policies, and resource sizing.
3. **Generate and inspect execution plan:** Run `/tf-plan` to validate syntax and confirm zero unintended resource replacements or destructions.
4. **Provision and deploy:** Run `/tf-apply` followed by `/deploy` to provision AWS resources, upload build artifacts, and verify the live CloudFront URL.
5. **Verify audit log:** Inspect `deploy.log` to confirm every state-changing action was recorded with a timestamp.
