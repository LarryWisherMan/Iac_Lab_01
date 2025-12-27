TF        ?= terraform
TFVARS    ?= terraform.tfvars
PLANFILE  ?= plan.out

.PHONY: init plan apply destroy fmt

init:
	$(TF) init

plan: init
	$(TF) plan -var-file=$(TFVARS) -out=$(PLANFILE)

apply: plan
	$(TF) apply $(PLANFILE)

destroy: init
	$(TF) destroy -var-file=$(TFVARS)

fmt:
	$(TF) fmt
