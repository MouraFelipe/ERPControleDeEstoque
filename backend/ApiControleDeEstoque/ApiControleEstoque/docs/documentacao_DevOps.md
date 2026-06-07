# 🚀 Estratégia e Arquitetura DevOps - ApiControleEstoque

## 1. 📋 Resumo Executivo
Este documento detalha a estratégia de **Cultura DevOps e SRE (Site Reliability Engineering)** projetada para a **ApiControleEstoque**. O objetivo destas implementações é garantir **alta disponibilidade, resiliência, segurança e agilidade** na entrega de novas features, elevando o projeto a um padrão de mercado "Enterprise-ready".

---

## 2. 🏗️ Arquitetura do Pipeline CI/CD

O fluxo de integração e entrega contínua foi desenhado para garantir que nenhum código quebrado chegue a produção.

![Fluxo DevOps Automatizado](assets/devops_pipeline.png)

> [!TIP]
> **Cultura Shift-Left:** Nossa estratégia foca em encontrar erros o mais cedo possível no ciclo de desenvolvimento, economizando tempo e recursos.

### 2.1. 🛠️ Integração Contínua (CI) e Code Quality
- **Standardization:** Aplicação de `dotnet format` via EditorConfig para garantir a padronização universal do código.
- **Automated Testing:** Execução de testes unitários e de integração (`dotnet test`) como requisito obrigatório.
- **Security Scanning (SAST):** Integração com **SonarCloud** e **CodeQL** para varredura de vulnerabilidades (ex: SQL Injection, XSS).

### 2.2. 📦 Entrega Contínua (CD) e Conteinerização
- **Docker Multi-stage:** Imagens ultra-otimizadas separando o SDK de compilação do Runtime de execução.
- **Environment Parity:** Uso de **Docker Compose** para orquestrar o ambiente local (API + SQL Server), eliminando o clássico *"funciona na minha máquina"*.
- **Database Lifecycle:** Integração de versionamento de banco de dados (FluentMigrator) ao pipeline de CD.

---

## 3. 🔍 Observabilidade e Telemetria
Para garantir a confiabilidade da aplicação e resposta rápida a incidentes:

*   **Health Checks:** Endpoints nativos (`/health`) para validar a saúde da API e latência do SQL Server.
*   **Structured Logging:** Uso do **Serilog** com output em JSON para análise em stacks de observabilidade (Elastic, Datadog).
*   **Exception Tracking:** Centralização de falhas graves para evitar *silent failures*.

---

## 4. 🛡️ Segurança (DevSecOps)
- **Dependency Scanning:** Bloqueio de builds com bibliotecas vulneráveis via `dotnet list package --vulnerable`.
- **Secrets Management:** Uso de **GitHub Secrets** ou **Azure Key Vault** para injeção de variáveis sensíveis.

---

## 5. 💰 Valor de Negócio e Impacto (ROI)
| Benefício | Descrição |
| :--- | :--- |
| **Time-to-Market** | Deploy reduzido de horas para minutos. |
| **Confiabilidade** | Redução de até 80% nos bugs em produção. |
| **Escalabilidade** | Arquitetura agnóstica pronta para Cloud e Kubernetes. |
