# ---------------------------------------------------------------------------
# S3 Bucket — private origin for the static site
# ---------------------------------------------------------------------------
resource "aws_s3_bucket" "site" {
  bucket = "${var.project_name}-${var.environment}-origin"

  tags = {
    Project     = var.project_name
    Environment = var.environment
  }
}

# Enforce AES256 server-side encryption on all objects stored in the bucket
resource "aws_s3_bucket_server_side_encryption_configuration" "site" {
  bucket = aws_s3_bucket.site.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Block all public access — CloudFront fetches content via OAC, not public URLs
resource "aws_s3_bucket_public_access_block" "site" {
  bucket = aws_s3_bucket.site.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# ---------------------------------------------------------------------------
# CloudFront Origin Access Control (OAC)
# OAC replaces the legacy Origin Access Identity (OAI) — it uses SigV4 signing
# ---------------------------------------------------------------------------
resource "aws_cloudfront_origin_access_control" "site" {
  name                              = "${var.project_name}-${var.environment}-oac"
  description                       = "OAC for ${var.project_name} ${var.environment}"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# ---------------------------------------------------------------------------
# S3 Bucket Policy — allow CloudFront (via OAC) to read objects
# ---------------------------------------------------------------------------
data "aws_caller_identity" "current" {}

resource "aws_s3_bucket_policy" "site" {
  bucket = aws_s3_bucket.site.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowCloudFrontServicePrincipal"
        Effect = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action   = "s3:GetObject"
        Resource = "${aws_s3_bucket.site.arn}/*"
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = aws_cloudfront_distribution.site.arn
          }
        }
      }
    ]
  })
}

# ---------------------------------------------------------------------------
# CloudFront Distribution
# ---------------------------------------------------------------------------
resource "aws_cloudfront_distribution" "site" {
  enabled             = true
  is_ipv6_enabled     = true
  default_root_object = "index.html"
  comment             = "${var.project_name} ${var.environment} distribution"

  # Price class PriceClass_200 covers North America, Europe, Africa, and the
  # Middle East — appropriate for the af-south-1 (Cape Town) deployment
  price_class = "PriceClass_200"

  # S3 origin — identified by the bucket's regional domain name
  origin {
    domain_name              = aws_s3_bucket.site.bucket_regional_domain_name
    origin_id                = "s3-${aws_s3_bucket.site.bucket}"
    origin_access_control_id = aws_cloudfront_origin_access_control.site.id
  }

  # Default cache behavior — serve all content via HTTPS only
  default_cache_behavior {
    target_origin_id       = "s3-${aws_s3_bucket.site.bucket}"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    compress               = true

    # AWS Managed policy: CachingOptimized
    # Cache-Control headers from S3 objects control TTLs automatically
    cache_policy_id = "658327ea-f89d-4fab-a63d-7e88639e58f6"
  }

  # Serve /index.html with a 200 status for any 404 — supports SPA-style routing
  custom_error_response {
    error_code            = 404
    response_code         = 200
    response_page_path    = "/index.html"
    error_caching_min_ttl = 10
  }

  # Geographic restrictions — none by default
  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  # TLS certificate — use CloudFront's default certificate when no custom domain
  viewer_certificate {
    cloudfront_default_certificate = true
  }

  tags = {
    Project     = var.project_name
    Environment = var.environment
  }
}
