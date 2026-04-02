# 1. Git Workflow and Development Process

## Implementation

At the start of the project, the repository was cloned using WSL to ensure compatibility with Linux-based tooling.

A structured Git workflow was implemented:

- Feature branches were used for all development tasks to avoid direct commits to the `main` branch.
- Each task was tracked using GitLab Issues.
- All changes were merged via Merge Requests (MRs), where completed issues were referenced.
- Code reviews were performed before merging into `main`.

## Justification

This workflow ensures:

- Traceability between requirements and implementation
- Improved code quality through review
- Safe collaboration without breaking the main branch

This approach follows standard DevOps practices

---

# 2. Local Setup and Application Analysis

## Implementation

Both backend and frontend applications were set up and tested locally:

1. The project was opened in an IDE.
2. Dependencies were installed based on the provided README files.
3. The backend (Go) was run and tested using API tools such as Postman.
4. The frontend (Angular) was built and executed using npm scripts.
5. The system architecture and workflow were analyzed, including API communication and data flow.

A SQL injection vulnerability was identified in the backend and fixed using parameterized queries. The original insecure code was preserved for later CI security testing.

## Justification

This step was necessary to:

- Understand the system architecture before containerisation
- Verify correct application behavior
- Identify and fix security vulnerabilities early

---

# 3. Seed Script Development

## Implementation

The seed script was created to populate the database with initial data:

- Data files (`goals.mmd`, `goals.mmv`) were analyzed to understand their structure.
- A Bash script was developed to:
    - Convert data into JSON format
    - Send POST requests to the backend using `curl`
- The script includes:
    - Dynamic file input via arguments
    - Environment variable configuration (e.g., API URL)
    - Error handling mechanisms

## Justification

The script was designed to be:

- Reusable (supports different input files)
- Configurable (environment-based setup)
- Robust (handles errors properly)

This ensures smooth integration with Docker and CI/CD pipelines.

---

# 4. Containerisation

## Implementation

The application was containerised using Docker and Docker Compose:

- Separate Dockerfiles were created for:
    - Frontend
    - Backend/Database
    - Seed script
- A `docker-compose.yml` file was used to orchestrate all services.
- The frontend was served using a lightweight web server.
- The seed script was configured to run after the backend and database startup.
- `.dockerignore` and multi-stage builds were used to optimise image size.

## Justification

Containerisation ensures:

- Consistent environments across development and deployment
- No need for local dependency installation
- Portability and scalability for cloud deployment
- Smaller image sizes and faster builds


# 5. Continuous Integration

## Implementation

A CI pipeline was implemented using GitLab CI/CD with a `.gitlab-ci.yml` file.  
The pipeline runs on each push and merge request to the `main` branch.
(for now the pipeline runs in every branch for testing purposes).

The backend pipeline includes installing dependencies, running tests, linting, security checks, and generating code coverage.  
The frontend pipeline includes installing dependencies, building the application, and running tests.

Artifacts such as build outputs and test results are stored in GitLab. Code coverage and test reports are made accessible via GitLab Pages.

Basic optimisation techniques were applied, such as caching dependencies and running jobs in parallel.

## Justification

The CI pipeline ensures code quality by automatically validating the application after each change.  
It helps detect errors and security issues early and provides continuous feedback.

Using artifacts and reports improves transparency, while optimisation techniques increase pipeline efficiency.


# 6. AWS Infrastructure (Terraform)

## Implementation

A basic cloud infrastructure was created in Amazon Web Services (AWS) using Terraform.  
All configuration files were placed in the provided `infra` folder as required.

The following components were implemented:

- A **(VPC)** was created to isolate the application network.
- A **public subnet** was defined and connected to the VPC to host resources.
- An **Internet Gateway** was configured and linked to the VPC to enable external connectivity.
- A **route table** was created and associated with the subnet to allow internet access.
- A **security group** was configured to allow required inbound traffic (e.g., SSH, HTTP, backend port).
- An **EC2 instance** was created inside the subnet to run the application.

Terraform commands used:

- `terraform init` → initialize providers
- `terraform plan` → preview infrastructure changes
- `terraform apply` → create infrastructure



## Justification

The application was manually deployed and tested on the EC2 instance to verify that it runs correctly within the AWS environment.

At this stage, the infrastructure is not yet highly available or scalable, which aligns with the assignment requirements.  
Scalability and automation of deployment will be addressed in later steps (Continuous Deployment).
![img.png](diagrams/step6.png)

# 7. Continuous Deployment (Automated Deployment)

## Implementation

The deployment process was fully automated using GitLab CI/CD.  
The pipeline is triggered when a new tag is pushed to the `main` branch.

The deployment process consists of the following steps:

### 1. Build Docker Images

- Docker images for the backend and seed application are built using GitLab CI.
- Images are tagged using the Git tag (`$CI_COMMIT_TAG`) to ensure versioning.
- Multi-stage Docker builds are used to optimise image size.

### 2. Push to GitLab Container Registry

- The built images are pushed to the private GitLab Container Registry.
- Authentication is handled using predefined CI variables:
    - `CI_REGISTRY`
    - `CI_REGISTRY_USER`
    - `CI_REGISTRY_PASSWORD`

### 3. Deploy Backend to AWS

- The backend is deployed to the AWS EC2 instance using SSH.
- The pipeline connects securely using an SSH private key stored as a GitLab CI variable.
- The deployment process includes:
    - Pulling the latest Docker image from the registry
    - Stopping the previous container
    - Running a new container with the updated image
// not sure
To avoid SSH host verification issues, the server’s public key is added automatically:

```bash
echo "$SSH_KNOWN_HOST" >> ~/.ssh/known_hosts
```
![step7.png](diagrams/step7.png)















This infrastructure was designed to:

- Provide a **minimal but functional cloud environment** for the application
- Ensure **network isolation and control** via VPC and subnet configuration
- Enable **external access** through an Internet Gateway and routing
- Allow **secure communication** using security groups

Terraform was used because:

- It enables **Infrastructure as Code (IaC)**, making the setup reproducible
- It ensures **consistency across deployments**
- It integrates well with CI/CD pipelines (used later in the assignment)
