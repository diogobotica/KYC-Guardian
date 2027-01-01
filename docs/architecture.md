# KYC Guardian: infrastructure architecture, v0 (AZ-700)

Goal of v0: a private environment where Front Door is the only public entry.

Only synthetic data is used.

## Status

| Part | Status |
|---|---|
| State storage (`00-bootstrap`) | Deployed |
| Persistent stack: resource group, Key Vault, storage, registry, logging | Code written, validated locally, not yet planned or applied |
| Session stack: resource group | Code written, not yet applied |
| Session stack: network, firewall, AKS, Front Door | Designed, not yet written |

## 1. Stacks: split by how long things live

```mermaid
flowchart TB
    subgraph boot["00-bootstrap: run once, never destroyed (rg-kyc-tfstate)"]
        state[("stkyctfstate7391<br/>Terraform state")]
    end

    subgraph pers["10-persistent: always up (rg-kyc-persistent)"]
        kv["Key Vault<br/>kv-kyc-7391"]
        st["Storage<br/>stkycdata7391"]
        acr["Container Registry<br/>acrkyc7391"]
        log["Log Analytics<br/>log-kyc"]
        appi["Application Insights<br/>appi-kyc"]
        appi --> log
    end

    subgraph sess["20-session: created and destroyed every session (rg-kyc-session-*)"]
        net["Network, firewall,<br/>Front Door, private AKS"]
    end

    pers -. "persistent.tfstate" .-> state
    sess -. "session.tfstate" .-> state
    net -- "reads by name" --> pers
```

## 2. Network: hub and spoke (session stack, `net-lab` profile)

```mermaid
flowchart TB
    user(("User"))
    internet(("Internet"))
    fd["Front Door + WAF<br/>only public entry"]

    subgraph hub["vnet-kyc-hub 10.0.0.0/16"]
        fw["Azure Firewall Basic<br/>AzureFirewallSubnet 10.0.0.0/26<br/>management subnet 10.0.0.64/26"]
        dnsr["DNS Private Resolver<br/>10.0.1.0/28"]
    end

    subgraph spoke["vnet-kyc-spoke 10.1.0.0/16"]
        subgraph aksnet["snet-aks 10.1.0.0/22 (NSG, route table)"]
            ilb["Internal load balancer"]
            aks["Private AKS<br/>system + user pools"]
            ilb --> aks
        end
        subgraph penet["snet-pe 10.1.4.0/24 (NSG)"]
            pekv["Private endpoint<br/>demo Key Vault"]
            pest["Private endpoint<br/>demo storage"]
        end
    end

    zones["Private DNS zones"]

    user -- "HTTPS" --> fd
    fd -- "private origin" --> ilb
    hub <-- "VNet peering" --> spoke
    aks -- "all outbound, via route table" --> fw
    fw -- "allowed destinations only" --> internet
    aks --> pekv
    aks --> pest
    zones -. "resolve private names" .-> spoke
```

## How to explain it

1. **Inbound:** a user reaches Front Door, where the web application firewall filters requests before they reach the cluster.
2. **Outbound:** the route table sends the cluster's traffic to the firewall, which allows only listed destinations.
3. **Private access:** the cluster reaches Key Vault and storage through private IP addresses, and private DNS makes the usual names resolve to them.
4. **Hub and spoke:** shared security sits in the hub and the workload in the spoke, so more spokes can reuse the same firewall.
5. **Cost:** everything billed by the hour is in the session stack and destroyed after use.

## Design notes and open decisions

- **Address ranges and subnet names are proposals.** Confirm them before writing the network module.
- **Front Door tier.** Reaching an internal load balancer privately needs Private Link, which needs Front Door **Premium**. Standard cannot do it. Premium is $330 a month, billed hourly, so keep those sessions short, or accept a public origin restricted to Front Door on Standard ($35 a month).
- **Private endpoint demo** uses a throwaway Key Vault and storage account, so destroying a session never touches persistent data. The persistent Key Vault, storage and registry are still reachable over their public endpoints, protected by Entra sign-in and roles.
- **Flow logs** (Network Watcher) are part of v0 and are not drawn.
