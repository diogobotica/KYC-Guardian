variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "tags" {
  type = map(string)
}

variable "subnet_id" {
  type = string
}

variable "mgmt_subnet_id" {
  type = string
}

variable "aks_subnet_id" {
  type = string
}
