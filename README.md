\# EasyShop GitOps



GitOps repository for deploying the EasyShop E-Commerce application on AWS EKS using Argo CD and Kustomize.



\## Architecture



GitHub → Jenkins → Trivy → Docker Hub → GitOps Repository → Argo CD → AWS EKS



\## Technologies



\- Kubernetes

\- AWS EKS

\- AWS EBS CSI Driver

\- Argo CD

\- Kustomize

\- Jenkins

\- Docker Hub

\- MongoDB

\- Horizontal Pod Autoscaler



\## Repository Structure



\- `kubernetes/` — Kubernetes application manifests

\- `migrations/` — Manually executed database migration Job

\- `infrastructure/` — Additional infrastructure configurations



\## Security



\- Authentication secrets are managed outside Git.

\- Application containers run as non-root users.

\- Persistent storage uses encrypted AWS EBS gp3 volumes.

\- Application images pass through a Trivy critical vulnerability gate.

\- Database migration is excluded from automatic synchronization.



\## Source Repository



https://github.com/keerthi-prudviraj/tws-e-commerce-app



\## Deployment Status



Under development. AWS EKS provisioning, Argo CD integration and end-to-end deployment validation are pending.

