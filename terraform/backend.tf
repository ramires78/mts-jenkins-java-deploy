# храню состояние терраформа на сервере дженкинс
terraform {
  backend "local" {
    path = "/var/lib/jenkins/terraform/terraform.tfstate"
  }
}
