# Django Messages App

This is a simple monolithic two-tier application in Django alongside PostgreSQL. We have deployed and run this app using many various ways and applied methods to automate deployment, deployed it in Kubernetes Cluster and real Azure Virtual Machine with CI/CD pipeline.

## Tools used were:
- Jenkins for CI/CD
- Azure (Azure VM)
- Kubernetes with Kind Cluster
- SonarQube for Quality Gates
- Docker and Docker Compose to run app as an Container.


## Important Note:
.env.example is mentioned in the ```djangoapp/``` directory for Environment Variables Help, For Kubernetes you have to create ```secrets.yaml``` in ```db/```,and ```app/``` folder in order to orchestrate and run

