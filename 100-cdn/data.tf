
data "aws_route53_zone" "zone_id" {

    name = "anilkumarpatnana.online"
    private_zone = false
}

data "aws_acm_certificate" "main" {
  domain      = "anilkumarpatnana.online"
  statuses    = ["ISSUED"]
  most_recent = true
}

data "aws_cloudfront_cache_policy" "caching_disabled" {
  name = "Managed-CachingDisabled"
}

data "aws_cloudfront_cache_policy" "caching_optimized" {
  name = "Managed-CachingOptimized"
}


