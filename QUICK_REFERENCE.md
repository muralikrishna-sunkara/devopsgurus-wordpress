# Quick Reference Guide

Essential commands and information for managing your WordPress blog infrastructure.

## Terraform Commands

```bash
# Initialize
make init

# Preview changes
make plan

# Deploy
make apply

# Destroy everything
make destroy

# Show outputs
make output
```

## Server Access

```bash
# SSH to server
make ssh

# Or directly
ssh root@$(terraform output -raw server_ip)

# View installation logs
make logs
```

## WordPress Management

```bash
# SSH to server first
ssh root@YOUR_SERVER_IP

# Update WordPress
cd /var/www/wordpress
sudo -u www-data wp core update
sudo -u www-data wp plugin update --all
sudo -u www-data wp theme update --all

# Or use make command
make update-wordpress

# Create new admin user
sudo -u www-data wp user create username email@example.com --role=administrator

# Reset password
sudo -u www-data wp user update username --user_pass=NewPassword

# List plugins
sudo -u www-data wp plugin list

# Install plugin
sudo -u www-data wp plugin install plugin-name --activate

# Flush cache
sudo -u www-data wp cache flush
```

## Backup & Restore

```bash
# Manual backup
make backup

# List backups
ssh root@SERVER_IP "ls -lh /var/backups/wordpress/"

# Restore files
cd /var/www
tar -xzf /var/backups/wordpress/wordpress-files-YYYYMMDD-HHMMSS.tar.gz

# Restore database
gunzip < /var/backups/wordpress/wordpress-db-YYYYMMDD-HHMMSS.sql.gz | \
  mysql -u wordpress_user -p wordpress_db
```

## Service Management

```bash
# Check status
make status

# Restart services
systemctl restart nginx
systemctl restart php8.1-fpm
systemctl restart mariadb

# View logs
tail -f /var/log/nginx/wordpress-error.log
tail -f /var/log/nginx/wordpress-access.log
journalctl -u nginx -f
```

## Security

```bash
# Firewall status
ufw status verbose

# Fail2ban status
fail2ban-client status
fail2ban-client status sshd

# SSL certificate
certbot certificates
certbot renew
certbot renew --dry-run
```

## Database

```bash
# Connect to database
mysql -u wordpress_user -p wordpress_db

# Optimize database
sudo -u www-data wp db optimize

# Repair database
sudo -u www-data wp db repair

# Export database
mysqldump -u wordpress_user -p wordpress_db > backup.sql
```

## Monitoring

```bash
# Disk space
df -h

# Memory usage
free -h

# CPU and processes
htop

# Network connections
ss -tulpn

# Check WordPress status
curl -I https://devopsgurus.cloud
```

## File Locations

| Item | Path |
|------|------|
| WordPress root | `/var/www/wordpress` |
| WordPress config | `/var/www/wordpress/wp-config.php` |
| Nginx config | `/etc/nginx/sites-available/wordpress` |
| PHP config | `/etc/php/8.1/fpm/php.ini` |
| Nginx logs | `/var/log/nginx/` |
| Backups | `/var/backups/wordpress/` |
| SSL certificates | `/etc/letsencrypt/live/devopsgurus.cloud/` |

## Common Tasks

### Change Domain

```bash
# SSH to server
cd /var/www/wordpress
sudo -u www-data wp option update home "https://newdomain.com"
sudo -u www-data wp option update siteurl "https://newdomain.com"
sudo -u www-data wp search-replace "devopsgurus.cloud" "newdomain.com"

# Update Nginx config
nano /etc/nginx/sites-available/wordpress
# Change server_name line
systemctl reload nginx

# Get new SSL certificate
certbot --nginx -d newdomain.com -d www.newdomain.com
```

### Increase PHP Memory

```bash
nano /etc/php/8.1/fpm/php.ini
# Change: memory_limit = 512M
systemctl restart php8.1-fpm
```

### Enable Debug Mode

```bash
nano /var/www/wordpress/wp-config.php
# Add before "That's all, stop editing!":
define('WP_DEBUG', true);
define('WP_DEBUG_LOG', true);
define('WP_DEBUG_DISPLAY', false);

# View debug log
tail -f /var/www/wordpress/wp-content/debug.log
```

### Clean Up Old Revisions

```bash
cd /var/www/wordpress
sudo -u www-data wp post delete --force $(wp post list --post_type='revision' --format=ids)
```

### Clean Up Spam Comments

```bash
cd /var/www/wordpress
sudo -u www-data wp comment delete --force $(wp comment list --status=spam --format=ids)
```

## Important URLs

| Description | URL |
|-------------|-----|
| Website | https://devopsgurus.cloud |
| Admin panel | https://devopsgurus.cloud/wp-admin |
| Hetzner Cloud | https://console.hetzner.cloud |
| WordPress.org | https://wordpress.org/support/ |
| WP-CLI Docs | https://wp-cli.org/ |

## Credentials Location

**NEVER commit these to git!**

- Hetzner API Token: In `terraform.tfvars` (gitignored)
- Database Password: In `terraform.tfvars` (gitignored)
- WordPress Admin: In `terraform.tfvars` (gitignored)
- SSH Private Key: `~/.ssh/devopsgurus_rsa` (on your local machine)

## Emergency Contacts

- Hetzner Support: https://docs.hetzner.com/
- WordPress Forums: https://wordpress.org/support/
- SSL Issues: https://letsencrypt.org/docs/

## Performance Tips

1. Enable caching (WP Super Cache already installed)
2. Optimize images before uploading
3. Use a CDN (Cloudflare recommended)
4. Minimize plugins (only use what you need)
5. Keep WordPress, themes, and plugins updated
6. Monitor with tools like Query Monitor plugin

## Security Checklist

- [ ] Change default admin username
- [ ] Enable 2FA
- [ ] Regular backups (automated daily)
- [ ] Keep WordPress updated
- [ ] Keep plugins updated
- [ ] Keep themes updated
- [ ] Review Wordfence scans weekly
- [ ] Monitor fail2ban logs
- [ ] Use strong passwords
- [ ] Limit login attempts (configured)
- [ ] SSL certificate auto-renews

## Cost Optimization

Current: ~€16.30/month (CX23 + 50GB volume)

**Reduce to ~€7.86/month:**
```hcl
# In terraform.tfvars
server_type = "cx21"  # 2 vCPU, 8GB RAM
volume_size = 20
```

**Upgrade to ~€30.30/month:**
```hcl
# In terraform.tfvars
server_type = "cx33"  # 8 vCPU, 32GB RAM
volume_size = 100
```

## Terraform State

**Important:** Terraform state file (`terraform.tfstate`) contains sensitive information.

- Never commit to git (already in `.gitignore`)
- Back up regularly to secure location
- Consider using Terraform Cloud or S3 backend for team projects

## Need Help?

1. Check README.md for detailed documentation
2. Check DEPLOYMENT.md for deployment issues
3. Review `/var/log/nginx/wordpress-error.log` on server
4. Check Hetzner status: https://status.hetzner.com/
5. WordPress support: https://wordpress.org/support/

---

**Pro Tip:** Keep this file bookmarked for quick reference!
