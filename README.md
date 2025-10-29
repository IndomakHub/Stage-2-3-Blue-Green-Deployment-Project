#  Blue-Green Deployment with Docker, Nginx & Node.js

This project demonstrates a **Blue-Green Deployment** setup using **Docker Compose** and **Nginx** as a reverse proxy with automatic failover between two identical Node.js services — `Blue` (active) and `Green` (backup).

The goal is to ensure **zero downtime** during application failures or updates, by automatically routing traffic from the failing environment to the healthy one.

---

##  Project Overview

###  What You’ll Deploy
You’ll run two identical Node.js app containers:
- **Blue Service** → Active by default (port **8081**)
- **Green Service** → Standby backup (port **8082**)

Nginx listens on **port 8080** and routes all incoming traffic to the active pool.
If Blue fails (returns 5xx or timeout), Nginx automatically retries requests to Green **within the same client request** — so users never see errors.

---

##  Architecture Diagram

Client → Nginx (8080)
├──> Blue (8081)
└──> Green (8082)


Failover happens automatically when Blue is unhealthy.

---

## ⚙️ Features

✅ Blue/Green routing via Nginx  
✅ Automatic failover on 5xx or timeout  
✅ Health checks (`/healthz`)  
✅ Chaos simulation (`/chaos/start`, `/chaos/stop`)  
✅ CI/CD verification with GitHub Actions  
✅ Parameterized environment via `.env`  

---

##  Project Structure

├── docker-compose.yml
├── nginx.conf.template
├── verify.sh
├── .env
└── .github/
└── workflows/
└── deploy.yml


---

##  Environment Variables (`.env`)

Create a `.env` file in the project root:

```env
BLUE_IMAGE=yimikaade/wonderful:devops-stage-two
GREEN_IMAGE=yimikaade/wonderful:devops-stage-two
ACTIVE_POOL=blue
RELEASE_ID_BLUE=v1.0
RELEASE_ID_GREEN=v2.0
PORT=3000


Docker Setup
1️ Start all services
docker-compose up -d

2️ Check running containers
docker ps


Expected:

app_blue  →  0.0.0.0:8081->3000/tcp
app_green →  0.0.0.0:8082->3000/tcp
nginx     →  0.0.0.0:8080->80/tcp

3️ Test in browser or curl
curl -i http://localhost:8080/version


Response should contain:

X-App-Pool: blue
X-Release-Id: v1.0

 Simulate Failover (Chaos Test)

Trigger downtime on Blue:

curl -X POST http://localhost:8081/chaos/start?mode=error


Then:

curl -i http://localhost:8080/version


Expected response should now include:

X-App-Pool: green
X-Release-Id: v2.0


Stop chaos:

curl -X POST http://localhost:8081/chaos/stop

 Verification Script

Run automated verification locally:

chmod +x verify.sh
./verify.sh


 It checks:

Blue active initially

Chaos triggered on Blue

Green automatically becomes active

All requests remain 200 OK

 GitHub Actions CI/CD

This project includes a GitHub Actions workflow (.github/workflows/ci.yml) that:

Spins up the Blue/Green stack with Docker Compose

Runs verify.sh automatically to validate deployment behavior

Example workflow:
name: Verify Blue-Green Deployment

on:
  push:
    branches: [ main ]

jobs:
  verify:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout repo
        uses: actions/checkout@v4

      - name: Set up Docker Compose
        run: |
          docker-compose up -d
          sleep 15

      - name: Run verification
        run: |
          chmod +x verify.sh
          ./verify.sh

      - name: Stop containers
        if: always()
        run: docker-compose down

 Troubleshooting
Issue	Possible Fix
curl: (7) Failed to connect	Ensure Nginx container is running (docker ps)
Nginx error events directive not allowed here	Ensure events {} is outside the http block in nginx.conf.template
The "PORT" variable is not set	Add PORT=3000 to .env
Containers fail to start	Remove old stack: docker-compose down -v then docker-compose up -d
 Author

Inemesit Akpanudo (Indomak)
DevOps Engineer | Cloud Computing Enthusiast

 Email: indomakhub@gmail.com

 GitHub: @IndomakHub

 Conclusion

This project demonstrates a resilient, zero-downtime Blue/Green deployment using only Docker and Nginx — no Kubernetes or complex tools required.
It’s simple, elegant, and production-ready with automatic CI verification.
