variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "project_name" {
  type    = string
  default = "moodle-challenge"
}

variable "ec2_instance_type" {
  type    = string
  default = "t3.medium"
}

variable "ec2_public_key" {
  type = string
}

variable "ssh_allowed_cidr" {
  type = string
}

variable "db_name" {
  type    = string
  default = "moodle"
}

variable "db_username" {
  type    = string
  default = "moodle"
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "instance_profile_name" {
  type    = string
  default = "LabInstanceProfile"
}

variable "repo_url" {
  type    = string
  default = "https://github.com/thiagoov19/implement_Moodle.git"
}

variable "repo_branch" {
  type    = string
  default = "feature/terraform-aws"
}
