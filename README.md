# infra-jenkins

Jenkins on AWS, configured entirely as code. The controller is a single EC2 in a private subnet. Build agents are spot instances that the EC2 plugin spins up on demand and terminates when idle.

## What's worth looking at

The configuration. There's no clicking around. The whole Jenkins state, plugins, security, credentials, jobs, comes from `ansible/roles/jenkins_jcasc/templates/jenkins.yaml.j2`. If the controller dies, run `make apply` then `make ansible` and you have the same Jenkins back in 12 minutes.

The split between Terraform and Ansible. Terraform owns infrastructure: VPC objects, EC2 instances, ALB, IAM, S3. Ansible owns what runs inside the instance: JDK, Jenkins package, plugin list, JCasC config, secrets pulled from SSM. This is the standard separation in shops that don't push everything into one tool.

Agents are ephemeral. The cloud config in JCasC defines a spot template at $0.05/hr max bid with on-demand fallback. They idle for 5 minutes after a job and self-terminate. You pay for build time, not for sitting around.

The shared library. `vars/buildPython.groovy` and `vars/buildAndPushImage.groovy` live in a separate repo and standardize how every service builds. Adding a new service is a 12-line Jenkinsfile that calls those.

## Costs

Controller is ~$32/month at t3.medium. ALB is ~$18/month. Agents are pennies. If you stop the controller (`make sleep`), idle drops to ~$5/month for storage.

## Quick start

You need infra-foundation already applied. Then:

```
make init
make plan
make apply        # 5 minutes, builds VPC objects, EC2, ALB, S3
make ansible      # 8 minutes, configures Jenkins from scratch
```

Get the URL:

```
make outputs | grep alb_url
```

Self-signed cert, accept the warning. Login is `admin` and the password from your local notes (saved during setup).

## Why SSM, not SSH

SSM session manager is auth via your AWS identity, audited in CloudTrail, no port 22 exposed, no key files to manage. The bonus is that Ansible's `aws_ssm` connection plugin uses the same channel, so the playbook also runs without SSH. There's no SSH key anywhere in this project.

## How agents work

The amazon-ec2 cloud plugin in JCasC has a `template` section. When a job needs an agent with the `linux docker` label, the plugin asks EC2 to RequestSpotInstances using the AMI, subnet, SG, and instance profile in the template. The agent boots, runs the `initScript` (installs Java + Docker), and connects back to the controller on port 50000. After 5 minutes idle, terminate.

The IAM role on the controller has `ec2:RunInstances` and `ec2:TerminateInstances`, which is the only way the plugin can spawn and clean up.

## Things that broke while I was building this

The first apply, the EBS volume attached but the file system never mounted because I had `/dev/sdf` in the playbook and Nitro instances rename it to `/dev/nvme1n1`. Updated the role.

The first ansible run, plugin installation timed out fetching from the Jenkins update center. Re-running fixed it. I added `creates:` to the install task so re-runs are idempotent.

JCasC silently ignored my changes for a while. The cause was that the controller still thought it was on the setup wizard. The fix is `Djenkins.install.runSetupWizard=false` in JAVA_OPTS, which I'd put in the wrong systemd file. Moved it to `override.conf` and JCasC took over.

ECR push from agent failed with `no basic auth credentials`. Cause was that the agent's instance profile didn't have ECR perms. The fix is to add the same ECR push perms to the agent's role, but to keep things simple I pushed using the controller-issued credentials via instance metadata. In a more locked-down setup, agents should have their own role with only ECR push.

## What I'd do differently in prod

Real DNS via Route53 with an ACM cert, not self-signed. Hosting Jenkins behind Cloudflare Access or similar for SSO and ZeroTrust. Separate VPC subnet for agents with stricter SG. Backup destination in a different account. Multi-controller HA via Operations Center if you have the budget.

## Troubleshooting

**Plugins won't install:** Jenkins update center is occasionally slow. Re-run `make ansible`. The task is idempotent.

**SSM session won't connect:** Wait 60 seconds after instance boot. SSM agent registers slowly. If still nothing, `awsd aws ssm describe-instance-information` should show your instance. If not, the IAM role is missing `AmazonSSMManagedInstanceCore` (it shouldn't be, but verify).

**`make ansible` fails on `Read X from SSM`:** the controller's IAM role isn't allowed to read those parameters. Add `ssm:GetParameter` and `kms:Decrypt` for the alias/aws/ssm key.

**Agent provisioning hangs:** check the Jenkins log, `journalctl -u jenkins -f` via SSM session. Common causes: spot bid too low (raise to $0.10), wrong AMI for region, IAM perms on `iam:PassRole`.

## References

- [JCasC](https://github.com/jenkinsci/configuration-as-code-plugin)
- [EC2 plugin](https://plugins.jenkins.io/ec2/)
- [Jenkins shared libraries](https://www.jenkins.io/doc/book/pipeline/shared-libraries/)
