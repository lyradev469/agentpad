# 🚀 Setup GitHub & Deployment Workflow

## Quick Start Guide

### 1. Clone & Setup

```bash
# Setup git global config (jika belum)
git config --global user.name "Lyratic"
git config --global user.email "lyrad.dev@gmail.com"

# Clone repository (untuk developer lain)
git clone https://github.com/lyratic/agentpad.git
cd agentpad
```

### 2. Environment Variables

```bash
# Copy template
cp .env.example .env

# Edit .env dengan credentials kamu
nano .env

# Isi dengan:
TEMPO_TESTNET_RPC_URL=https://rpc.moderato.tempo.xyz
PRIVATE_KEY=your_private_key_here
```

### 3. Push to GitHub

```bash
# Buat repository baru di GitHub: https://github.com/new
# Pilih "Empty repository"

# Remote repository (ganti YOUR_USERNAME)
git remote add origin https://github.com/YOUR_USERNAME/agentpad.git

# Push
git branch -M main
git push -u origin main
```

### 4. Setup GitHub Actions (CI/CD)

Buat file `.github/workflows/deploy.yml`:

```yaml
name: Deploy to Tempo Testnet

on:
  push:
    branches: [main]
  workflow_dispatch:

jobs:
  deploy:
    runs-on: ubuntu-latest
    
    steps:
      - uses: actions/checkout@v3
      
      - name: Install Foundry
        uses: foundry-rs/foundry-toolchain@v1
      
      - name: Install dependencies
        run: forge install foundry-rs/forge-std --no-commit
      
      - name: Compile
        run: forge build
      
      - name: Run tests
        run: forge test
      
      - name: Deploy to Tempo Testnet
        env:
          PRIVATE_KEY: ${{ secrets.PRIVATE_KEY }}
          TEMPO_TESTNET_RPC_URL: https://rpc.moderato.tempo.xyz
        run: |
          forge script script/DeployAgentPad.s.sol \
            --rpc-url $TEMPO_TESTNET_RPC_URL \
            --private-key $PRIVATE_KEY \
            --broadcast \
            --verify
```

### 5. Setup GitHub Secrets

Di GitHub Repository:
1. Go to **Settings** → **Secrets and variables** → **Actions**
2. Click **New repository secret**
3. Add secrets:
   - `PRIVATE_KEY` = Your deployment wallet private key
   - `TEMPO_RPC_URL` = https://rpc.moderato.tempo.xyz

⚠️ **JANGAN** commit private key ke git! Gunakan Secrets only.

### 6. Deploy Frontend ke Vercel

```bash
# Install Vercel CLI
npm i -g vercel

# Deploy
cd agentpad-frontend
vercel --prod

# Atau connect di https://vercel.com/new
```

### 7. Branching Strategy

```bash
# Feature branch
git checkout -b feature/new-feature
git push -u origin feature/new-feature

# Pull Request workflow di GitHub:
# 1. Buat PR dari feature ke main
# 2. Code review
# 3. Merge
# 4. Auto deploy ke testnet (jika CI/CD setup)

# Hotfix
git checkout -b hotfix/urgent-fix
git push -u origin hotfix/urgent-fix
```

### 8. Security Checklist ✅

- [x] `.gitignore` sudah exclude `.env` dan secrets
- [x] Private key disimpan di GitHub Secrets, bukan di code
- [x] Branch protection rules di GitHub (require PR review)
- [ ] Enable 2FA untuk akun GitHub
- [ ] Setup CODEOWNERS untuk auto-review
- [ ] Enable Dependabot untuk security updates

### 9. Team Collaboration

```bash
# Sync dengan remote
git fetch origin
git pull origin main

# Resolve conflicts
git add .
git commit -m "Resolve merge conflicts"
git push origin main

# Rebase vs Merge
# - Rebase untuk history bersih
git rebase origin/main
# - Merge untuk preserve context
git merge origin/main
```

### 10. Release & Versioning

```bash
# Semantic versioning
git tag -a v1.0.0 -m "Initial release on Tempo"
git push origin v1.0.0

# GitHub Releases
# Go to: https://github.com/YOUR_USERNAME/agentpad/releases
# Click "Create a new release"
# Tag: v1.0.0
# Title: AgentPad v1.0.0 - LIVE on Tempo
```

---

## 📋 Common Commands

```bash
# View status
git status
git log --oneline -10

# Stash changes
git stash
git stash pop

# Undo changes
git checkout -- file.txt
git reset --hard HEAD

# Create PR via CLI
gh pr create --title "Feature X" --body "This does Y" --base main

# Check diff
git diff HEAD
git diff main..feature-branch
```

---

## 🛠️ Troubleshooting

### "Failed to push"
```bash
# Fetch latest changes
git pull origin main --rebase
# Fix conflicts if any
git push origin main
```

### "Secrets not found"
- Pastikan nama secret benar di GitHub Actions
- Verify: Settings → Secrets → Actions

### "Deployment failed"
- Check GitHub Actions logs
- Verify RPC URL dan wallet balance
- Run locally first: `forge script ...`

---

## 📚 Resources

- [Tempo Docs](https://docs.tempo.xyz)
- [GitHub Docs](https://docs.github.com)
- [Foundry Book](https://book.getfoundry.sh)
- [Vercel Docs](https://vercel.com/docs)

---

**Happy Building! 🚀🌙**

Built with ❤️ by Lyratic for Tempo
