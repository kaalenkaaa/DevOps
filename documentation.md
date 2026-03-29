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






# 1. Setting up the Git process

## Set up the environment

1. At the beginning we needed to clone the repo using wsl

## Rules of interaction with git repository

1. After using personal branches at first we decided that we must stick to using the feature branches
2. For every given task we decided to create the depending issues
3. When merging into main using a merge request we have to specify the issues which got done on the specific feature
   branch

# 2. Studying the applications and getting them running locally

1. We needed to open the project in one of the IDE and install all the dependencies that are required
2. Figuring out the workflow and functionality of the given project
3. Running and testing the given project
4. Finding and fixing the SQL injection

# 3. Seed script

1. We had to figure out the data we was working with (goals.mmd, goals.mmv) and understand the relation between them
2. Figuring out how to convert the given data into json format
3. Making sure that script is dynamic, contains proper error handling and uses environmental variables

# 4. Containerising the applications

1. Creating the Dockerfile's and .dockerignore's for frontend, backend/database, and seed script
2. Creating the docker-compose.yml and setting up the services
3. Configuring docker to run the seed script

# 5. Continuous Integration

1. Creating the .gitlab-ci.yml file
2. Setting up the stages, rules, and workflow
3. Making micro adjustments so the pipeline succeeds 


