variable "region" {
  type    = string
  default = "ap-south-1"
}

variable "project" {
  type    = string
  default = "cloud-monitoring"
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "alert_email" {
  type = string
}