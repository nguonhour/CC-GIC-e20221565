# Cloud Lab 8 Submission — Cost Estimation

I used AWS Pricing Calculator to estimate the cost of a three-tier web application in US West (Oregon).

- **Student name:** Heng Nguonhour
- **Student ID:** e20221565
- **Date completed:** December 26, 2026
- **Public estimate link:** https://calculator.aws/#/estimate?id=1c928ff00daccfdb53291a66f04f65e71cf84dcc
- **CSV export:** [estimate.csv](estimate.csv)

---

## 1. Services added

![My Estimate with three services](images/01-services-added.png)

## 2. Load balancer configuration

![Elastic Load Balancing configuration](images/02-load-balancer.png)

## 3. EC2 configuration

The application uses On-Demand Linux `t4g.small` instances with 30 GB of gp3 storage per instance. The weekday workload has a baseline of one instance and peaks at two for 8 hours and 30 minutes.

![EC2 configuration](images/03-ec2.png)

## 4. Cost summary

![Estimate summary](images/04-summary.png)

| Service | Monthly cost (USD) | 12-month cost (USD) |
|---|---:|---:|
| Elastic Load Balancing | 51.47 | 617.64 |
| Amazon EC2 | 32.19 | 386.31 |
| Amazon RDS for MySQL | 285.07 | 3,420.84 |
| **Total** | **368.73** | **4,424.76** |

## 5. CSV export

![CSV export](images/05-csv-export.png)

## 6. Shared link

![Share dialog](images/06-share-link.png)

---

## Questions

1. Which service costs the most in your estimate? Give one reason from its configuration.

   Amazon RDS for MySQL costs the most at **$285.07 per month**. Its Multi-AZ deployment maintains a standby database in a second Availability Zone.

2. Change the RDS deployment from **Multi-AZ** to **Single-AZ** (do not save it in your shared estimate). How does the RDS cost change, and what do you lose by choosing Single-AZ?

   Switching to Single-AZ lowers the estimated monthly database cost because RDS no longer maintains the standby. It also removes automatic failover to that standby if the primary instance or its Availability Zone fails.

3. The EC2 workload uses **Daily spike traffic** (1 instance, 2 at peak). Why is this cheaper than running 2 instances all the time?

   The second instance runs only during the weekday peak. Running two instances continuously would also incur compute charges for the second instance outside those hours.

4. Why is it useful to estimate the cost of an architecture **before** deploying it?

   The estimate shows whether the design fits the budget and which choices have the biggest impact. Here, RDS accounts for about 77% of the monthly total, so the database configuration is a useful place to compare cost and availability before deployment.
