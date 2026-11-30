# Cloud Lab 3 Submission — AWS Storage Options

- **Student name:** Heng Nguonhour
- **Student ID:** e20221565
- **Learner Lab user name:** `voclabs/user5619605=HENG_NGUON_HOUR`
- **Lab work recorded:** November 30, 2026
- **Region:** US East (N. Virginia), `us-east-1`

---

## Part 2.1 — Amazon S3

### Bucket list

I created `static-web-bucket-e20221565` in N. Virginia.

![S3 bucket list](images/01-s3-bucket-list.png)

### Uploaded files

The bucket contains the [index document](index.html) and [error document](error.html). The website endpoint served the index page with sections for S3, EBS and EFS.

![Objects in the bucket](images/02-s3-objects.png)

### Static website

![Static website in the browser](images/03-s3-website.png)

---

## Part 2.2 — Amazon EBS

### Writing to the data volume

![Writing and reading testfile.txt on instance-1](images/04-ebs-volumes.png)

### Attached volume (`lsblk`)

![lsblk output](images/05-ebs-lsblk.png)

On `instance-1`, `lsblk` identified the 8 GiB data disk as `/dev/nvme1n1`. The root filesystem was on a partition of `/dev/nvme0n1`.

### Checking the saved file

The terminal shows `/dev/nvme1n1` mounted at `/mnt/my-ebs-volume`. Reading `testfile.txt` returned “This is a test file”. The prompt still identifies `instance-1` (`ip-172-31-80-121`), so the read on `instance-2` remains unverified.

![Mounted volume and file contents on instance-1](images/06-ebs-second-instance.png)

---

## Part 2.3 — Amazon EFS

### File system

The EFS console shows the encrypted file system `clab-efs` in the **Available** state. The mount targets are outside this view.

![clab-efs listed as available](images/07-efs-file-system.png)

### Mount attempt and local write on instance-1

The TLS mount timed out, and `findmnt /home/ubuntu/efsmount` returned no entry. Writing `file_from_1.txt` therefore created a local file in that directory.

![EFS mount timeout followed by a local file write](images/08-efs-write.png)

### File readback

The readback shows the same host, `ip-172-31-80-121`. A successful shared read on `instance-3` remains unverified.

![Reading the local file on instance-1](images/09-efs-read.png)

---

## Questions

1. After you turned on static website hosting, the endpoint first answered **403 Forbidden**. Why, and what changed after you added the bucket policy?

   Static hosting provides an endpoint. Anonymous visitors also need permission to read the objects. A bucket policy allowing public `s3:GetObject` on the website objects permits those reads when the effective S3 Block Public Access settings allow the policy.

2. `testfile.txt` was still there after you moved **Backup Volume** to `instance-2`. What would have happened to a file saved on `instance-1`'s **root** volume after terminating `instance-1`?

   With the default delete-on-termination setting, terminating the instance deletes its root volume and the file on it. A separately retained data volume keeps its filesystem and can be attached to another instance in the same Availability Zone.

3. Why did you run `mkfs` on `instance-1` but not on `instance-2`?

   `mkfs` creates a filesystem on the blank disk. After transfer, the second instance should mount the existing filesystem. Formatting it again would overwrite its filesystem structures and risk losing the file.

4. Why could `instance-1` and `instance-3` use the EFS file system at the same time, when an EBS volume had to be detached first? Why did they have to be in the subnets of the mount targets?

   EFS serves a shared filesystem over NFS, so multiple clients can mount it concurrently. The EBS volume in this lab attaches to one instance at a time. EFS clients need network access to a mount target on TCP 2049. A reachable mount target in the same Availability Zone is preferred, and clients can use a different subnet.

5. For each need, choose S3, EBS or EFS and give one reason: (a) a website's images, (b) the disk of a database server, (c) a folder shared by several web servers.

   Use S3 for website images because each image can be fetched as an object. Use EBS for the database disk because the server needs persistent block storage. Use EFS for the shared folder because multiple web servers can read and write the same files.


## Evidence still needed

Capture the EC2 Volumes page showing **Backup Volume** attached, then the mounted file on `instance-2` with its identity visible. For EFS, check mount-target availability and NFS access on TCP 2049. Verify the mount on each client with `findmnt /home/ubuntu/efsmount`, write a file on `instance-1` after mounting, and read it from `instance-3`.

## Clean up

- [ ] Instances `instance-1`, `instance-2`, `instance-3` terminated.
- [ ] `clab-efs` and **Backup Volume** deleted.
- [ ] Security groups `efs-sg` and `ec2instances-sg` deleted.
- [ ] S3 bucket emptied and deleted.
