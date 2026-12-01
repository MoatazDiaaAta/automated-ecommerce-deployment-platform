# Nova E-Commerce – Docker & Kubernetes

A microservices-based e-commerce platform consisting of Web, Product, User, Order, Payment, Search, and PostgreSQL services.

The project supports local deployment using Docker Compose and Kubernetes deployment using kubeadm.

## 1. Project Architecture

The platform consists of the following services:

| Service | Description | Port |
|---|---|---|
| Web | Frontend application served through Nginx | 80 |
| Product | Product management API | 8000 |
| User | User management and authentication API | 8000 |
| Order | Order management API | 8000 |
| Payment | Payment API | 8000 |
| Search | Product search API | 8000 |
| Database | PostgreSQL database | 5432 |

The Web service uses Nginx as a reverse proxy to route API requests to the backend microservices.

## 2. Docker Hub Images

All application images are available in the following Docker Hub repository:

**Docker Hub:** https://hub.docker.com/r/moatazdiaaata/nova-ecommerce

| Service | Image |
|---|---|
| Web | `moatazdiaaata/nova-ecommerce:web-v2` |
| Product | `moatazdiaaata/nova-ecommerce:product-v1` |
| User | `moatazdiaaata/nova-ecommerce:user-v1` |
| Order | `moatazdiaaata/nova-ecommerce:order-v1` |
| Payment | `moatazdiaaata/nova-ecommerce:payment-v1` |
| Search | `moatazdiaaata/nova-ecommerce:search-v1` |
| Database | `postgres:16` |

Docker Compose pulls the application images automatically. Building the application images locally is not required.

## 3. Run Locally with Docker Compose

### Prerequisites

- Docker Engine
- Docker Compose plugin
- Git

### Clone the repository

```bash
git clone <REPOSITORY_URL>
cd automated-ecommerce-deployment-platform
```

### Configure environment variables

Create a `.env` file in the project root directory:

```env
POSTGRES_USER=your_user
POSTGRES_PASSWORD=your_password
POSTGRES_DB=your_database
JWT_SECRET=your_secret
```

Use the variable names and values required by the current Compose configuration and application services.

**Important:** Never commit `.env` or expose production credentials.

### Start the application

```bash
docker compose pull
docker compose up -d
```

### Verify containers

```bash
docker compose ps
```

### Access the application

Open:

```text
http://localhost:8090
```

If running on a remote Linux machine, use:

```text
http://<SERVER_IP>:8090
```

Make sure port `8090` is allowed by the server firewall.

### Useful Docker Compose commands

```bash
# View running services
docker compose ps

# Follow all service logs
docker compose logs -f

# View a specific service's logs
docker compose logs -f web

# Restart services
docker compose restart

# Stop services without deleting database data
docker compose down
```

**Note:** Avoid `docker compose down -v` unless you intentionally want to delete the persistent database volume.

## 4. Kubernetes Deployment

The project also includes Kubernetes manifests for deploying the microservices on a kubeadm cluster.

### Repository Structure

```text
.
├── docker-compose.yml
├── k8s/
│   ├── 00-namespace.yaml
│   ├── 01-secrets.yaml
│   ├── 02-postgres-storage.yaml
│   ├── 03-database.yaml
│   ├── 04-product.yaml
│   ├── 05-user.yaml
│   ├── 06-order.yaml
│   ├── 07-payment.yaml
│   ├── 08-search.yaml
│   ├── 09-web.yaml
│   ├── 10-ingress.yaml
│   └── 11-hpa.yaml
└── rollback.sh
```

### Cluster Requirements

- Two Ubuntu EC2 instances.
- One Kubernetes control-plane node.
- One Kubernetes worker node.
- Minimum recommended instance size: 2 vCPU and 4 GB RAM each.
- Containerd as the container runtime.
- Flannel as the pod network plugin.

### Initialize the cluster

On the control-plane node:

```bash
sudo kubeadm init --pod-network-cidr=10.244.0.0/16
```

Configure kubectl and install Flannel:

```bash
mkdir -p $HOME/.kube
sudo cp -i /etc/kubernetes/admin.conf $HOME/.kube/config
sudo chown $(id -u):$(id -g) $HOME/.kube/config

kubectl apply -f https://github.com/flannel-io/flannel/releases/latest/download/kube-flannel.yml
```

Join the worker node using the `kubeadm join` command generated during initialization.

### Install cluster add-ons

Before deploying the application, configure:

- A default StorageClass, such as Local Path Provisioner.
- An Ingress Controller, such as ingress-nginx.
- Metrics Server for Horizontal Pod Autoscaling.

### Deploy the application

```bash
kubectl apply -f k8s/
```

Or use the deployment and rollback script:

```bash
bash rollback.sh
```

### Verify deployment

```bash
kubectl get nodes
kubectl get pods -n ecommerce
kubectl get svc -n ecommerce
kubectl get ingress -n ecommerce
kubectl get hpa -n ecommerce
```

## 5. Updating and Rollback

For application updates:

1. Build and push a new Docker image tag.
2. Update the corresponding image reference in the Kubernetes deployment manifest.
3. Apply the updated manifest or run the deployment script.
4. Verify the rollout.

Useful commands:

```bash
kubectl rollout history deployment/product -n ecommerce
kubectl rollout undo deployment/product -n ecommerce
```

Use versioned image tags such as `product-v2` instead of overwriting existing tags to support reliable rollbacks.

## 6. Auto-scaling

The Kubernetes configuration includes Horizontal Pod Autoscalers for the application services.

The HPA configuration targets CPU utilization and scales supported services between 1 and 4 replicas.

Metrics Server must be installed and resource requests must be configured for CPU-based autoscaling.

The PostgreSQL database is not horizontally scaled by this configuration.

## 7. Security Notes

- Replace all test secrets before production deployment.
- Keep `.env` out of Git.
- Do not expose PostgreSQL directly to the public internet.
- Restrict server and Kubernetes access through appropriate firewall and Security Group rules.
- Use HTTPS and secure secret management for production deployments.

## 8. Project Status

| Component | Status |
|---|---|
| Docker containerization | Implemented |
| Docker Compose deployment | Tested |
| Docker Hub image publishing | Implemented |
| Kubernetes manifests | Included |
| Kubernetes deployment and rollback | Included |
| CI/CD | Planned |
| Terraform | Planned |
| Ansible | Planned |
| Prometheus & Grafana | Planned |

---

**Maintained by the project team.**