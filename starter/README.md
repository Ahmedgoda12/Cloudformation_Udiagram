# CD12352 - Infrastructure as Code Project Solution
# [AHMED ABDELGAWAD ABDELAZEM]

## Spin up instructions
All scripts must be run from **inside the `starter/` folder**:

```bash
cd starter

# Make scripts executable (first time only)
chmod +x create.sh delete.sh update.sh

# Deploy to us-east-1 (default)
bash create.sh

# Or deploy to a specific region
bash create.sh us-west-2
```

The script will:
1. Deploy the network stack and wait for it to complete
2. Deploy the application stack and wait for it to complete
3. Print both stacks' outputs including the **Load Balancer URL**

## Tear down instructions
```bash
bash delete.sh
# or for a specific region:
bash delete.sh us-west-2
```

The delete script empties the S3 bucket first (required by AWS before a bucket can be deleted), then removes the app stack, then the network stack.

## Other considerations
## How to update

```bash
bash update.sh network        # Update network stack only
bash update.sh app            # Update app stack only
bash update.sh all            # Update both stacks
bash update.sh app us-west-2  # Update app stack in a specific region
```
## How to test

Once `create.sh` finishes, copy the `LoadBalancerURL` from the output and open it in a browser. 
You should see the nginx default page (or your custom page if you uploaded one to S3).

```bash
# You can also fetch the URL directly from the CLI:
aws cloudformation describe-stacks \
  --stack-name udagram-app \
  --query "Stacks[0].Outputs[?OutputKey=='LoadBalancerURL'].OutputValue" \
  --output text
```


## Output Results screenshoots
Cloudformation Diagram : ![alt text](<Screenshot 2026-04-11 013506-1.png>)

screenshot demonstrating successful access to the website via the Load Balancer URL:
![alt text](<Screenshot 2026-04-11_website_working.png>)

output sections from both CloudFormation stacks:
![alt text](<Screenshot 2026-04-11_STACKS_CREATED.png>)

S3 bucket containing the static files:
![alt text](<Screenshot 2026-04-11_S3BUCKET.png>)


## URL's that was generated 
-  http://udagram-ALB-536007676.us-east-1.elb.amazonaws.com
                 |