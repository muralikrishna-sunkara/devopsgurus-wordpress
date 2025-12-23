output "server_ip" {
  description = "Public IP address of the WordPress server"
  value       = hcloud_server.wordpress.ipv4_address
}

output "server_ipv6" {
  description = "IPv6 address of the WordPress server"
  value       = hcloud_server.wordpress.ipv6_address
}

output "server_name" {
  description = "Name of the WordPress server"
  value       = hcloud_server.wordpress.name
}

output "server_status" {
  description = "Status of the WordPress server"
  value       = hcloud_server.wordpress.status
}

output "wordpress_url" {
  description = "WordPress site URL"
  value       = "https://${var.domain}"
}

output "wordpress_admin_url" {
  description = "WordPress admin URL"
  value       = "https://${var.domain}/wp-admin"
}

output "ssh_connection" {
  description = "SSH connection command"
  value       = "ssh root@${hcloud_server.wordpress.ipv4_address}"
}

output "dns_configuration" {
  description = "DNS records to configure"
  value = {
    A_record    = "devopsgurus.cloud -> ${hcloud_server.wordpress.ipv4_address}"
    AAAA_record = "devopsgurus.cloud -> ${hcloud_server.wordpress.ipv6_address}"
    www_CNAME   = "www.devopsgurus.cloud -> devopsgurus.cloud"
  }
}
