# AWS/Gitlab

- You need to run the AWS academy learner lab
- Open AWS details
- Show AWS CLI
- Copy ```aws_access_key_id, aws_secret_access_key, aws_session_token```
- Paste them in CI/CD variables
- Also, change FRONTEND_S3_BUCKET to ```nss-frontend-"yourname"-2026``` and TF_STATE_NAME to ```nss-infra-yourname```

# IDEA

- You need to create the git tag
- Push origin, and put your username and access token
- After that the pipeline will start running

# How to test

## Frontend

- In AWS you need to go S3/you will see something like ```nss-frontend-yourname-2026```
- When you click on it you will see the working application which contains 10 goals
![img.png](diagrams/frontendExample.png)

## Backend

- You need to go to load balancer with the name ```backend-alb```
- Copy the DNS name and paste it in internet and add /goals/api
- Example: ```backend-alb-218560541.us-east-1.elb.amazonaws.com/api/goals```
- You should see the same goals as in frontend
![img_1.png](diagrams/backendExample.png)
- If you want you can also check that the auto scaling group is working appropriately (removing unhealthy instances and initializing new once) 