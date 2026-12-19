import {
  to = aws_route53_zone.site
  id = "Z09944021SF816M23RO3A"
}

resource "aws_route53_zone" "site" {
  name    = "bernybravo.com"
  comment = "HostedZone created by Route53 Registrar"
}
