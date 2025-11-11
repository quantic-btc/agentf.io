# Agent F – Open Self-Controlled Agent
**Local integration of Mistral LLM, IOTA Blockchain, and CI/CD (Jenkins/GitLab) for secure development workflows.**

## 📌 Description
Agent F is an open-source agent that automates:
- Code analysis and issue management via **Mistral LLM** (Ollama).
- Transaction signing and traceability via **IOTA + Sphincs** (quantum-resistant).
- CI/CD pipelines via **Jenkins** and **GitLab**.
- Everything runs locally on **Ubuntu 24.04 + AMD GPU (ROCm)**, with secure access at `https://localhost:12358`.

## 🛠 Prerequisites
- **Hardware**: Mini-PC (e.g., Geekom A8 Max), AMD GPU, Ledger Flex.
- **Software**: Docker, Python 3.10+, Git, ROCm (for AMD GPU).
- **Blockchain**: IOTA account (mainnet) + Ledger Live for token management.

## 🚀 Installation
1. **Clone the repository**:
   ```bash
   git clone https://gitlab.com/your-username/agentf.git
   cd agentf
