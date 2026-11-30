# Cloud Lab 4 Submission — Amazon VPC

- **Student name:** Heng Nguonhour
- **Student ID:** e20221565
- **Learner Lab user name:** `voclabs/user5619605=HENG_NGUON_HOUR`
- **Lab work recorded:** November 30, 2026
- **Region:** US East (N. Virginia), `us-east-1`

I tested two EC2 instances with AWS Systems Manager. Both returned **Success**. Only the instance in the public subnet had a public IPv4 address.

---

## VPC and internet gateway

I created VPC `vpc-0d964c26c4a9d8d1e` with IPv4 CIDR `10.0.0.0/24`. Its console name is `lab4-vp`.

![VPC with IPv4 CIDR 10.0.0.0/24](images/01-vpc.png)

I attached `lab4-internet-gateway` to this VPC.

![Internet gateway attached](images/02-internet-gateway.png)

## Public subnet

I used the lower half of the VPC address range, `10.0.0.0/25`, for `lab4-public-subnet`.

![Public subnet](images/03-public-subnet.png)

The public subnet’s route table sends `10.0.0.0/24` traffic locally and sends the default route (`0.0.0.0/0`) to the internet gateway.

![Public route table](images/04-public-route-table.png)

The public instance, `lab4-ec2-01`, passed both EC2 status checks and received public IPv4 address `54.208.168.13`.

![EC2 instance in the public subnet](images/05-ec2-public.png)

I ran `sudo yum update -y` using `AWS-RunShellScript`. Run Command shows **Success** for instance `i-0c137fb426233a2fd`.

![Internet test from the public subnet](images/06-test-public.png)

## Private subnet

I used the upper half, `10.0.0.128/25`, for `lab4-private-subnet` and left automatic public IPv4 assignment disabled.

![Private subnet](images/07-private-subnet.png)

I created `lab4-nat-gateway` in the public subnet. This capture shows it pending during creation. The console later showed it available during cleanup.

![NAT gateway](images/08-nat-gateway.png)

The custom table has an active default route to `nat-0459fb398142f667d`. This screenshot caught a configuration error: its **Explicit subnet associations** field still lists `lab4-public-subnet`. The intended association is `lab4-private-subnet`.

![Custom route table showing its NAT route and earlier public subnet association](images/09-private-route-table.png)

The private instance, `lab4-ec2-02` (`i-0bfed57d9e3f314db`), passed both EC2 checks with no public IPv4 address.

![EC2 instance in the private subnet](images/10-ec2-private.png)

The Run Command result identifies the same instance ID and its private hostname, `ip-10-0-0-174.ec2.internal`. Both **Status** and **Detailed Status** show **Success**.

![Internet test from the private subnet](images/11-test-private.png)

---

## Questions

1. The VPC is `10.0.0.0/24` and the subnets are `10.0.0.0/25` and `10.0.0.128/25`. How many IP addresses does each block contain, and why do the two subnets not overlap?

   The /24 contains 256 addresses. Each /25 contains 128. The public range ends at `10.0.0.127`, and the private range starts at `10.0.0.128` and ends at `10.0.0.255`. They share no addresses. AWS reserves five addresses in each subnet, leaving 123 assignable per /25.

2. Both subnets are in the same VPC. What exactly makes `lab4-public-subnet` public and `lab4-private-subnet` private?

   The associated route table determines the distinction. The public subnet has a direct route to the internet gateway. In the intended private configuration, the default route leads to the NAT gateway, which handles outbound connections.

3. Why is the NAT gateway placed in the **public** subnet and not in the private one?

   A public NAT gateway needs a route to the internet gateway so that traffic from private instances can reach internet destinations using its Elastic IP. The public subnet provides that route.

4. `lab4-ec2-02` has no public IP address. Can someone on the internet open a connection to it? Can it download updates? Explain both answers.

   An internet host cannot initiate a direct IPv4 connection to this instance. The instance has only a private address. It can initiate a download through the NAT gateway, which tracks the connection and forwards reply packets back to it.

5. You tested internet access with Systems Manager instead of SSH. Why did the instances need `LabInstanceProfile` for this?

   The instance profile supplies temporary IAM role credentials to the SSM Agent. The agent uses them to register with Systems Manager, receive the command, and report the result over outbound HTTPS. This works without opening inbound SSH.


## Troubleshooting

When the private instance was missing from Run Command, I checked the subnet associations. The private subnet was using the main table’s internet gateway route, and the public subnet was associated with the NAT route. I selected only the private subnet in the custom table’s association editor. Screenshot 11 records the subsequent successful command. Screenshot 09 still needs a capture of the saved private association.

## Clean up

AWS blocked the internet gateway detach while the public NAT gateway still held a mapped public address. The last recorded cleanup attempt showed the NAT gateway as **Available**. The following items await confirmation.

- [ ] Instances terminated.
- [ ] NAT gateway deleted and its Elastic IP released.
- [ ] Internet gateway detached and deleted.
- [ ] Lab VPC (`lab4-vp`) deleted.
