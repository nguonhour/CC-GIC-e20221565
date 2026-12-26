# Cloud Lab 9 Submission — Amazon ECS

This lab deploys a Flask container to AWS Fargate behind an Application Load Balancer in `us-east-1`.

- **Student name:** Heng Nguonhour
- **Student ID:** e20221565
- **Learner Lab user name:** `voclabs/user5619605=HENG_NGUON_HOUR`
- **Build environment:** Amazon Linux 2023 EC2 instance
- **Deployment date:** December 26, 2026
- **Deployment status:** The [CloudShell deployment script](lab9-deploy.sh) deployed the stack. All six screenshots are saved below.

---

## 1. Image in ECR

![ECR repository with the latest image](images/01-ecr-image.png)

## 2. Target group health

![Two healthy targets](images/02-target-health.png)

## 3. ECS service

![ecs-demo-service with 2 running tasks](images/03-ecs-service.png)

## 4. Load balancer

![ecs-demo-alb details](images/04-load-balancer.png)

## 5–6. Application in two Availability Zones

![Zone us-east-1a](images/05-app-zone-a.png)

![Zone us-east-1b](images/06-app-zone-b.png)

## Application files

- [app/app.py](app/app.py)
- [app/Dockerfile](app/Dockerfile)

---

## Questions

1. Put these in the order they happen and say what each does: `docker push`, `docker build`, `docker login`, `docker tag`.

   In the lab sequence, `docker login` authenticates Docker to ECR, `docker build` builds the local image from the Dockerfile, `docker tag` gives it the ECR repository URI and the `latest` tag, and `docker push` uploads it to ECR.

2. What is the difference between the ECR **repository**, the ECS **task definition**, a **task** and the ECS **service**?

   The repository stores images. The task definition specifies the image, ports, CPU, memory and roles. A task is a running copy of that definition. The service maintains the desired task count and registers its tasks with the target group.

3. `ecs-task-sg` allows port 5000 only from `alb-sg`. What would happen if you opened `http://<task-public-IP>:5000` directly in your browser? Why is this rule safer than allowing port 5000 from anywhere?

   A direct connection would time out. The task security group accepts port 5000 only from the load balancer security group, so internet clients must use the load balancer.

4. Why must the target group use the target type **IP addresses** for Fargate tasks?

   Each Fargate task has its own network interface and private IP. The target group routes traffic directly to that IP on port 5000.

5. Stop one of the two tasks in the console (optional). What does the service do, and why?

   With a desired count of two, ECS is expected to launch a replacement after a task stops and register it with the target group.

## Build environment issue

The Learner Lab console in N. Virginia denied `cloud9:DescribeEnvironmentMemberships` when I opened Cloud9. The lab handout provides an Amazon Linux 2023 EC2 instance with `LabInstanceProfile` as the alternative build environment.

## Clean up

- [ ] ECS service and cluster deleted.
- [ ] Load balancer and target group deleted.
- [ ] EC2 build instance terminated.
- [ ] ECR repository deleted.
- [ ] Security groups `ecs-task-sg` and `alb-sg` deleted.
