
variable "datadog_api_key" {
  type    = string
  default = "19669b748824d77e4961adcc12207392"
}

variable "datadog_app_key" {
  type    = string
  default = "bdcc915dbbd452f15d851ed6a368e01f977e7faa"
}

variable "datadog_api_url" {
  type    = string
  default = "https://api.us5.datadoghq.com/"
}

variable "application_name" {
  type        = string
  description = "Application Name"
  default     = "demo"
}

variable "datadog_site" {
  type        = string
  description = "Datadog Site Parameter"
  default     = "us5.datadoghq.com"
}




