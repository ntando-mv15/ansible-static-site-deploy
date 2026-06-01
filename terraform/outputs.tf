
# Public IP of every EC2 instance, labelled by role name

output "public_ips" {
  description = "Public IP address for each EC2 instance, keyed by role name"
  value = {
    for i, role in var.vm_roles :
    role => aws_instance.main[i].public_ip
  }
}

# Ready-to-use SSH commands for each instance

output "ssh_commands" {
  description = "Ready-to-use SSH commands for each EC2 instance"
  value = {
    for i, role in var.vm_roles :
    role => "ssh -i ~/.ssh/webapp-key.pem ubuntu@${aws_instance.main[i].public_ip}"
  }
}
