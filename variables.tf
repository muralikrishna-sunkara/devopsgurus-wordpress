variable "hcloud_token" {
  description = "Hetzner Cloud API Token"
  type        = string
  sensitive   = true
}

variable "ssh_public_key" {
  description = "SSH public key for server access"
  type        = string
}

variable "server_type" {
  description = "Hetzner Cloud server type"
  type        = string
  default     = "cx23"
}

variable "location" {
  description = "Server location"
  type        = string
  default     = "nbg1" # Nuremberg
}

variable "domain" {
  description = "Domain name for the blog"
  type        = string
  default     = "devopsgurus.cloud"
}

variable "db_name" {
  description = "WordPress database name"
  type        = string
  default     = "wordpress_db"
}

variable "db_user" {
  description = "WordPress database user"
  type        = string
  default     = "wordpress_user"
}

variable "db_password" {
  description = "WordPress database password"
  type        = string
  sensitive   = true
}

variable "wp_admin_user" {
  description = "WordPress admin username"
  type        = string
  default     = "admin"
}

variable "wp_admin_password" {
  description = "WordPress admin password"
  type        = string
  sensitive   = true
}

variable "wp_admin_email" {
  description = "WordPress admin email"
  type        = string
}

variable "letsencrypt_email" {
  description = "Email for Let's Encrypt SSL certificates"
  type        = string
}

variable "volume_size" {
  description = "Size of the data volume in GB"
  type        = number
  default     = 50
}
