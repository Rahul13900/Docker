# 🐳 Docker Interview Notes

Comprehensive and interview-focused Docker concepts (beyond the basics).

---

## 🧱 1. Docker Volumes & Persistent Storage

When a container is removed, all its data is lost unless it’s stored in a **volume**.

### Why we need volumes
Containers are ephemeral — once stopped or deleted, the filesystem is gone.  
To persist data (like database files, logs, uploads), we use volumes.

### Types
#### Named Volumes
Managed by Docker.
```bash
docker volume create mydata
docker run -d -v mydata:/var/lib/mysql mysql
```

#### Bind Mounts
Map a host directory.
```bash
docker run -v /home/rahul/data:/app/data myapp
```

#### tmpfs Mounts
Stored in memory only (for sensitive/temporary data).

### Inspect Volumes
```bash
docker volume ls
docker volume inspect mydata
```

---

## ⚡ 2. Dockerfile Optimization

Interviewers often ask about **how to reduce image size** or **optimize build time**.

### Common Techniques
✅ Use smaller base images:
```Dockerfile
FROM golang:1.22-alpine
```

✅ Multi-stage builds:
```Dockerfile
# Build stage
FROM golang:1.22 AS builder
WORKDIR /app
COPY . .
RUN go build -o main .

# Final stage
FROM alpine:latest
COPY --from=builder /app/main /main
CMD ["/main"]
```

✅ Combine RUN commands:
```Dockerfile
RUN apt-get update && apt-get install -y curl && rm -rf /var/lib/apt/lists/*
```

✅ Avoid copying unnecessary files using `.dockerignore`.

---

## 🧩 3. Docker Compose

Used to manage multi-container applications with a single file (`docker-compose.yml`).

### Example
```yaml
version: '3'
services:
  db:
    image: postgres
    environment:
      POSTGRES_PASSWORD: example

  api:
    build: .
    ports:
      - "8080:8080"
    depends_on:
      - db
```

Run all services:
```bash
docker-compose up -d
```

---

## 🪵 4. Docker Logs and Debugging

### Useful Commands
```bash
docker logs <container_id>
docker exec -it <container_id> /bin/bash
docker inspect <container_id>
docker stats
```

If your app fails to start, check logs, environment variables, port conflicts, or permissions.

---

## 🧱 5. Container vs Image vs Layer

| Concept | Description |
|----------|--------------|
| **Image** | Read-only blueprint |
| **Layer** | Incremental filesystem changes |
| **Container** | Running instance of an image |

Each Dockerfile command (RUN, COPY, etc.) creates a **layer**. Layers are cached to **speed up builds**.

---

## 🏃‍♂️ 6. Entrypoint vs CMD

Both define what runs when a container starts.

```Dockerfile
ENTRYPOINT ["echo"]
CMD ["Hello World"]
```
→ Output: `Hello World`

If you run `docker run myimage Bye`, output: `Bye`

**ENTRYPOINT** — fixed executable (harder to override)  
**CMD** — default arguments (easy to override)

---

## 📦 7. Docker Build Context

When you run `docker build .`, the `.` is the **build context** — everything in that directory is sent to Docker daemon.

Avoid copying huge directories — use `.dockerignore`:
```
.git
node_modules
.env
```

---

## 🔒 8. Docker Security Basics

✅ Run containers as **non-root users**  
✅ Use **read-only file systems**  
✅ Prefer minimal images (like Alpine)  
✅ Regularly **scan images for vulnerabilities**  
✅ Limit container resources:
```bash
docker run --memory=512m --cpus=1 myapp
```

---

## 🧹 9. Docker System Cleanup

To reclaim space from old containers, images, and volumes:

```bash
docker system prune -a
docker volume prune
docker image prune
```

---

## 🐞 10. Common Troubleshooting Questions

**Q:** Why can’t two containers communicate via localhost?  
**A:** Because `localhost` refers to the container itself. Use the **container name** or **service name** on the same network.

**Q:** How do you pass environment variables?  
**A:**
```bash
docker run -e "ENV=prod" myapp
```
or inside Dockerfile:
```Dockerfile
ENV PORT=8080
```

**Q:** What happens if the Docker daemon stops?  
**A:** All containers stop. When Docker restarts, use `docker start` to resume them.

---

📘 **Tip:** For hands-on practice, try building a small app using Docker Compose (like a Go API + PostgreSQL setup) and experiment with networking, volumes, and multi-stage builds.

---

**Author:** Rahul Saini  
**Purpose:** Docker interview notes for backend developer prep 🚀