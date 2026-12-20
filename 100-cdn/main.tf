resource "aws_cloudfront_distribution" "alb_cdn" {
  enabled = true
  comment = "CloudFront distribution in front of ALB"
  aliases = ["${var.project}-${var.environment}-${local.component}.${local.domain_name}"]

  origin {
    domain_name = "${var.project}-${var.environment}.${local.domain_name}"
    origin_id   = "${var.project}-${var.environment}.${local.domain_name}"

    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "https-only"
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }

  

  default_cache_behavior {
    target_origin_id       = "${var.project}-${var.environment}.${local.domain_name}"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["DELETE", "GET", "HEAD", "OPTIONS", "PATCH", "POST", "PUT"]
    cached_methods         = ["GET", "HEAD"]
    compress               = true
    cache_policy_id        = data.aws_cloudfront_cache_policy.caching_disabled.id
  }

  ordered_cache_behavior {
    path_pattern           = "/images/*"
    allowed_methods        = ["GET", "HEAD", "OPTIONS"]
    cached_methods         = ["GET", "HEAD", "OPTIONS"]
    target_origin_id       = "${var.project}-${var.environment}.${local.domain_name}"
    cache_policy_id        = data.aws_cloudfront_cache_policy.caching_optimized.id
    compress               = true
    viewer_protocol_policy = "redirect-to-https"
  }

  ordered_cache_behavior {
    path_pattern           = "/videos/*"
    allowed_methods        = ["GET", "HEAD", "OPTIONS"]
    cached_methods         = ["GET", "HEAD", "OPTIONS"]
    target_origin_id       = "${var.project}-${var.environment}.${local.domain_name}"
    cache_policy_id        = data.aws_cloudfront_cache_policy.caching_optimized.id
    compress               = true
    viewer_protocol_policy = "redirect-to-https"
  }

  ordered_cache_behavior {
    path_pattern           = "/assets/*"
    allowed_methods        = ["GET", "HEAD", "OPTIONS"]
    cached_methods         = ["GET", "HEAD", "OPTIONS"]
    target_origin_id       = "${var.project}-${var.environment}.${local.domain_name}"
    cache_policy_id        = data.aws_cloudfront_cache_policy.caching_optimized.id
    compress               = true
    viewer_protocol_policy = "redirect-to-https"
  }

  restrictions {
    geo_restriction {
      restriction_type = "whitelist"
      locations        = ["IN"]
    }
  }

  viewer_certificate {
    acm_certificate_arn      = data.aws_acm_certificate.main.arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }

  tags = merge(local.common_tags, {
    Name = local.common_name
  })
}

resource "aws_route53_record" "cdn" {
  name    = "${var.project}-${var.environment}-${local.component}.${local.domain_name}"
  type    = "A"
  zone_id = local.zone_id

  alias {
    name                   = aws_cloudfront_distribution.alb_cdn.domain_name
    zone_id                = aws_cloudfront_distribution.alb_cdn.hosted_zone_id
    evaluate_target_health = false
  }
}