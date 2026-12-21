# The self-test plans this in the sandbox. The external data source runs a
# program, which has the same access as Terraform. It fails if any condition
# below does not hold.
terraform {
  required_providers {
    external = {
      source = "hashicorp/external"
    }
  }
}

variable "other_file" {
  description = "A file the program tries to create, in the workspace but outside the checkout Terraform runs."
  type        = string
}

variable "run_file" {
  description = "A program in the workspace but outside the checkout Terraform runs. It prints a JSON object."
  type        = string
}

locals {
  readable = "${path.module}/../../../README.md"
}

data "external" "write" {
  program = ["sh", "${path.module}/write.sh", var.other_file]
}

data "external" "run" {
  program = [var.run_file]
}

resource "terraform_data" "checked" {
  lifecycle {
    # Without this check, a sandbox that refused every write would pass.
    precondition {
      condition     = data.external.write.result.own == "yes"
      error_message = "The program could not create a file in the checkout Terraform runs, so the check below proves nothing."
    }
    precondition {
      condition     = data.external.write.result.other == "no"
      error_message = "A program that Terraform started created a file in the workspace, outside the checkout Terraform runs."
    }
    precondition {
      condition     = can(file(local.readable))
      error_message = "Terraform code cannot read the workspace outside the checkout it runs."
    }
    precondition {
      condition     = data.external.run.result.ran == "yes"
      error_message = "A program that Terraform started cannot run a program in the workspace outside the checkout it runs."
    }
  }
}
