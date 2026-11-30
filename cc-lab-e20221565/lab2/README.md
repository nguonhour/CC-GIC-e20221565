# Cloud Lab 2 Submission — Load Balancer and Auto Scaling

- **Student name:** Heng Nguonhour
- **Student ID:** e20221565
- **Learner Lab user name:** `voclabs/user5619605=HENG_NGUON_HOUR`
- **Lab work recorded:** November 28, 2026
- **Region:** US East (N. Virginia), `us-east-1`

---

## Security groups

The load balancer accepts HTTP on port 80. The launch template security group allows HTTP for the web server and SSH for the lab terminal.

![LoadBalancerSecurityGroup](images/01-sg-load-balancer.png)

![LaunchTemplateSecurityGroup](images/02-sg-launch-template.png)

## Target group

The target group checks the root path (`/`) of each registered instance over HTTP on port 80.

![LoadBalancerTargetGroup](images/03-target-group.png)

![Health checks](images/04-health-checks.png)

## Application Load Balancer

The internet-facing `MyLoadBalancer` forwards requests from its HTTP listener to `LoadBalancerTargetGroup`.

![Load balancer list](images/05-load-balancer-list.png)

![Load balancer details](images/06-load-balancer-details.png)

## Launch template

The launch template supplies the instance configuration and the startup script that serves a page containing the host name.

![AutoScalingLaunchTemplate](images/07-launch-template.png)

## Auto Scaling group

I configured `MyAutoScalingGroup` with a minimum and desired capacity of two instances and a maximum of three. After attaching the target group, I enabled ELB health checks so Auto Scaling could act on application failures.

![Auto Scaling groups](images/08-asg-list.png)

![Auto Scaling group details](images/09-asg-details.png)

## Load balancing test

The same load balancer address returned `ip-172-31-74-80.ec2.internal` on one request and `ip-172-31-10-191.ec2.internal` on another.

![First request](images/10-browser-1.png)

![Second request, different host](images/11-browser-2.png)

## Simulated application failure

![Stopping httpd](images/12-stop-httpd.png)

![Target unhealthy or draining](images/13-target-unhealthy.png)

![New target healthy](images/14-target-replaced.png)

After I stopped Apache, `i-044a8e4745cef6f81` failed its health check. The final capture shows its replacement healthy alongside the surviving instance while the failed target was draining. The captures establish the sequence but do not include timestamps for both events, so the elapsed time is unconfirmed.

---

## Questions

1. Why does the page show a different host name when you refresh it?

   The listener forwards each request to a healthy target, and each web server prints its own host name.

2. After you stopped `httpd`, the instance was still *running* in EC2, but the target group marked it *unhealthy*. What did the health check test, and why did the instance fail it?

   The load balancer requested `/` over HTTP on port 80. Once Apache stopped, the EC2 instance continued running but could no longer serve the expected HTTP 200 response.

3. Who replaced the failed instance: the load balancer, the target group, or the Auto Scaling group? Explain the role of each one.

   The target group defines the health check. The load balancer performs it and routes traffic to healthy targets. The Auto Scaling group uses the ELB health result to replace the failed instance.

4. With desired 2, minimum 2 and maximum 3, how many instances run normally? In what situation could there be 3?

   Two instances run at the configured desired capacity. Raising desired capacity to three would launch a third instance within the configured maximum.

5. The instances' security group allows HTTP from anywhere. How could you change it so that the instances accept HTTP **only** from the load balancer?

   Replace the instance security group’s inbound HTTP rule from `0.0.0.0/0` with a TCP port 80 rule whose source is `LoadBalancerSecurityGroup`.


## Troubleshooting

The load balancer initially returned HTTP 503. Its listener pointed to the correct target group, but the group showed zero registered targets. After I attached the target group to the Auto Scaling group, two targets appeared and the website served requests.

## Clean up

- [ ] `MyAutoScalingGroup` deleted and its instances terminated.
- [ ] `AutoScalingLaunchTemplate` deleted.
- [ ] `MyLoadBalancer` and `LoadBalancerTargetGroup` deleted.
- [ ] Both security groups deleted.
