\# Storage integration attempt — evidence trail (2026-12-04)

Goal: replace pasted AWS keys with a scoped IAM role via Snowflake storage integration.

Built: IAM policy de-learning-s3-read (read-only, one bucket); IAM role

snowflake-s3-reader; Snowflake integration s3_de_learning around role ARN

arn:aws:iam::994392341542:role/snowflake-s3-reader.

Result: sts:AssumeRole denied for Snowflake user arn:aws:iam::574644335091:user/us562000-s

under every trust configuration tested: user-ARN principal + external-id condition;

user-ARN principal, no condition; account-ID principal, no condition. Permission

boundary confirmed unset. Propagation waits exceeded 10 minutes. Trust policy

read back from console matched intent exactly.

Conclusion: account-level guardrail (organization SCP) overrides role trust.

Enterprise next step: ticket to cloud platform team with this trail, requesting

an SCP exception or a platform-managed integration.

Action taken: stage restored to key-based access; role, policy, and integration

deleted. Keys remain the learning-environment weakness, documented in README.

Account type: managed sandbox — Trusted Advisor unsupported, Organizations view
gated ("advanced features"), consistent with member-account SCP denial of
cross-account sts:AssumeRole.
