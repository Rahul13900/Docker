Docker Engine → core component (client + daemon)

Docker Image → immutable template (built from Dockerfile)

Docker Container → running instance of an image

Docker Registry → stores images (e.g., Docker Hub, ECR)

Docker Daemon → background service that manages images and containers

Docker CLI → interface to communicate with daemon


# What happens when you run docker run nginx?

1. CLI sends request to Docker daemon.

2. Daemon checks if nginx image exists locally.

3. If not, it pulls from Docker Hub.

4. Creates a container from the image.

5. Allocates a filesystem and network.

6. Executes the default command (ENTRYPOINT/CMD).

# Optimize build, reduce image size.

# Stage 1: Build
FROM golang:1.22-alpine AS builder
WORKDIR /app
COPY . .
RUN go build -o main .

# Stage 2: Run
FROM alpine:latest
WORKDIR /app
COPY --from=builder /app/main .
CMD ["./main"]

# Key Points:

Reduces image size by excluding dev tools.
Only final binary is copied to the final image.
Commonly used in Go-based projects.

# Explain how containers communicate.

When you start multiple containers, each one by default is isolated (like small virtual machines).
But sometimes they need to talk to each other — for example, your backend container needs to reach your database container.

Docker achieves this using network drivers.

##   How Docker Networking Works

When you install Docker:

It automatically creates a default bridge network (bridge).

Every container you run (without specifying a network) gets connected to this bridge.

Think of it like a small internal router inside your Docker host.

# commmand ---> docker network ls
 
# Resutl 

NETWORK ID     NAME      DRIVER    SCOPE
a1b2c3d4e5f6   bridge    bridge    local

# commmand ---> docker network inspect bridge

    Subnet info (e.g., 172.17.0.0/16)
    Connected containers with their internal IPs


# Custom Bridge Network

You can create a named network:
## docker network create mynetwork
Now run containers on it:
## docker run -d --name app --network mynetwork nginx
## docker run -d --name db --network mynetwork postgres

Now inside app container, you can ping db by name (DNS resolution):
# docker exec -it app ping db

💡 How it works:
Docker runs an embedded DNS server that resolves container names to IPs within the same user-defined network.
So, containers in the same network communicate easily — that’s the preferred way for microservices.