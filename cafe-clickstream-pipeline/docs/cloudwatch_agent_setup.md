# CloudWatch agent setup

## What this covers

The Cloud9 EC2 instance hosts the café's Apache/PHP web app. The CloudWatch
agent runs on that instance, tails the Apache access and error logs, and
ships them to CloudWatch Logs in near real time.

## Setup steps

```bash
# Install the CloudWatch agent
sudo yum install -y amazon-cloudwatch-agent

# Download the agent config (defines which logs to collect,
# target log group, 180-day retention, and metrics)
wget https://aws-tc-largeobjects.s3.us-west-2.amazonaws.com/CUR-TF-200-ACCAP4-1-91575/capstone-4-clickstream/s3/config.json
sudo mv config.json /opt/aws/amazon-cloudwatch-agent/bin/
```

## Reformatting Apache logs to JSON

CloudWatch Logs Insights requires structured (JSON) log lines to query
individual fields like `request`, `remoteIP`, `city`, and `region`. The
default Apache `httpd.conf` log format is plain text, so it was reformatted
to emit JSON and redirected to new log paths:

- `/var/log/www/access/access_log`
- `/var/log/www/error/error_log`

## Verifying the pipeline

```bash
# Confirm the agent is shipping logs
cat /opt/aws/amazon-cloudwatch-agent/logs/amazon-cloudwatch-agent.log
service amazon-cloudwatch-agent status

# Confirm JSON-formatted entries are being written
head -1 /var/log/www/access/access_log | python -m json.tool
```

## Simulating production traffic

To test against realistic volume rather than a handful of manual page
loads, the live log was swapped for a pre-built simulated dataset:

```bash
sudo systemctl stop amazon-cloudwatch-agent
sudo cp samplelogs/access_log.log /var/log/www/access/access_log
sudo systemctl start amazon-cloudwatch-agent
```

## Adding geolocation data

For the dashboard's geographic widgets, the access log was swapped again for
a geolocation-enabled version (adding `country`, `region`, `city`, `lat`,
`lon` fields), and the `apache/access` log group was recreated so the new
schema would be picked up cleanly by Logs Insights.

## IAM role

The instance runs under a dedicated role, `CafeRole`, scoped to only the
permissions the pipeline needs:

- Systems Manager (for instance management)
- Amazon S3 (to archive the log file)
- CloudWatch (to write logs and read them back via Logs Insights)

The EC2 security group was also updated to allow inbound TCP port 80 from
any IPv4 address, so the café site is reachable for testing.
