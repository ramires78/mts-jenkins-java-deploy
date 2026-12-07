# беру образ убунты из каталога мтс
data "mws_compute_image" "ubuntu" {
  project = "mws-ubuntu"
  image   = "mws-ubuntu-2404-lts-v20260916"
}

# создаю диск для сборочной виртуалки
resource "mws_compute_disk" "build" {
  disk      = "jenkins-build-disk"
  disk_type = "diskTypes/nbs-pl2"
  iops      = 1000
  size      = "20GB"

  source = {
    image = data.mws_compute_image.ubuntu.metadata.id
  }
}

# создаю виртуалку для сборки джавы
resource "mws_compute_virtual_machine" "build" {
  virtual_machine = "jenkins-build"
  vm_type         = "vmTypes/base-2-4"

  hardware = {
    power = "ON"
  }

  # настраиваю пользователя и ключ ssh
  os = {
    metadata = {
      attributes = {
        user-data = templatefile("user.yaml", {
          ssh_key = file("~/.ssh/id_ed25519.pub")
        })
      }
    }
  }

  # подключаю загрузочный диск
  storage = {
    disks = [
      {
        name = "boot"
        boot = true
        disk = {
          ref = mws_compute_disk.build.metadata.id
        }
      }
    ]
  }

  # подключаю виртуалку к нашей сети
  network = {
    network_interfaces = [
      {
        name    = "eth0"
        primary = true
        addresses = [
          {
            address = {
              spec = {
                subnet = "vpc/projects/project-ramires/networks/jenkins-network/subnets/jenkins-subnet"
              }
            }
            one_to_one_nat = {
              external = {
                address = {
                  spec = {}
                }
              }
            }
          }
        ]
      }
    ]
  }
}

# создаю диск для stage
resource "mws_compute_disk" "stage" {
  disk      = "jenkins-stage-disk"
  disk_type = "diskTypes/nbs-pl2"
  iops      = 1000
  size      = "20GB"

  source = {
    image = data.mws_compute_image.ubuntu.metadata.id
  }
}

# создаю виртуалку для запуска приложения
resource "mws_compute_virtual_machine" "stage" {
  virtual_machine = "jenkins-stage"
  vm_type         = "vmTypes/base-2-4"

  hardware = {
    power = "ON"
  }

  # настраиваю пользователя и ключ ssh
  os = {
    metadata = {
      attributes = {
        user-data = templatefile("user.yaml", {
          ssh_key = file("~/.ssh/id_ed25519.pub")
        })
      }
    }
  }

  # подключаю загрузочный диск
  storage = {
    disks = [
      {
        name = "boot"
        boot = true
        disk = {
          ref = mws_compute_disk.stage.metadata.id
        }
      }
    ]
  }

  # подключаю виртуалку к нашей сети
  network = {
    network_interfaces = [
      {
        name    = "eth0"
        primary = true
        addresses = [
          {
            address = {
              spec = {
                subnet = "vpc/projects/project-ramires/networks/jenkins-network/subnets/jenkins-subnet"
              }
            }
            one_to_one_nat = {
              external = {
                address = {
                  spec = {}
                }
              }
            }
          }
        ]
      }
    ]
  }
}
