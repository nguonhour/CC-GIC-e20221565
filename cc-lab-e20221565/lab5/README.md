# Cloud Lab 5 Submission — AWS Database Lab

- **Student name:** Heng Nguonhour
- **Student ID:** e20221565
- **Learner Lab user name:** `voclabs/user5619605=HENG_NGUON_HOUR`
- **Lab work recorded:** November 30, 2026
- **Region:** US East (N. Virginia), `us-east-1`

I ran a social media application on EC2. The backend uses Aurora MySQL for user accounts, RDS for MySQL to associate posts with their authors, DynamoDB for post content, and S3 for uploaded media. I verified that the backend started and that the sign-in and signup pages loaded in the browser.

## 1. Security group rules

I created `aws-database-options-security-group`. Its inbound rules allow SSH on TCP port 22, FastAPI on port 8000, and Vite on port 5173. All three rules show the IPv4 source `0.0.0.0/0`. The console also reports one outbound rule.

![Security group showing the three inbound ports and the outbound rule count](images/01-security-group.png)

## 2. EC2 instance

I launched `aws-database-options-lab-instance` (`i-087c793afcab1cadf`) in `us-east-1b`. The `t2.micro` instance was **Running** and passed both status checks. Its public IPv4 address during the lab was `54.159.35.126`.

![Running EC2 instance with both status checks passed](images/02-ec2-running.png)

## 3. S3 bucket

I created `clab-imagestore-405102128364-us-east-1-an` for post media. The saved bucket policy grants `s3:GetObject` on objects in this bucket to the public. When a user attaches media, the backend uploads it under `posts/<post_id>/<filename>` and saves its URL with the post in DynamoDB.

![S3 Permissions tab showing the saved GetObject policy and public access settings](images/03-s3-bucket.png)

## 4. RDS for MySQL

The RDS instance `aws-dbo-sql` reached **Available** in `us-east-1a` on a `db.t4g.small` instance. From EC2, I connected to `aws-dbo-sql.cng3acdh688r.us-east-1.rds.amazonaws.com` on port 3306, selected `educative_db`, and created `user_post` with the following definition.

```sql
CREATE TABLE user_post (
    id VARCHAR(255) PRIMARY KEY,
    username VARCHAR(255)
);
```

![RDS database list showing aws-dbo-sql as Available](images/04-rds-sql.png)

## 5. Aurora MySQL cluster

I created `aws-dbo-aurora` with one provisioned `db.t4g.medium` writer and no replica. Both the cluster and `aws-dbo-aurora-instance-1` reached **Available**. I connected from EC2 through the writer and created `educative_db.users` with `email` as its primary key and columns for `username` and `password`.

| Backend operation | Cluster endpoint configured on port 3306 |
| --- | --- |
| Signup | `aws-dbo-aurora.cluster-cng3acdh688r.us-east-1.rds.amazonaws.com` |
| Login | `aws-dbo-aurora.cluster-ro-cng3acdh688r.us-east-1.rds.amazonaws.com` |

![Available Aurora cluster and writer instance with the writer connection command](images/05-aurora-cluster.png)

## 6. DynamoDB table

I created the `posts` table with a string partition key named `post_id`. The console shows **Active**, on-demand read and write capacity, and no sort key.

![Active DynamoDB posts table with string partition key post_id](images/06-dynamodb-table.png)

## 7. Application configuration and testing

On EC2, I activated the Python virtual environment in `/DatabaseOptions` and ran `npm start` from `/DatabaseOptions/socialmedia`. This started Vite on port 5173 and FastAPI on port 8000. The final lines of the terminal show that Uvicorn loaded `backend:app` and completed startup.

![Terminal showing Vite ready and FastAPI application startup complete](images/07-app-start.png)

I opened `http://54.159.35.126:5173` from my browser and reached the sign-in form.

![Application sign-in page at the EC2 public address on port 5173](images/08-app-browser.png)

## 8. Final infrastructure

The collage shows the EC2 instance and its application security group in the top row, the two relational databases in the middle, and the DynamoDB table and S3 bucket in the bottom row.

![Six AWS console views covering compute, networking, databases, and media storage](images/09-final-infrastructure.png)

## 9. Signup and sample post

I opened the signup page and filled in the account form. The saved capture shows the form before submission. A screenshot of a published sample post is still pending.

![Signup form with the password masked](images/10-signup-post.png)

## Troubleshooting

My first startup attempt brought up Vite, but FastAPI reported `Could not find FastAPI app in module`. Running `wc -c backend.py` returned zero bytes. I restored the backend code, then ran `python -c "from backend import app; print(app.title)"` from `/DatabaseOptions`. It printed `FastAPI`, and the next startup succeeded. To reach Vite from my browser, I used the public IPv4 address shown in EC2 Instance Connect.

## Questions

1. **Which instance serves the Aurora reader endpoint in this lab?** With no Aurora Replica, the reader endpoint routes connections to the cluster’s sole writer instance. Signup can insert a user through the writer endpoint, and login can query the same table through the reader endpoint. Both operations use the same instance.

2. **How does the application combine RDS and DynamoDB records?** RDS stores the post ID and the author’s username in `user_post`. DynamoDB stores the title, content, and optional S3 media URL under the same ID. For each row returned by `SELECT id, username FROM user_post`, the `/get_posts` handler calls DynamoDB `GetItem` with `post_id = id`, adds the SQL username to the returned item, and includes it in the response.

3. **What happens when two posts generate the same ID?** The ID combines the username with the time of day in `HH:MM:SS` format. The same user posting twice in one second, or at the same time on different days, generates a duplicate key. RDS rejects the second insert. Because the SQL write comes first, the request fails before it can upload media or write a DynamoDB item.

4. **Why store post content in DynamoDB?** The application retrieves each post by a known partition key. A DynamoDB item holds the title and content together and can include a media URL only when the user attaches a file. That fits the access pattern while RDS maintains the author-to-post relationship.

5. **What risks come from plaintext passwords and public media?** Anyone who gains read access to the users table can recover the original passwords and potentially use them on other accounts. Anyone who obtains an S3 object URL can download or redistribute the uploaded media without signing in to the application.

## Clean up

Resource deletion is pending confirmation.

- [ ] Terminate the EC2 instance and delete `aws-database-options-security-group`.
- [ ] Delete `aws-dbo-sql`, the Aurora instance, and the `aws-dbo-aurora` cluster.
- [ ] Empty and delete the S3 bucket.
- [ ] Delete the DynamoDB `posts` table.
