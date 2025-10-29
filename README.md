# 🚀 Blue-Green Deployment with Docker, Nginx & Node.js

This project demonstrates a **Blue-Green Deployment** setup using **Docker Compose** and **Nginx** as a reverse proxy with automatic failover between two identical Node.js services — `Blue` (active) and `Green` (backup).

The goal is to ensure **zero downtime** during application failures or updates, by automatically routing traffic from the failing environment to the healthy one.

---

## 🧠 Project Overview

### 💡 What You’ll Deploy
You’ll run two identical Node.js app containers:
- **Blue Service** → Active by default (port **8081**)
- **Green Service** → Standby backup (port **8082**)

Nginx listens on **port 8080** and routes all incoming traffic to the active pool.
If Blue fails (returns 5xx or timeout), Nginx automatically retries requests to Green **within the same client request** — so users never see errors.

---

## 🏗️ Architecture Diagram

