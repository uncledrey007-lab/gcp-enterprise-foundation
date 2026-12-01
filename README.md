# The Enterprise GCP Blueprint: Zero to Production

[![Terraform CI Checks](https://github.com/uncledrey007-lab/gcp-enterprise-foundation/actions/workflows/terraform-check.yml/badge.svg)](https://github.com/uncledrey007-lab/gcp-enterprise-foundation/actions/workflows/terraform-check.yml)

A reference architecture and Terraform Infrastructure-as-Code (IaC) blueprint demonstrating how to build a secure, multi-cluster Google Cloud Landing Zone using **Terraform**, **Shared VPC**, **GKE Fleets**, and **GitOps Policy Controller**.

> Built as a hands-on architectural case study while preparing for the **Google Cloud Professional Cloud Architect (PCA)** certification.

---

## Architecture Overview

```mermaid
flowchart TB
    subgraph Governance["1. Governance & IaC"]
        Git["Git Repository (Single Source of Truth)"]
        TF["Terraform IaC (Layered State)"]
        Git -->|Triggers CI/CD| TF
    end

    subgraph Org["2. GCP Landing Zone"]
        OrgNode["GCP Organization & Cloud Identity"]
        
        subgraph NetFolder["Folder: Common / Networking"]
            HostProj["Host Project: Shared VPC"]
            NAT["Cloud NAT & Firewall Policies"]
            HostProj --- NAT
        end

        subgraph ProdFolder["Folder: Production"]
            FleetHost["GKE Fleet Host Project"]
            SvcProj1["Service Project A (GKE Cluster 1)"]
            SvcProj2["Service Project B (GKE Cluster 2)"]
        end

        OrgNode --> NetFolder
        OrgNode --> ProdFolder
    end

    subgraph GitOps["3. GKE Fleet & GitOps"]
        ConfigSync["Config Sync (Automated Manifest Sync)"]
        PolicyCtrl["Policy Controller (OPA Gatekeeper Guardrails)"]
        FleetHost --- ConfigSync
        FleetHost --- PolicyCtrl
    end

    TF -->|Provisions Hierarchy & VPC| Org
    HostProj -.->|Subnets Attached| SvcProj1
    HostProj -.->|Subnets Attached| SvcProj2
    SvcProj1 -->|Registered Member| FleetHost
    SvcProj2 -->|Registered Member| FleetHost
    Git -->|Enforces State & Policies| GitOps
```

---

## Key Architectural Decisions & Trade-Offs

| Pillar | Design Choice | Why It Matters (Day 100 Thinking) |
| :--- | :--- | :--- |
| **IaC State Isolation** | Layered execution (`0-bootstrap` → `3-gke-fleet-prod`) | Limits blast radius so workload changes cannot accidentally alter org-level IAM or core networking. |
| **Networking** | Shared VPC (Host + Service Projects) | Centralizes firewall rules, Cloud NAT, and IP allocation under a security/network team while giving app teams autonomy in Service Projects. |
| **Cluster Management** | GKE Fleets | Treats multiple GKE clusters as a single logical unit for Workload Identity Federation, service mesh, and centralized governance. |
| **Security Guardrails** | Config Sync + Policy Controller | Enforces "shift-left" compliance (e.g., blocking privileged containers) declaratively via Git rather than manual cluster audits. |

---

## Repository Layout

* **`0-bootstrap/`**: Configures the Terraform remote state GCS bucket and CI/CD service accounts.
* **`1-org-hierarchy/`**: Defines top-level GCP Folders (`Common/Networking` and `Production`) and Organization Policies.
* **`2-networking-shared-vpc/`**: Provisions the Shared VPC Host Project, private subnets with secondary IP ranges for GKE Pods/Services, and Cloud NAT.
* **`3-gke-fleet-prod/`**: Creates GKE Service Projects, attaches them to the Shared VPC, deploys private GKE clusters, and registers them into a GKE Fleet.
* **`gitops-policies/`**: OPA Gatekeeper constraint templates enforced automatically across the Fleet via Policy Controller.

---

## Disclaimer
*This repository is an architectural reference blueprint designed for portfolio and educational demonstration. Replace placeholder Organization IDs, Billing Account IDs, and GCS backend buckets before running `terraform apply`.*
