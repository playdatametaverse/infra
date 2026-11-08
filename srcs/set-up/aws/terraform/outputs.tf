output "nodes" { value = local.nodes }
output "subnets" { value = { account1 = module.account1.subnet_id, account2 = module.account2.subnet_id } }
output "ansible_inventory" {
  description = "Write with terraform output -raw ansible_inventory > ../ansible/inventory/hosts.local.yml"
  value = yamlencode({
    all = {
      vars = { ansible_user = "ubuntu", ansible_port = 27, ansible_python_interpreter = "/usr/bin/python3" }
      children = {
        bastion = { hosts = { bastion-1 = { ansible_host = local.bastion.public_ip, private_ip = local.bastion.private_ip } } }
        postgresql_stack = {
          vars = {
            ansible_ssh_common_args      = "-o ProxyJump=ubuntu@${local.bastion.public_ip}:27"
            postgresql_replication_cidrs = local.peer_cidrs
          }
          children = {
            postgresql = { hosts = { for name, node in local.nodes : name => {
              ansible_host      = node.private_ip
              private_ip        = node.private_ip
              db_data_volume_id = node.data_volumes.postgres
            } } }
            etcd    = { hosts = { for name in keys(local.nodes) : name => {} } }
            haproxy = { hosts = { for name in keys(local.nodes) : name => {} } }
          }
        }
      }
    }
  })
}
