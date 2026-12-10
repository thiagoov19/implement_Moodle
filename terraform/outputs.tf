output "vpc_id" {
  value = module.networking.vpc_id
}

output "ec2_public_dns" {
  value = module.compute.public_dns
}

output "ec2_instance_id" {
  value = module.compute.instance_id
}

output "rds_endpoint" {
  value = module.database.rds_endpoint
}
