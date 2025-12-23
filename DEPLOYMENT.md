# Deployment Guide

This guide will walk you through deploying your WordPress blog infrastructure step-by-step.

## Pre-Deployment Checklist

- [ ] Hetzner Cloud account created
- [ ] Hetzner Cloud API token generated
- [ ] SSH key pair generated
- [ ] Domain name acquired (devopsgurus.cloud)
- [ ] Terraform installed
- [ ] Strong passwords prepared for database and WordPress admin

## Step-by-Step Deployment

### Step 1: Prepare Hetzner Cloud

1. Sign up at https://www.hetzner.com/cloud
2. Go to Security → API Tokens
3. Click "Generate API Token"
4. Give it a name (e.g., "terraform-wordpress")
5. Copy the token (save it securely)

### Step 2: Generate SSH Key

```bash
ssh-keygen -t rsa -b 4096 -C "admin@devopsgurus.cloud" -f ~/.ssh/devopsgurus_rsa
```

When prompted:
- Enter a secure passphrase (recommended)
- This creates two files:
  - `~/.ssh/devopsgurus_rsa` (private key - keep secure!)
  - `~/.ssh/devopsgurus_rsa.pub` (public key - will be deployed)

Get your public key:
```bash
cat ~/.ssh/devopsgurus_rsa.pub
```

### Step 3: Configure Terraform

```bash
# Copy example configuration
cp terraform.tfvars.example terraform.tfvars

# Edit with your favorite editor
nano terraform.tfvars
# or
vim terraform.tfvars
```

Fill in your details:

```hcl
# Paste your Hetzner Cloud API token
hcloud_token = "your-actual-hetzner-token-here"

# Paste your SSH public key (entire line from devopsgurus_rsa.pub)
ssh_public_key = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQC..."

# Server settings (can keep defaults)
server_type = "cx23"
location    = "nbg1"

# Domain (should match your actual domain)
domain = "devopsgurus.cloud"

# Database settings
db_name     = "wordpress_db"
db_user     = "wordpress_user"
db_password = "CREATE_A_STRONG_PASSWORD_HERE_123!@#"

# WordPress admin settings
wp_admin_user     = "admin"  # Change from "admin" for better security
wp_admin_password = "CREATE_A_STRONG_PASSWORD_HERE_456!@#"
wp_admin_email    = "your-real-email@example.com"

# Let's Encrypt (for SSL certificates)
letsencrypt_email = "your-real-email@example.com"

# Storage
volume_size = 50
```

**Security Tips:**
- Use different strong passwords for `db_password` and `wp_admin_password`
- Passwords should be at least 16 characters
- Include uppercase, lowercase, numbers, and symbols
- Don't use common words or patterns
- Consider using a password manager to generate these

### Step 4: Initialize Terraform

```bash
# Initialize Terraform (downloads required providers)
terraform init
```

Expected output:
```
Initializing the backend...
Initializing provider plugins...
- Finding hetznercloud/hcloud versions matching "~> 1.45"...
- Installing hetznercloud/hcloud v1.45.0...
Terraform has been successfully initialized!
```

### Step 5: Review Deployment Plan

```bash
# See what Terraform will create
terraform plan
```

Review the plan carefully. You should see:
- 1 SSH key resource
- 1 Firewall resource
- 1 Network resource
- 1 Network subnet resource
- 1 Server resource (cx23)
- 1 Volume resource (50GB)
- 1 Volume attachment resource

### Step 6: Deploy Infrastructure

```bash
# Deploy everything
terraform apply
```

- Type `yes` when prompted
- Deployment takes approximately 5-10 minutes
- WordPress installation happens automatically via cloud-init

Expected output:
```
Apply complete! Resources: 7 added, 0 changed, 0 destroyed.

Outputs:

dns_configuration = {
  "A_record" = "devopsgurus.cloud -> 123.45.67.89"
  "AAAA_record" = "devopsgurus.cloud -> 2a01:4f8:..."
  "www_CNAME" = "www.devopsgurus.cloud -> devopsgurus.cloud"
}
server_ip = "123.45.67.89"
server_name = "wordpress-blog-server"
server_status = "running"
ssh_connection = "ssh root@123.45.67.89"
wordpress_admin_url = "https://devopsgurus.cloud/wp-admin"
wordpress_url = "https://devopsgurus.cloud"
```

### Step 7: Configure DNS

Configure your domain's DNS records with the IP address from the output:

#### At your domain registrar or DNS provider:

1. **A Record** (required)
   ```
   Type: A
   Name: @
   Value: 123.45.67.89  (use your actual IP)
   TTL: 300
   ```

2. **AAAA Record** (recommended for IPv6)
   ```
   Type: AAAA
   Name: @
   Value: 2a01:4f8:...  (use your actual IPv6)
   TTL: 300
   ```

3. **CNAME Record** (for www subdomain)
   ```
   Type: CNAME
   Name: www
   Value: devopsgurus.cloud
   TTL: 300
   ```

#### Popular DNS providers:

**Cloudflare:**
1. Log into Cloudflare Dashboard
2. Select your domain
3. Go to DNS → Records
4. Add the A record (initially with gray cloud/DNS only)
5. Add the CNAME record

**Namecheap:**
1. Log into Namecheap
2. Domain List → Manage → Advanced DNS
3. Add the records

**GoDaddy:**
1. Log into GoDaddy
2. My Products → DNS → Manage Zones
3. Add the records

### Step 8: Wait for DNS Propagation

DNS propagation typically takes 5-60 minutes.

Check DNS propagation:
```bash
# Check if DNS is propagated
dig devopsgurus.cloud

# Or use online tools
# https://dnschecker.org
# https://www.whatsmydns.net
```

### Step 9: Verify Installation

SSH into your server:
```bash
# Use the IP address from terraform output
ssh root@123.45.67.89

# View installation info
cat /root/installation-info.txt

# Check services are running
systemctl status nginx
systemctl status mariadb
systemctl status php8.1-fpm

# Check SSL certificate (may fail initially until DNS propagates)
certbot certificates
```

### Step 10: Access WordPress

Once DNS propagates:

1. **Visit your website**: https://devopsgurus.cloud
   - Should show WordPress with Astra theme
   - Should have valid SSL certificate (green padlock)

2. **Log into admin panel**: https://devopsgurus.cloud/wp-admin
   - Username: (from your terraform.tfvars)
   - Password: (from your terraform.tfvars)

### Step 11: Initial WordPress Configuration

1. **Update Site Info**
   - Settings → General
   - Update "Site Title" and "Tagline"
   - Confirm WordPress Address and Site Address show HTTPS

2. **Configure Theme**
   - Appearance → Customize
   - Set up your colors, fonts, and layout
   - Add a logo if you have one

3. **Configure Plugins**

   **Wordfence Security:**
   - Go to Wordfence → Dashboard
   - Run first security scan
   - Review and fix any issues

   **Yoast SEO:**
   - Go to SEO → General
   - Run configuration wizard
   - Set up social profiles

   **Akismet Anti-Spam:**
   - Get API key from https://akismet.com
   - Enter in Akismet settings

   **WP Super Cache:**
   - Already configured
   - Test cache is working

4. **Create Your First Post**
   - Posts → Add New
   - Write your first blog post
   - Add featured image
   - Set categories and tags
   - Publish!

5. **Set Up Pages**
   - Pages → Add New
   - Create essential pages:
     - About
     - Contact
     - Privacy Policy
   - Settings → Reading → Set a static front page (optional)

## Post-Deployment Security

### Change Default Admin Username

```bash
# SSH to server
ssh root@YOUR_SERVER_IP

# Create new admin user
cd /var/www/wordpress
sudo -u www-data wp user create yourusername your@email.com --role=administrator --user_pass=YourStrongPassword

# Delete old admin user (assign posts to new user)
sudo -u www-data wp user delete admin --reassign=yourusername
```

### Enable Two-Factor Authentication

1. Install "Two Factor Authentication" plugin
2. Go to Users → Your Profile
3. Enable 2FA with your phone

### Regular Maintenance Schedule

- **Daily**: Automatic backups (configured)
- **Weekly**: Check Wordfence scan results
- **Monthly**: Update plugins and themes
- **Quarterly**: Review user accounts and permissions

## Troubleshooting

### SSL Certificate Failed

If SSL certificate installation failed:

```bash
# SSH to server
ssh root@YOUR_SERVER_IP

# Manually install certificate
certbot --nginx -d devopsgurus.cloud -d www.devopsgurus.cloud

# Update WordPress URLs
cd /var/www/wordpress
sudo -u www-data wp option update home "https://devopsgurus.cloud"
sudo -u www-data wp option update siteurl "https://devopsgurus.cloud"
```

### Website Not Loading

1. Check DNS is propagated: `dig devopsgurus.cloud`
2. Check server is running: `terraform output server_status`
3. SSH and check services:
   ```bash
   systemctl status nginx
   systemctl status php8.1-fpm
   systemctl status mariadb
   ```

### Can't Log In to WordPress

1. Reset password via SSH:
   ```bash
   ssh root@YOUR_SERVER_IP
   cd /var/www/wordpress
   sudo -u www-data wp user update admin --user_pass=NewPassword123
   ```

## Cost Management

Your monthly cost will be approximately €16.30 (~$18 USD):
- Server (CX23): ~€13.90/month
- Volume (50GB): ~€2.40/month
- Traffic: Free (20TB included)

To reduce costs:
- Downgrade to CX21 (2 vCPU, 8GB RAM) - ~€6.90/month
- Reduce volume size to 20GB - ~€0.96/month

To upgrade:
- Upgrade to CX33 (8 vCPU, 32GB RAM) - ~€27.90/month
- Increase volume size as needed

## Next Steps

1. **Content Creation**
   - Start writing blog posts regularly
   - Add images and media
   - Set up categories and tags

2. **SEO Optimization**
   - Configure Yoast SEO settings
   - Submit sitemap to Google Search Console
   - Set up Google Analytics

3. **Social Media**
   - Share your blog posts
   - Set up social media profiles
   - Use Jetpack for auto-sharing

4. **Email Newsletter**
   - Consider Mailchimp or similar
   - Add newsletter signup form

5. **Monitoring**
   - Set up UptimeRobot or similar
   - Configure email alerts
   - Monitor traffic with Google Analytics

## Support

If you encounter issues:

1. Check the main README.md troubleshooting section
2. Review logs: `/var/log/nginx/wordpress-error.log`
3. Check Hetzner Cloud status: https://status.hetzner.com/
4. WordPress forums: https://wordpress.org/support/

---

Congratulations! Your WordPress blog is now live and ready for the world! 🎉
