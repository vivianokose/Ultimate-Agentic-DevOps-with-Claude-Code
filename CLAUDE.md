# CLAUDE.md — Ultimate Agentic DevOps with Claude Code

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Static HTML/CSS portfolio website deployed to AWS using S3 and
CloudFront. Infrastructure is provisioned with Terraform. CI/CD is
handled via GitHub Actions. No JavaScript frameworks used.

## Architecture
- /assignments/   — one folder per course assignment
- /terraform/     — all Terraform configuration files (.tf)
- /scripts/       — shell scripts for automation tasks
- /docs/          — project documentation and notes
- CLAUDE.md       — this file; Claude's project briefing

## Conventions
- No JavaScript allowed in this project
- No JavaScript frameworks (no React, Vue, Angular, etc.)
- Mobile-first CSS approach for all styling
- All images stored in images/ directory
- Terraform files must include comments explaining each resource
- AWS region: af-south-1 (Cape Town) for all resources
- All shell scripts must be POSIX-compliant

## Common Commands
terraform init    # initialise Terraform working directory
terraform plan    # preview infrastructure changes
terraform apply   # apply infrastructure changes
docker build .    # build Docker image from Dockerfile
docker run        # run a container

## File Structure

- `index.html` — Single-page portfolio (navbar, hero, about, services, courses, books, community, contact, footer)
- `style.css` — All styles for the site
- `privacy.html` / `terms.html` — Legal pages linked from the footer
- `images/` — Local image assets (logo, profile, signature, book covers, hero banner)

## DMI Deployment Context

Students deploy this site with Nginx on Ubuntu:

```bash
# Install Nginx
sudo apt update && sudo apt install nginx -y

# Copy files to web root
sudo cp -r * /var/www/html/

# Verify site is live
curl http://localhost
```

## Ownership Proof Requirement

Every student must add a deployment attribution line in the footer (`index.html`, inside `.footer-bottom`):

```html
<p><strong>Deployed by:</strong> DMI Cohort N | Full Name | Group N | Week 1 | DD-MM-YYYY</p>
```

This line must appear alongside the existing copyright line and be visible in the browser.

## Navbar & Sections

The page uses anchor-based navigation (`#home`, `#about`, `#services`, `#courses`, `#book`, `#community`, `#contact`). There is no JavaScript routing — smooth scrolling and the mobile hamburger menu are handled by inline JS functions (`goToSection()`, `toggleMenu()`) at the bottom of `index.html`. Font Awesome 6.5 is loaded via CDN for all icons.
