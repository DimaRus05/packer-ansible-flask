packer {
  required_plugins {
    qemu = {
      source  = "github.com/hashicorp/qemu"
      version = "= 1.1.0"
    }
    ansible = {
      source  = "github.com/hashicorp/ansible"
      version = "= 1.1.3"
    }
  }
}

source "qemu" "ubuntu" {
  iso_url          = "https://cloud-images.ubuntu.com/releases/noble/release-20261017/ubuntu-24.04-server-cloudimg-arm64.img"
  iso_checksum     = "sha256:50e24e1fb79e89116e939d90aa7738f7af48c442fa1bc2510131e0b39c50348e"
  disk_image       = true
  format           = "qcow2"
  disk_size        = "8G"
  output_directory = "output"
  vm_name          = "pr13-flask.qcow2"

  qemu_binary     = "qemu-system-aarch64"
  machine_type    = "virt"
  accelerator     = "hvf"
  cpu_model       = "host"
  cpus            = 2
  memory          = 2048
  headless        = true
  disk_interface  = "virtio"
  net_device      = "virtio-net-pci"
  cdrom_interface = "virtio-scsi"
  qemuargs        = [["-bios", "/opt/homebrew/share/qemu/edk2-aarch64-code.fd"]]

  cd_label = "cidata"
  cd_content = {
    "meta-data" = "instance-id: pr13-image-build\nlocal-hostname: pr13-build\n"
    "user-data" = "#cloud-config\nssh_pwauth: false\nssh_authorized_keys:\n  - ${trimspace(file(".local/build-key.pub"))}\n"
  }
  ssh_username         = "ubuntu"
  ssh_private_key_file = ".local/build-key"
  ssh_timeout          = "10m"
  shutdown_command     = "sudo cloud-init clean --logs --seed --machine-id && sudo rm -f /etc/ssh/ssh_host_* /home/ubuntu/.ssh/authorized_keys /root/.ssh/authorized_keys && sudo poweroff"
}

build {
  sources = ["source.qemu.ubuntu"]
  provisioner "ansible" {
    playbook_file = "image.yml"
    user          = "ubuntu"
    use_proxy     = false
  }
}
