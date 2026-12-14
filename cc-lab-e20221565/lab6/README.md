# Cloud Lab 6 Submission — S3 Events with AWS Lambda

- **Student name** — Heng Nguonhour
- **Student ID** — e20221565
- **Learner Lab user name** — `voclabs/user5619605=HENG_NGUON_HOUR`
- **Bucket name** — `my-bucket-e20221565` (this run used the student ID suffix).
- **Date tested** — December 14, 2026
- **Region** — US East (N. Virginia), `us-east-1`

## Task 1 — Create the S3 bucket

1. In AWS Academy, open **Learner Lab**, choose **Start Lab**, wait for the AWS indicator to turn green, and open **AWS**.
2. Choose **US East (N. Virginia)** in the region menu. Open the account menu at the top right and copy the 12-digit account ID.
3. Search for **S3**. Open **Buckets → Create bucket**, choose **General purpose** if prompted, and enter `my-bucket-<Account ID>`, replacing the placeholder and brackets with your account digits.
4. Confirm the region, leave the remaining defaults, and choose **Create bucket**. Open the bucket and keep its **Objects** tab available.

## Task 2 — Create and deploy the Lambda function

1. In another tab, open **Lambda → Functions → Create function → Author from scratch**.
2. Enter `educative-lambda-function`, select **Python 3.12** and **x86_64**.
3. Expand **Change default execution role**, choose **Use an existing role → LabRole**, and select **Create function**.
4. In **Code → Code source**, open `lambda_function.py`. Replace the starter code with the complete contents of [lambda_function.py](lambda_function.py). Choose **Deploy** and wait for the success message.

## Task 3 — Connect S3 to Lambda

1. In the function overview, choose **Add trigger**, select **S3**, and choose the bucket from Task 1.
2. Under **Event types**, clear **All object create events** and select only **PUT** (`s3:ObjectCreated:Put`).
3. Leave **Prefix** and **Suffix** empty. Check the recursive invocation acknowledgment and choose **Add**. Confirm that S3 appears in the function overview.

## Task 4 — Test the trigger and capture evidence

I uploaded `image1.png` to the bucket root. After refreshing **Objects**, I opened the `png/` folder and found the 3.5 MB object at `png/image1.png`.

![S3 showing image1.png in the png folder](images/01-s3-organized.png)

### CloudWatch logs

Under **Lambda → educative-lambda-function → Monitor → View CloudWatch logs**, the log group showed one stream with a last event time of 09:57:01 UTC. Open the stream to view the individual messages. The expected output for the single PNG is `We have 1 png file(s).`. The event-level screenshot is still pending.

![CloudWatch log group showing the stream and its last event time](images/02-cloudwatch-logs.png)

## Questions

1. **What happens after Upload?** S3 stores the object and sends a PUT event with its bucket and key to Lambda. Lambda assumes the IAM execution role and runs the Python handler. The handler copies the object into its extension folder, deletes the original, lists the bucket, and prints each folder's count. Lambda sends that output to CloudWatch Logs.
2. **Why select PUT?** The upload produces a PUT event. The handler's copy produces a Copy event in the same bucket. Selecting all object creation events would invoke Lambda again for that copy. On that invocation, the handout handler would try to copy the organized object onto itself, causing the copy to fail.
3. **What access does LabRole need?** It needs S3 access to list the bucket and read, write, and delete objects (`s3:ListBucket`, `s3:GetObject`, `s3:PutObject`, `s3:DeleteObject`). It also needs CloudWatch Logs access to create the log group and streams and write events (`logs:CreateLogGroup`, `logs:CreateLogStream`, `logs:PutLogEvents`).
4. **Who runs the code, and how is it billed?** AWS Lambda manages the servers and runs the handler. Standard Lambda charges are based on invocation count and execution duration at the configured memory size. S3 storage and requests and CloudWatch Logs usage can incur separate charges.

## Clean up

After saving both screenshots, complete these steps and check each box.

- [ ] In **Lambda → Functions**, select `educative-lambda-function`, choose **Actions → Delete**, enter `delete`, and confirm.
- [ ] In **S3 → Buckets**, select the lab bucket, choose **Empty**, enter `permanently delete`, and confirm. Choose **Exit**, select the same bucket, choose **Delete**, enter its exact name, and confirm.
