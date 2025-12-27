TF=terraform
TFVARS?=terraform.tfvars

.PHONY: init plan apply destroy fmt

init:
	$(TF) init

plan:
	$(TF) plan -var-file=$(TFVARS)

apply:
	$(TF) apply -var-file=$(TFVARS)

destroy:
	$(TF) destroy -var-file=$(TFVARS)

fmt:
	$(TF) fmt
