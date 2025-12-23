terraform {
  required_providers {
    hcloud = {
      source  = "hetznercloud/hcloud"
      version = "~> 1.45"
    }
  }
  required_version = ">= 1.0"
}

provider "hcloud" {
  token = var.hcloud_token
}

# SSH Key
resource "hcloud_ssh_key" "default" {
  name       = "wordpress-blog-key"
  public_key = var.ssh_public_key
}

# Firewall
resource "hcloud_firewall" "wordpress" {
  name = "wordpress-firewall"

  # SSH
  rule {
    direction = "in"
    protocol  = "tcp"
    port      = "22"
    source_ips = [
      "0.0.0.0/0",
      "::/0"
    ]
  }

  # HTTP
  rule {
    direction = "in"
    protocol  = "tcp"
    port      = "80"
    source_ips = [
      "0.0.0.0/0",
      "::/0"
    ]
  }

  # HTTPS
  rule {
    direction = "in"
    protocol  = "tcp"
    port      = "443"
    source_ips = [
      "0.0.0.0/0",
      "::/0"
    ]
  }

  # ICMP (ping)
  rule {
    direction = "in"
    protocol  = "icmp"
    source_ips = [
      "0.0.0.0/0",
      "::/0"
    ]
  }
}

# Network (optional but recommended for production)
resource "hcloud_network" "wordpress_network" {
  name     = "wordpress-network"
  ip_range = "10.0.0.0/16"
}

resource "hcloud_network_subnet" "wordpress_subnet" {
  network_id   = hcloud_network.wordpress_network.id
  type         = "cloud"
  network_zone = "eu-central"
  ip_range     = "10.0.1.0/24"
}

# Server
resource "hcloud_server" "wordpress" {
  name        = "wordpress-blog-server"
  server_type = var.server_type
  image       = "ubuntu-22.04"
  location    = var.location
  ssh_keys    = [hcloud_ssh_key.default.id]
  firewall_ids = [hcloud_firewall.wordpress.id]

  user_data = templatefile("${path.module}/cloud-init.yaml", {
    domain           = var.domain
    db_name          = var.db_name
    db_user          = var.db_user
    db_password      = var.db_password
    wp_admin_user    = var.wp_admin_user
    wp_admin_password = var.wp_admin_password
    wp_admin_email   = var.wp_admin_email
    letsencrypt_email = var.letsencrypt_email
  })

  labels = {
    type = "wordpress"
    env  = "production"
  }

  public_net {
    ipv4_enabled = true
    ipv6_enabled = true
  }

  network {
    network_id = hcloud_network.wordpress_network.id
    ip         = "10.0.1.2"
  }

  depends_on = [
    hcloud_network_subnet.wordpress_subnet
  ]
}

# Volume for WordPress data (optional but recommended for production)
resource "hcloud_volume" "wordpress_data" {
  name      = "wordpress-data-volume"
  size      = var.volume_size
  location  = var.location
  format    = "ext4"
}

resource "hcloud_volume_attachment" "wordpress_data" {
  volume_id = hcloud_volume.wordpress_data.id
  server_id = hcloud_server.wordpress.id
  automount = false
}
