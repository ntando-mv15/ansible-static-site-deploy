#  Ansible Static Website Deployment

A multi-play Ansible playbook that installs Nginx, deploys a static website, and verifies the deployment, all in one repeatable run.

This project simulates a real DevOps task: your team maintains a static marketing site that needs to be pushed to multiple web servers quickly and consistently, without manual steps.

---

##  Table of Contents

- [Ansible Static Website Deployment](#ansible-static-website-deployment)
  - [Table of Contents](#table-of-contents)
  - [What This Project Does](#what-this-project-does)
  - [Prerequisites](#prerequisites)
  - [Project Structure](#project-structure)
  - [How the Playbook Works](#how-the-playbook-works)
    - [Play 1 — Install \& Configure Nginx](#play-1--install--configure-nginx)
    - [Play 2 — Deploy Static Content](#play-2--deploy-static-content)
    - [Play 3 — Verify Deployment](#play-3--verify-deployment)
  - [Step-by-Step Guide](#step-by-step-guide)
    - [Step 1: Configure the Inventory](#step-1-configure-the-inventory)
    - [Step 2: Run the Playbook](#step-2-run-the-playbook)
    - [Step 3: Verify the Deployment](#step-3-verify-the-deployment)
  - [Key Concepts](#key-concepts)

---

## What This Project Does

| Play | Target | What Happens |
|------|--------|-------------|
| Play 1 | `[web]` hosts | Installs Nginx, starts and enables the service |
| Play 2 | `[web]` hosts | Pushes `index.html` from the controller to `/var/www/html/` |
| Play 3 | `localhost` | Hits each web server with the `uri` module and asserts HTTP 200 |

Each play has a single responsibility: install, deploy, verify. This separation makes the playbook easier to debug and reuse.

---

## Prerequisites

| Requirement | Details |
|-------------|---------|
| Ansible >= 2.12 | Installed on your control machine |
| At least 1 Ubuntu VM | Grouped under `[web]` in `inventory.ini` |
| Passwordless SSH | Your SSH key must work on all web hosts |
| Python on remote hosts | Required by Ansible (pre-installed on Ubuntu) |

---

## Project Structure

```
├── files/
│   └── index.html        # Static site content pushed to web servers by Ansible
├── terraform/
│   ├── main.tf           # AWS resources - EC2 instances, VPC, security groups
│   ├── outputs.tf        # Outputs - web server public IPs
│   ├── providers.tf      # AWS provider and Terraform version config
│   └── variables.tf      # Input variable declarations
├── .gitignore            # Excludes Terraform state files and Ansible inventory
├── inventory.ini         # Ansible inventory - maps IPs to web group
├── README.md             # This file
└── site.yml              # Multi-play playbook - install, deploy, verify
```

> ℹ️ The `files/` directory is local to the **control machine**. Ansible's `copy` module reads from here and pushes the file to each remote host, no internet access needed on the servers.

---

## How the Playbook Works

### Play 1 — Install & Configure Nginx


Installs Nginx via `apt` and ensures it is running and set to start on reboot. `become: true` runs tasks as sudo.

---

### Play 2 — Deploy Static Content

Pushes `files/index.html` from the controller to `/var/www/html/index.html` on every web host. The handler only reloads Nginx if the file actually changed , this is what makes the playbook **idempotent** (safe to run multiple times).

---

### Play 3 — Verify Deployment

Runs from your local machine. Loops through every IP in `[web]` and hits it with an HTTP request. If any server returns something other than 200, the play fails — catching deployment issues automatically.

## Step-by-Step Guide

### Step 1: Configure the Inventory

Open `inventory.ini` and fill in your web server IPs:

```ini
[web]
<ip_of_web1>
<ip_of_web2>

[all:vars]
ansible_user=<ec2-user>
ansible_ssh_private_key_file=<ec2-key-pair-path>
```

> 💡 Change `ansible_user` to match your VM's default user (`ubuntu` for Ubuntu AMIs, `ec2-user` for Amazon Linux).

### Step 2: Run the Playbook

From inside the root folder:

```bash
ansible-playbook -i inventory.ini site.yml
```

You'll see Ansible work through all three plays. A successful run looks like:

```
PLAY RECAP
<web1_ip>  : ok=4  changed=2  unreachable=0  failed=0
<web2_ip>  : ok=4  changed=2  unreachable=0  failed=0
localhost  : ok=2  changed=0  unreachable=0  failed=0
```

`changed=0` on a second run confirms the playbook is idempotent — it only makes changes when something is actually different.

### Step 3: Verify the Deployment

**Option A — Browser:**
```
http://<web_ip>
```

**Option B — curl:**
```bash
curl http://<web_ip>
```

**Option C — Ansible already did it** — Play 3 ran the verification automatically. If the playbook completed with no failures, all servers returned HTTP 200.

---

## Key Concepts

- **Multi-play playbooks** separate concerns — one play per responsibility makes debugging much easier than one giant play
- **Idempotency** means you can run the same playbook 10 times and get the same result, Ansible only changes what needs changing
- **`copy` module** stages files on the controller and pushes them to remote hosts, the servers never need to reach the internet
- **Handlers** are tasks that only run when notified — Nginx only reloads if `index.html` actually changed, not on every run
- **`uri` module** lets Ansible verify HTTP responses from the controller, automated smoke testing built into the playbook

---
