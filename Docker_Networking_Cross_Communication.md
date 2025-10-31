# Docker Networking — Cross-Network Communication

When you create a network in Docker (like `network1` and `network2`):

```bash
docker network create network1
docker network create network2
```

and then attach containers to them:

```bash
docker run -d --name containerA --network network1 nginx
docker run -d --name containerB --network network2 nginx
```

➡️ **By default, they cannot talk to each other** — even though they’re on the same host.

Why?  
Because Docker uses **separate Linux bridges** for each network (`br-<id>`).  
Each bridge acts like a virtual switch with its own subnet (e.g., `172.18.0.0/16` vs `172.19.0.0/16`).  
No routing exists between them — Docker’s internal firewall (iptables) isolates traffic between those subnets.

---

## 🧠 Can Containers in Different Networks Communicate?

Yes ✅ — but **only if you explicitly allow it**.  
There are a few ways, depending on your use case:

---

### **1️⃣ Connect One Container to Multiple Networks**

Attach a container to multiple Docker networks so it acts as a “bridge” between them.

```bash
docker network create network1
docker network create network2

docker run -d --name containerA --network network1 nginx
docker run -d --name containerB --network network2 nginx

# Attach containerA to network2 as well
docker network connect network2 containerA
```

Now:
- `containerA` is in both `network1` and `network2`
- It has **two IP addresses**
- It can communicate with containers in both networks
- `containerB` (in network2) can reach `containerA`

✅ **Use case:** Shared services (monitoring, proxies, etc.)

---

### **2️⃣ Expose Ports to the Host**

If you publish a port using `-p`, any container (on any network) can reach it via the host’s IP or `localhost`.

```bash
docker run -d --name api --network network1 -p 8080:8080 my-api
```

Now a container in `network2` can talk to it:
```bash
curl http://host.docker.internal:8080
```

✅ **Use case:** Frontend → Backend communication  
⚠️ **Downside:** Goes through host network stack → less efficient.

---

### **3️⃣ Enable Routing Between Networks (Advanced)**

Manually route subnets between Docker bridges using Linux tools.

```bash
sudo sysctl -w net.ipv4.ip_forward=1
sudo ip route add 172.19.0.0/16 via 172.18.0.1
```

✅ **Use case:** Complex setups  
⚠️ **Downside:** Breaks isolation and harder to maintain.

---

### **4️⃣ Use a Reverse Proxy (Recommended in Microservices)**

Add a shared reverse proxy (e.g., Nginx, Traefik, Envoy) connected to both networks.

- `api` (network1)
- `web` (network2)
- `proxy` (attached to both networks)

`proxy` forwards requests from `web` → `api`.

✅ **Use case:** Controlled communication between isolated services.

---

## 🧾 Summary

| Method | How It Works | Best For | Isolation Level |
|--------|---------------|-----------|----------------|
| Attach to both networks | Container joins multiple networks | Shared services | 🔸 Medium |
| Expose port via host | Host routes traffic | Frontend ↔ backend | 🔸 Low |
| Manual routing | OS-level route between subnets | Complex setups | 🔸 Low |
| Reverse proxy | Dedicated router container | Microservice control | ✅ High |

---

## 🚀 Quick Demo

```bash
docker network create net1
docker network create net2

docker run -d --name c1 --network net1 nginx
docker run -d --name c2 --network net2 nginx

docker network connect net2 c1

docker exec -it c1 ping c2
```

✅ Works now, because `c1` is part of both networks.
