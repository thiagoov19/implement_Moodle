variable "project_name" {
  type = string
}

variable "public_subnet_id" {
  type = string
}

variable "ec2_security_group_id" {
  type = string
}

variable "ec2_instance_type" {
  type = string
}

variable "ec2_public_key" {
  type = string
}

variable "instance_profile_name" {
  type = string
}

variable "repo_url" {
  type = string
}

variable "repo_branch" {
  type = string
}

variable "rds_address" {
  type = string
}

variable "rds_port" {
  type = number
}

variable "db_name" {
  type = string
}

variable "db_username" {
  type = string
}

variable "db_password" {
  type      = string
  sensitive = true
}
