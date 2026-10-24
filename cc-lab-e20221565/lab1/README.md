# Cloud Lab 1 Submission — Amazon EC2

- **Student name:** Heng Nguonhour
- **Student ID:** e20221565
- **Learner Lab user name:** `voclabs/user5619605=HENG_NGUON_HOUR`
- **Date completed:** October 24, 2026 (practical work; Part 1.2 cleanup pending confirmation)
- **Region:** US East (N. Virginia), `us-east-1`

---

## Part 1.1 — An Amazon EC2 Walkthrough

### Security group

I created `aws-bootstrap-security-group-hengnguonhour` in the default VPC. Its inbound rules allow SSH on TCP port 22 and HTTP on TCP port 80 from `0.0.0.0/0`, following the walkthrough.

![Security group inbound rules](images/01-security-group.png)

### Key pair

I created `aws-bootstrap-key-pair-hengnguonhour` using RSA and downloaded the private key in `.pem` format for OpenSSH. I stored the private key outside this repository.

![Key pair](images/02-key-pair.png)

### Instance details

I launched `aws-bootstrap-instance-hengnguonhour` using Amazon Linux 2023, the x86 architecture, a `t2.micro` instance, and an 8 GiB gp3 root volume. The instance reached the Running state with public IP `54.163.129.75`.

![Instance details](images/03-instance-details.png)

### Browser test

I opened `http://54.163.129.75` and saw the “Hello World from Educative” message with the instance hostname. This confirmed that Apache was serving the page and HTTP traffic could reach the instance.

![Browser test](images/04-browser-test.png)

### SSH connection

I connected with my own SSH client: OpenSSH in macOS Terminal. I protected the private key with `chmod 400`, then used `whoami` and `hostname` to check the remote login.

![SSH connection](images/05-ssh-connection.png)

---

## Part 1.2 — EC2 Web Solution (Challenge)

### Launch configuration

I configured `ec2-challenge-instance-hengnguonhour` with Amazon Linux 2023 (64-bit x86), instance type `t2.micro`, a public IPv4 address, and a **10 GiB gp3** root volume. I selected `ec2-challenge-key-hengnguonhour` and left user data empty so I could install Apache manually over SSH.

![Launch configuration](images/06-challenge-launch.png)

**Evidence limitation:** This launch screenshot does not include the AWS header containing my Learner Lab user name. It records the launch settings but does not fully meet the console screenshot identification requirement.

### Security group

I created `ec2-challenge-sg-hengnguonhour` with inbound SSH on TCP port 22 and HTTP on TCP port 80. The configuration shown allows both from `0.0.0.0/0`; restricting SSH to my current public IP would reduce who can attempt to connect.

![Challenge security group](images/07-challenge-security-group.png)

### Running instance

The challenge instance reached the Running state. Its public IP was initially `54.89.140.26`; later, the console showed `18.212.19.136`, so I updated the address used by SSH and SCP.

![Challenge instance](images/08-challenge-instance.png)

**Evidence limitation:** This instance screenshot is cropped and does not show my Learner Lab user name. An uncropped console screenshot is needed to meet the identification requirement.

### Commands on the instance

I installed Apache, enabled it at boot, and created the required page. `curl http://localhost` returned the HTML, and `lsblk` showed a 10G root disk and a root partition mounted at `/`.

![Terminal commands](images/09-challenge-terminal.png)

Commands run inside the EC2 SSH session to create and test the original challenge page:

```bash
sudo dnf install -y httpd
sudo systemctl enable --now httpd
echo '<h1>Welcome to the EC2 Challenge</h1>' | sudo tee /var/www/html/index.html
curl http://localhost
lsblk
```

I also prepared a styled version of the page in the repository's [index.html](../../index.html). The following upload from my Mac completed successfully after I used the instance's new IP:

```bash
scp -i ~/.ssh/ec2-challenge-key-hengnguonhour.pem index.html ec2-user@18.212.19.136:~/index.html
```

SCP uploads the file to the remote home directory; it does not itself replace Apache's page. The additional browser screenshot below confirms that the styled page was subsequently served by the instance. The local source is linked above for review.

### Browser test

I opened `http://54.89.140.26` in my browser and saw **Welcome to the EC2 Challenge**. This verified that the page was accessible through the public IP, beyond the local `curl` check.

![Original EC2 Challenge browser test](images/10-challenge-browser.png)

After updating the website design, I tested `http://18.212.19.136`. The updated page still displays **Welcome to the EC2 Challenge** and includes the lab configuration and my student details. This additional screenshot shows the redesigned page at the new public IP.

![Redesigned EC2 Challenge browser test](images/11-challenge-browser.png)

---

## Questions

### 1. What do the SSH and HTTP rules allow? What happens if the HTTP rule is deleted?

The SSH rule allows remote terminal connections on TCP port 22, which I used to install Apache and edit files. The HTTP rule allows browsers to request the website on TCP port 80. If I deleted the HTTP rule, new external HTTP connections to the website would fail, even if Apache was still running. SSH would still work while its own rule remained enabled.

### 2. What installed the web server in Part 1.1, and when did it run?

The user data script supplied in Advanced details installed Apache during the instance's initial boot. It installed `httpd`, started and enabled the service, and wrote the welcome message into `/var/www/html/index.html`. This is why the page worked before I logged in over SSH.

### 3. Why does HTTP work but HTTPS does not?

I configured Apache to serve HTTP on port 80 and allowed that port in the security group. I did not configure a TLS certificate or an HTTPS listener on port 443, and the security group did not allow HTTPS. Enabling HTTPS would require both the server configuration and the appropriate network rule.

### 4. Where did I set the 10 GiB root volume, and how can I check it?

During launch, I changed the root volume size from 8 to 10 GiB under **Configure storage**, keeping the gp3 volume type. On the running instance, `lsblk` showed the `xvda` disk as `10G` and its root partition mounted at `/`. I can also check the volume through the instance's **Storage** tab and the linked EBS volume details.

## Problems and how I solved them

- **SSH timed out:** I was connecting to the old public IP, `54.89.140.26`. I checked the EC2 console and found the current address, `18.212.19.136`. Using the new address allowed SCP to connect and upload the file.
- **SCP could not find `index.html`:** My Mac terminal was in my home directory instead of the project directory. I switched to the repository folder before uploading.
- **Copy command ran on the wrong computer:** Running `sudo cp ~/index.html /var/www/html/index.html` at my Mac prompt failed because those paths were intended for the EC2 server. The command needs to run after connecting through SSH, at the `ec2-user` prompt.

## AI note

An AI assistant helped explain the lab, draft this report, troubleshoot the changed public IP, and design the optional styled page. One suggestion was to test Apache with `curl http://localhost`; I ran it inside EC2 and checked that the output contained “Welcome to the EC2 Challenge.” I also checked the root disk size with `lsblk` and tested the original page from my browser.

## Clean up

- [x] Part 1.1: instance terminated, key pair and security group deleted.
- [ ] Part 1.2: instance terminated, security group (and key pair, if any) deleted.

Part 1.2 cleanup is not yet confirmed. The remaining resources to remove are `ec2-challenge-instance-hengnguonhour`, `ec2-challenge-sg-hengnguonhour`, and `ec2-challenge-key-hengnguonhour`. Keep the default security group and the Learner Lab's `vockey` key pair.
