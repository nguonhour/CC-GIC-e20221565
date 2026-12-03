# Midterm Practical Exam — Variant 4 (Cross-AZ EBS Recovery & Secure S3)

- **Student name:** Heng Nguonhour
- **Student ID:** e20221565
- **Learner Lab user name:** voclabs/user5619605=HENG_NGUON_HOUR
- **S3 Bucket name:** midterm-assets-e20221565
- **Date completed:** December 3, 2026

## 1. Custom Multi-AZ VPC & /25 Subnets

![dr-vpc subnets across AZ A and AZ B](images/01-vpc-subnets-rt.png)

## 2. AZ-A EBS Data & Completed Snapshot

![AZ-A EBS volume and completed snapshot](images/02-ebs-aza-and-snap.png)

## 3. AZ-A Failure & Cross-AZ Recovery in AZ-B

![AZ-A terminated and AZ-B recovered volume](images/03-aza-terminated.png)
![Recovered data verified in the us-east-1b terminal](images/04-ebs-azb-recovered.png)

## 4. Selective-Public S3 Policy (`public/*` vs `private/*`)

The [bucket policy](bucket-policy.json) grants anonymous readers `s3:GetObject` for keys under `public/`.

![S3 bucket policy JSON](images/05-s3-bucket-policy.png)
![public/banner.html 200 OK](images/06-s3-public-ok.png)
![private/secret.txt AccessDenied](images/07-s3-private-denied.png)

## 5. S3 Versioning & 30-Day Standard-IA Lifecycle

The enabled rule `noncurrent-to-standard-ia-30d` covers the entire bucket and targets noncurrent versions for transition to S3 Standard-IA. The lab calls for the transition 30 days after a version becomes noncurrent.

![S3 versioning and lifecycle evidence](images/08-s3-versioning-lifecycle.png)

## Clean-Up Confirmation

- [ ] `web-az-b`, `recovered-vol`, `app-data-snap`, S3 bucket (all versions emptied), `web-sg`, `dr-igw`, and `dr-vpc` deleted.
