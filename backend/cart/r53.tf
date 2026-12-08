resource "aws_route53_record" "cart" {

    name = "*.${local.component}.backend-alb.${local.domain_name}"
    zone_id = local.zone_id
    type = "A"
  
}