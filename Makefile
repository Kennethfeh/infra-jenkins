ENV ?= dev
TF_DIR := terraform/envs/$(ENV)
AWSD := aws-vault exec default --

.PHONY: help init plan apply destroy ansible session sleep wake outputs

help:
	@echo "  init     - terraform init"
	@echo "  plan     - terraform plan"
	@echo "  apply    - terraform apply"
	@echo "  destroy  - terraform destroy"
	@echo "  ansible  - run the configuration playbook"
	@echo "  session  - open SSM session to controller"
	@echo "  sleep    - stop the controller (saves ~$$30/month)"
	@echo "  wake     - start the controller"
	@echo "  outputs  - print terraform outputs"

init:
	cd $(TF_DIR) && $(AWSD) terraform init

plan:
	cd $(TF_DIR) && $(AWSD) terraform plan -out=tfplan

apply:
	cd $(TF_DIR) && $(AWSD) terraform apply tfplan

destroy:
	cd $(TF_DIR) && $(AWSD) terraform destroy

outputs:
	cd $(TF_DIR) && $(AWSD) terraform output

ansible:
	@AGENT_AMI=$$($(AWSD) aws ec2 describe-images --owners 099720109477 \
	  --filters "Name=name,Values=ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*" \
	  --query 'sort_by(Images,&CreationDate)[-1].ImageId' --output text --region ap-northeast-2); \
	cd $(TF_DIR) && \
	AGENT_SG=$$($(AWSD) terraform output -raw agent_security_group_id); \
	AGENT_SUBNETS=$$($(AWSD) terraform output -json agent_subnet_ids | jq -r 'join(" ")'); \
	ALB_DNS=$$($(AWSD) terraform output -raw alb_url | sed 's|https://||'); \
	cd ../../.. && \
	$(AWSD) ansible-playbook -i ansible/inventories/aws_ec2.yml ansible/playbooks/site.yml \
	  --extra-vars "agent_ami_id=$$AGENT_AMI" \
	  --extra-vars "agent_security_group_id=$$AGENT_SG" \
	  --extra-vars "agent_subnet_ids=$$AGENT_SUBNETS" \
	  --extra-vars "alb_dns=$$ALB_DNS"

session:
	@INSTANCE_ID=$$(cd $(TF_DIR) && $(AWSD) terraform output -raw instance_id); \
	$(AWSD) aws ssm start-session --target $$INSTANCE_ID

sleep:
	@INSTANCE_ID=$$(cd $(TF_DIR) && $(AWSD) terraform output -raw instance_id); \
	$(AWSD) aws ec2 stop-instances --instance-ids $$INSTANCE_ID

wake:
	@INSTANCE_ID=$$(cd $(TF_DIR) && $(AWSD) terraform output -raw instance_id); \
	$(AWSD) aws ec2 start-instances --instance-ids $$INSTANCE_ID
