# DevOps Gurus - WordPress Blog Infrastructure on Hetzner Cloud

Production-ready WordPress blog infrastructure deployed on Hetzner Cloud using Terraform. This setup includes automated installation, security hardening, SSL certificates, and daily backups.

## Features

### Infrastructure
- **Server**: Hetzner Cloud CX23 (4 vCPU, 16GB RAM, 160GB NVMe SSD)
- **Network**: Private network with firewall protection
- **Storage**: Additional 50GB volume for data persistence
- **Location**: Configurable (default: Nuremberg, Germany)

### WordPress Stack
- **Web Server**: Nginx with optimized configuration
- **PHP**: PHP 8.1-FPM with performance tuning
- **Database**: MariaDB with security hardening
- **SSL/TLS**: Automatic Let's Encrypt certificates
- **Caching**: WP Super Cache plugin pre-installed

### Security Features
- UFW firewall (ports 22, 80, 443 only)
- Fail2ban for intrusion prevention
- SSH hardening (key-based auth only)
- Automatic security updates
- Wordfence Security plugin
- Database security hardening
- Security headers configured

### Pre-installed Plugins
- **Wordfence Security**: WordPress security and firewall
- **WP Super Cache**: Caching for better performance
- **Yoast SEO**: SEO optimization
- **Akismet**: Anti-spam protection
- **Contact Form 7**: Contact forms
- **Jetpack**: WordPress.com features

### Pre-installed Theme
- **Astra**: Fast, lightweight, and customizable theme

### Backup & Maintenance
- Daily automated backups (files + database)
- 7-day backup retention
- Automatic WordPress core updates
- Automatic plugin updates

## Prerequisites

Before you begin, ensure you have:

1. **Hetzner Cloud Account**
   - Sign up at https://www.hetzner.com/cloud
   - Generate an API token from the Hetzner Cloud Console

2. **Domain Name**
   - Domain: `devopsgurus.cloud`
   - Access to DNS management

3. **SSH Key Pair**
   ```bash
   ssh-keygen -t rsa -b 4096 -C "your-email@example.com" -f ~/.ssh/devopsgurus_rsa
   ```

4. **Terraform**
   - Install Terraform: https://www.terraform.io/downloads
   ```bash
   # On macOS
   brew install terraform

   # On Ubuntu/Debian
   wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
   echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
   sudo apt update && sudo apt install terraform
   ```

## Quick Start

### 1. Clone and Configure

```bash
# Clone the repository
git clone <your-repo-url>
cd devopsgurus-wordpress

# Copy and edit the configuration file
cp terraform.tfvars.example terraform.tfvars
```

### 2. Edit Configuration

Edit `terraform.tfvars` with your details:

```hcl
# Hetzner Cloud API token
hcloud_token = "your-actual-token-here"

# Your SSH public key
ssh_public_key = "ssh-rsa AAAAB3NzaC1yc2E... your-actual-public-key"

# Server configuration
server_type = "cx23"
location    = "nbg1"

# Domain
domain = "devopsgurus.cloud"

# Database credentials (use strong passwords!)
db_name     = "wordpress_db"
db_user     = "wordpress_user"
db_password = "YourSecureDBPassword123!@#"

# WordPress admin credentials
wp_admin_user     = "admin"
wp_admin_password = "YourSecureAdminPassword123!@#"
wp_admin_email    = "your-email@example.com"

# Let's Encrypt email
letsencrypt_email = "your-email@example.com"
```

**Important**: Use strong, unique passwords for production!

### 3. Deploy Infrastructure

```bash
# Initialize Terraform
terraform init

# Review the deployment plan
terraform plan

# Deploy the infrastructure
terraform apply
```

Type `yes` when prompted to confirm deployment.

### 4. Configure DNS

After deployment completes, Terraform will output the server IP address. Configure your DNS:

```
A     devopsgurus.cloud          → <server-ip-from-output>
CNAME www.devopsgurus.cloud      → devopsgurus.cloud
```

DNS propagation can take 5-60 minutes.

### 5. Access Your Blog

Once DNS propagates:

- **Website**: https://devopsgurus.cloud
- **Admin Panel**: https://devopsgurus.cloud/wp-admin
- **Username**: (from terraform.tfvars)
- **Password**: (from terraform.tfvars)

## Post-Deployment

### Initial Setup

1. **Log into WordPress Admin**
   - Navigate to https://devopsgurus.cloud/wp-admin
   - Log in with your admin credentials

2. **Customize Your Blog**
   - Go to Appearance → Themes to customize Astra theme
   - Go to Settings → General to set site title and tagline
   - Go to Settings → Permalinks (already configured to SEO-friendly)

3. **Configure Plugins**
   - **Wordfence**: Complete the initial security scan
   - **Yoast SEO**: Run the configuration wizard
   - **Akismet**: Activate with your API key
   - **WP Super Cache**: Already configured, review settings if needed

4. **Create Your First Post**
   - Go to Posts → Add New
   - Write your first blog post!

### SSH Access

```bash
# Connect to your server
ssh root@<server-ip>

# View installation logs
cat /root/installation-info.txt

# Check service status
systemctl status nginx
systemctl status mariadb
systemctl status php8.1-fpm
```

## Management

### Backups

Backups run automatically daily at 2 AM UTC:

```bash
# View backups
ls -lh /var/backups/wordpress/

# Manual backup
/root/setup-backup.sh

# Restore from backup
# 1. Restore files
cd /var/www
tar -xzf /var/backups/wordpress/wordpress-files-YYYYMMDD-HHMMSS.tar.gz

# 2. Restore database
gunzip < /var/backups/wordpress/wordpress-db-YYYYMMDD-HHMMSS.sql.gz | mysql -u wordpress_user -p wordpress_db
```

### WordPress Management with WP-CLI

```bash
# Update WordPress core
cd /var/www/wordpress
sudo -u www-data wp core update

# Update all plugins
sudo -u www-data wp plugin update --all

# Update all themes
sudo -u www-data wp theme update --all

# List users
sudo -u www-data wp user list

# Create a new admin user
sudo -u www-data wp user create newadmin admin@example.com --role=administrator

# Install a new plugin
sudo -u www-data wp plugin install plugin-name --activate

# Install a new theme
sudo -u www-data wp theme install theme-name --activate
```

### Security

```bash
# Check firewall status
ufw status verbose

# Check fail2ban status
fail2ban-client status

# View fail2ban bans
fail2ban-client status sshd

# Check SSL certificate status
certbot certificates

# Renew SSL certificate (automatic, but can be done manually)
certbot renew

# View security logs
tail -f /var/log/fail2ban.log
tail -f /var/log/nginx/wordpress-error.log
```

### Performance Monitoring

```bash
# Check system resources
htop

# Check disk usage
df -h

# Check WordPress cache
ls -lh /var/www/wordpress/wp-content/cache/

# Clear WordPress cache
sudo -u www-data wp cache flush

# Check Nginx logs
tail -f /var/log/nginx/wordpress-access.log
```

## Maintenance Tasks

### Weekly
- Review Wordfence security scan results
- Check backup logs: `cat /var/log/wordpress-backup.log`
- Review fail2ban bans: `fail2ban-client status`

### Monthly
- Review and update plugins via WordPress admin
- Check disk space: `df -h`
- Review access logs for unusual activity

### Quarterly
- Review and update themes
- Audit user accounts
- Review and optimize database

## Troubleshooting

### WordPress won't load

```bash
# Check Nginx
systemctl status nginx
nginx -t

# Check PHP-FPM
systemctl status php8.1-fpm

# Check error logs
tail -50 /var/log/nginx/wordpress-error.log
```

### Database connection error

```bash
# Check MariaDB
systemctl status mariadb

# Test database connection
mysql -u wordpress_user -p wordpress_db

# Check WordPress configuration
cat /var/www/wordpress/wp-config.php
```

### SSL certificate issues

```bash
# Check certificate status
certbot certificates

# Manually renew
certbot renew --nginx

# Test renewal
certbot renew --dry-run
```

### Out of disk space

```bash
# Check disk usage
df -h
du -sh /var/www/wordpress/*
du -sh /var/backups/wordpress/*

# Clean old backups manually
find /var/backups/wordpress -name "wordpress-*" -mtime +7 -delete

# Clean old logs
journalctl --vacuum-time=7d
```

## Scaling & Optimization

### Add More Storage

```bash
# In terraform.tfvars, increase volume_size
volume_size = 100  # Change from 50 to 100

# Apply changes
terraform apply

# SSH to server and resize filesystem
resize2fs /dev/sdb
```

### Upgrade Server Type

```bash
# In terraform.tfvars, change server_type
server_type = "cx33"  # 8 vCPU, 32GB RAM

# Apply changes (will require server restart)
terraform apply
```

### Add CDN

Consider adding Cloudflare or another CDN:
1. Sign up for Cloudflare
2. Add your domain
3. Update nameservers
4. Enable Cloudflare proxy (orange cloud)

### Database Optimization

```bash
# Optimize database tables
sudo -u www-data wp db optimize

# Repair database
sudo -u www-data wp db repair

# Clean revisions and spam
sudo -u www-data wp post delete --force $(wp post list --post_type='revision' --format=ids)
sudo -u www-data wp comment delete --force $(wp comment list --status=spam --format=ids)
```

## Destroying Infrastructure

If you need to destroy the infrastructure:

```bash
# Review what will be destroyed
terraform plan -destroy

# Destroy all resources
terraform destroy
```

**Warning**: This will permanently delete your server and all data!

## Cost Estimation

| Resource | Specification | Monthly Cost (EUR) |
|----------|--------------|-------------------|
| CX23 Server | 4 vCPU, 16GB RAM | ~€13.90 |
| 50GB Volume | SSD Storage | ~€2.40 |
| Traffic | 20TB included | €0.00 |
| **Total** | | **~€16.30/month** |

## Security Best Practices

1. **Change default admin username** from "admin" to something unique
2. **Use strong passwords** (minimum 16 characters, mixed case, numbers, symbols)
3. **Enable 2FA** via Wordfence or another plugin
4. **Regular updates** - keep WordPress, themes, and plugins updated
5. **Monitor logs** regularly for suspicious activity
6. **Backup regularly** - verify backups are working
7. **Limit login attempts** - already configured via fail2ban
8. **Use SSH keys only** - already configured, no password auth

## Support & Resources

- **Hetzner Cloud Docs**: https://docs.hetzner.com/cloud/
- **WordPress Docs**: https://wordpress.org/support/
- **WP-CLI Docs**: https://wp-cli.org/
- **Terraform Hetzner Provider**: https://registry.terraform.io/providers/hetznercloud/hcloud/

## License

This infrastructure code is provided as-is for personal use.

## Contributing

Contributions are welcome! Please feel free to submit issues or pull requests.

---

**Happy Blogging!** 🚀

Your DevOps Gurus technical blog is now running on a secure, scalable, and production-ready infrastructure.
