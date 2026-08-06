# Cost estimate (AWS Pricing Calculator)

Estimated for 12 months, us-east-1, On-Demand pricing.

| Service | Monthly cost |
|---|---|
| Amazon EC2 (t3.medium, 1 instance, on-demand, 100% utilization) | $30.37 |
| Amazon CloudWatch (10 GB logs ingested, 4 GB delivered to S3, 1 dashboard) | $6.10 |
| Amazon S3 (log archive) | remainder |
| **Total** | **~$40.24/month (~$482.88/year)** |

## Key takeaway

EC2 compute is the dominant cost driver — CloudWatch and S3 add only a few
dollars per month. Cost-reduction levers identified before build:

- Stop the instance when idle rather than running it continuously
- Use Reserved Instance or Savings Plan pricing instead of On-Demand
- Shorten CloudWatch Logs retention (currently 180 days)

Doing this estimate *before* building (rather than after) let the team scope
the architecture with cost in mind from the start, rather than discovering
the EC2 spend after the fact.
