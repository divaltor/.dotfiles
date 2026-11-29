# ============================================================
# Proxmox Infrastructure — main.tf
# ============================================================
# Resources match the current running state on node "divaltor-dc".
# After importing, run `tofu plan` to verify zero changes.
# ============================================================

# ─── VM: homelab (100) ──────────────────────────────────────

moved {
  from = proxmox_virtual_environment_vm.diva_lab
  to   = proxmox_virtual_environment_vm.homelab
}

import {
  to = proxmox_storage_directory.local
  id = "local"
}

locals {
  amd_gpu_vbios_path   = "/usr/share/kvm/strix-gfx1150.rom"
  amd_gpu_vbios_sha256 = "ee1aa9f76168cc9ac1318102fa60bfe72e371741877a4b83898d8d8110e3ecbf"
  proxmox_ssh_host     = regex("^https?://([^/:]+)", var.proxmox_endpoint)[0]
}

resource "terraform_data" "amd_gpu_vbios" {
  triggers_replace = {
    checksum    = local.amd_gpu_vbios_sha256
    script_hash = filesha256("${path.module}/scripts/extract_vfct_vbios.py")
  }

  provisioner "local-exec" {
    command = <<-EOT
      ssh -o BatchMode=yes -o ConnectTimeout=30 root@"$PROXMOX_SSH_HOST" \
        "python3 - --output '$VBIOS_PATH' --sha256 '$VBIOS_SHA256'" \
        < "${path.module}/scripts/extract_vfct_vbios.py"
    EOT

    environment = {
      PROXMOX_SSH_HOST = local.proxmox_ssh_host
      VBIOS_PATH       = local.amd_gpu_vbios_path
      VBIOS_SHA256     = local.amd_gpu_vbios_sha256
    }
  }
}

resource "proxmox_storage_directory" "local" {
  id      = "local"
  path    = "/var/lib/vz"
  content = ["backup", "import", "iso", "snippets", "vztmpl"]
  shared  = false
}

resource "proxmox_download_file" "debian_13_cloud_image" {
  content_type       = "import"
  datastore_id       = "local"
  file_name          = "debian-13-generic-amd64.qcow2"
  node_name          = "divaltor-dc"
  url                = "https://cloud.debian.org/images/cloud/trixie/20260601-2496/debian-13-generic-amd64-20260601-2496.qcow2"
  checksum           = "97675b27e69153002c4e13644e36200c8f9067f661dca00918c54f1cacbdb88d4bff8c0fbf5cf5d63a0397bdf0cc472d7a6372bae5281bf7ced756249c10f8a2"
  checksum_algorithm = "sha512"
}

resource "proxmox_virtual_environment_vm" "homelab" {
  node_name = "divaltor-dc"
  vm_id     = 100
  name      = "homelab"
  started   = true
  on_boot   = true

  bios    = "ovmf"
  machine = "q35"

  operating_system {
    type = "l26"
  }

  cpu {
    cores   = 24
    type    = "host"
    sockets = 1
  }

  memory {
    dedicated = 20480 # 20 GB fixed; no floating (ballooning) — balloon device intentionally absent
  }

  agent {
    enabled = true
  }

  disk {
    interface    = "scsi0"
    datastore_id = "fast-nvme"
    file_format  = "raw"
    import_from  = proxmox_download_file.debian_13_cloud_image.id
    size         = 300
    iothread     = true
    discard      = "on"
    ssd          = true
  }

  efi_disk {
    datastore_id = "fast-nvme"
    type         = "4m"
  }

  initialization {
    datastore_id = "fast-nvme"

    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }

    user_account {
      username = "root"
      keys     = [trimspace(var.ssh_public_key)]
    }
  }

  network_device {
    bridge = "vmbr0"
    model  = "virtio"
  }

  hostpci {
    device   = "hostpci0"
    mapping  = "amd-igpu"
    pcie     = true
    rom_file = "strix-gfx1150.rom"
    rombar   = true
  }

  scsi_hardware = "virtio-scsi-single"

  serial_device {}

  boot_order = ["scsi0", "net0"]

  lifecycle {
    ignore_changes = [
      disk[0].file_id, # auto-assigned by Proxmox
    ]
  }

  depends_on = [terraform_data.amd_gpu_vbios]
}

# ─── VM: opera (107) — Amp runner ────────────────────────────

resource "proxmox_virtual_environment_vm" "opera" {
  node_name   = "divaltor-dc"
  vm_id       = 107
  name        = "opera"
  description = "Dedicated Amp runner"
  started     = true
  on_boot     = true

  bios    = "ovmf"
  machine = "q35"

  operating_system {
    type = "l26"
  }

  cpu {
    cores   = 12
    type    = "host"
    sockets = 1
  }

  memory {
    dedicated = 8192
  }

  agent {
    enabled = true
  }

  disk {
    interface    = "scsi0"
    datastore_id = "fast-nvme"
    file_format  = "raw"
    import_from  = proxmox_download_file.debian_13_cloud_image.id
    size         = 400
    iothread     = true
    discard      = "on"
    ssd          = true
  }

  # Blank Btrfs /workspace disk; Ansible formats it once and mounts it.
  disk {
    interface    = "scsi1"
    datastore_id = "fast-nvme"
    file_format  = "raw"
    size         = 200
    iothread     = true
    discard      = "on"
    ssd          = true
  }

  efi_disk {
    datastore_id = "fast-nvme"
    type         = "4m"
  }

  initialization {
    datastore_id = "fast-nvme"

    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }

    user_account {
      username = "root"
      keys     = [trimspace(var.ssh_public_key)]
    }
  }

  network_device {
    bridge   = "vmbr0"
    model    = "virtio"
    firewall = false
  }

  scsi_hardware = "virtio-scsi-single"

  serial_device {}

  boot_order = ["scsi0", "net0"]

  lifecycle {
    ignore_changes = [
      disk[0].file_id,
    ]
  }
}

# ─── VM: shared (104) — NixOS 26.05 ─────────────────────────

resource "proxmox_download_file" "nixos_cloud_init_installer" {
  content_type       = "iso"
  datastore_id       = "local"
  file_name          = "nixos-cloud-init-installer-v2.6.0-x86_64.iso"
  node_name          = "divaltor-dc"
  url                = "https://github.com/AnarchoBooleanism/nixos-cloud-init-installer/releases/download/v2.6.0/nixos-cloud-init-installer-v2.6.0-x86_64.iso"
  checksum           = "f7fa6e800dd705f46e99526491cf873dc719d2c4d35fff4814687529d8abfb8a"
  checksum_algorithm = "sha256"
}

resource "proxmox_virtual_environment_vm" "shared" {
  node_name = "divaltor-dc"
  vm_id     = 104
  name      = "shared"
  started   = true
  on_boot   = true

  bios    = "ovmf"
  machine = "q35"

  operating_system {
    type = "l26"
  }

  cpu {
    cores   = 10
    type    = "host"
    sockets = 1
  }

  memory {
    dedicated = 16384
  }

  agent {
    enabled = true
  }

  disk {
    interface    = "scsi0"
    datastore_id = "fast-nvme"
    file_format  = "raw"
    size         = 160
    iothread     = true
    discard      = "on"
    ssd          = true
  }

  cdrom {
    interface = "ide0"
    file_id   = proxmox_download_file.nixos_cloud_init_installer.id
  }

  efi_disk {
    datastore_id = "fast-nvme"
    type         = "4m"
  }

  initialization {
    datastore_id = "fast-nvme"

    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }

    user_account {
      username = "root"
      keys = [
        trimspace(var.ssh_public_key),
        trimspace(var.friend_ssh_public_key),
      ]
    }
  }

  network_device {
    bridge = "vmbr0"
    model  = "virtio"
  }

  scsi_hardware = "virtio-scsi-single"

  serial_device {}

  # Before installation the empty disk falls through to the installer ISO.
  # After nixos-anywhere installs NixOS, the disk boots first.
  boot_order = ["scsi0", "ide0", "net0"]

}

# ─── LXC: smb (101) — Samba NAS container ───────────────────

resource "proxmox_download_file" "debian_13_lxc_template" {
  content_type       = "vztmpl"
  datastore_id       = "local"
  file_name          = "debian-13-standard_13.1-2_amd64.tar.zst"
  node_name          = "divaltor-dc"
  url                = "http://download.proxmox.com/images/system/debian-13-standard_13.1-2_amd64.tar.zst"
  checksum           = "5aec4ab2ac5c16c7c8ecb87bfeeb10213abe96db6b85e2463585cea492fc861d7c390b3f9c95629bf690b95e9dfe1037207fc69c0912429605f208d5cb2621f8"
  checksum_algorithm = "sha512"
}

resource "proxmox_virtual_environment_container" "smb" {
  node_name     = "divaltor-dc"
  vm_id         = 101
  started       = true
  start_on_boot = true
  unprivileged  = false

  description = "Samba file server — ZFS-backed storage via bind mount"

  operating_system {
    type             = "debian"
    template_file_id = proxmox_download_file.debian_13_lxc_template.id
  }

  cpu {
    architecture = "amd64"
    cores        = 1
  }

  console {
    enabled   = true
    tty_count = 2
    type      = "tty"
  }

  memory {
    dedicated = 512
    swap      = 256
  }

  disk {
    datastore_id = "fast-nvme"
    size         = 8
  }

  network_interface {
    name     = "eth0"
    bridge   = "vmbr0"
    firewall = false
  }

  initialization {
    hostname = "smb"

    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }

    dns {
      servers = ["1.1.1.1", "8.8.8.8"]
    }

  }

  features {
    nesting = true
  }

  # Required for Tailscale to create tailscale0 inside the LXC.
  device_passthrough {
    path = "/dev/net/tun"
  }

  # ZFS pool bind mount: /media/cold on host → /mnt/share in container
  mount_point {
    volume = "/media/cold"
    path   = "/mnt/share"
  }

  lifecycle {
    ignore_changes = [
      operating_system,  # template_file_id mismatch with state
      mount_point,       # host bind mounts are managed by Ansible without replacing the LXC
      features[0].mount, # managed outside provider
      features[0].fuse,
      features[0].keyctl,
      features[0].mknod,
    ]
  }
}

# ─── LXC: kino (102) — Plex media server ────────────────────

resource "proxmox_virtual_environment_container" "kino" {
  node_name     = "divaltor-dc"
  vm_id         = 102
  started       = true
  start_on_boot = true
  unprivileged  = false

  description = "Plex media server — ZFS-backed media via bind mounts"

  operating_system {
    type             = "debian"
    template_file_id = proxmox_download_file.debian_13_lxc_template.id
  }

  cpu {
    architecture = "amd64"
    cores        = 4
  }

  console {
    enabled   = true
    tty_count = 2
    type      = "tty"
  }

  memory {
    dedicated = 1536
    swap      = 1024
  }

  disk {
    datastore_id = "fast-nvme"
    size         = 16
  }

  network_interface {
    name     = "eth0"
    bridge   = "vmbr0"
    firewall = false
  }

  initialization {
    hostname = "kino"

    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }

    dns {
      servers = ["1.1.1.1", "8.8.8.8"]
    }
  }

  features {
    nesting = true
  }

  # Required for Tailscale to create tailscale0 inside the LXC.
  device_passthrough {
    path = "/dev/net/tun"
  }

  # ZFS media bind mounts: host paths → Plex library paths in container
  mount_point {
    volume = "/media/cold/films"
    path   = "/media/films"
  }

  mount_point {
    volume = "/media/cold/shows"
    path   = "/media/shows"
  }

  lifecycle {
    ignore_changes = [
      operating_system,  # template_file_id mismatch with state
      mount_point,       # host bind mounts are managed by Ansible without replacing the LXC
      features[0].mount, # managed outside provider
      features[0].fuse,
      features[0].keyctl,
      features[0].mknod,
    ]
  }
}

# ─── LXC: qbittorrent (103) — BitTorrent server ─────────────

resource "proxmox_virtual_environment_container" "qbittorrent" {
  node_name     = "divaltor-dc"
  vm_id         = 103
  started       = true
  start_on_boot = true
  unprivileged  = false

  description = "qBittorrent server — ZFS-backed downloads via bind mount"

  operating_system {
    type             = "debian"
    template_file_id = proxmox_download_file.debian_13_lxc_template.id
  }

  cpu {
    architecture = "amd64"
    cores        = 2
  }

  console {
    enabled   = true
    tty_count = 2
    type      = "tty"
  }

  memory {
    dedicated = 1024
    swap      = 256
  }

  disk {
    datastore_id = "fast-nvme"
    size         = 16
  }

  network_interface {
    name     = "eth0"
    bridge   = "vmbr0"
    firewall = false
  }

  initialization {
    hostname = "qbittorrent"

    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }

    dns {
      servers = ["1.1.1.1", "8.8.8.8"]
    }
  }

  features {
    nesting = true
  }

  # Required for Tailscale to create tailscale0 inside the LXC.
  device_passthrough {
    path = "/dev/net/tun"
  }

  # Existing HDD downloads remain mounted for access and manual migration.
  mount_point {
    volume = "/media/cold/downloads"
    path   = "/media/cold/downloads"
  }

  lifecycle {
    ignore_changes = [
      operating_system,  # template_file_id mismatch with state
      mount_point,       # host bind mounts are managed by Ansible without replacing the LXC
      features[0].mount, # managed outside provider
      features[0].fuse,
      features[0].keyctl,
      features[0].mknod,
    ]
  }
}

# ─── LXC: sftpgo (105) — SFTP/WebDAV file server ───────────

resource "proxmox_virtual_environment_container" "sftpgo" {
  node_name     = "divaltor-dc"
  vm_id         = 105
  started       = true
  start_on_boot = true
  unprivileged  = false

  description = "SFTPGo file server — ZFS-backed SFTP, WebDAV, and WebClient"

  operating_system {
    type             = "debian"
    template_file_id = proxmox_download_file.debian_13_lxc_template.id
  }

  # LXC processes execute directly on the host CPU; two cores leave enough
  # headroom for concurrent encrypted transfers and password hashing.
  cpu {
    architecture = "amd64"
    cores        = 2
  }

  console {
    enabled   = true
    tty_count = 2
    type      = "tty"
  }

  memory {
    dedicated = 512
    swap      = 256
  }

  disk {
    datastore_id = "fast-nvme"
    size         = 8
  }

  network_interface {
    name     = "eth0"
    bridge   = "vmbr0"
    firewall = false
  }

  initialization {
    hostname = "sftpgo"

    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }

    dns {
      servers = ["1.1.1.1", "8.8.8.8"]
    }
  }

  features {
    nesting = true
  }

  # Required for Tailscale and its public Funnel endpoints.
  device_passthrough {
    path = "/dev/net/tun"
  }

  # Shared ZFS directory: /media/cold/shared on host → /mnt/share in container.
  mount_point {
    volume = "/media/cold/shared"
    path   = "/mnt/share"
  }

  lifecycle {
    ignore_changes = [
      operating_system,  # template_file_id mismatch with state
      features[0].mount, # managed outside provider
      features[0].fuse,
      features[0].keyctl,
      features[0].mknod,
    ]
  }
}

# ─── LXC: monitoring (106) — Prometheus and Grafana ─────────

resource "proxmox_virtual_environment_container" "monitoring" {
  node_name     = "divaltor-dc"
  vm_id         = 106
  started       = true
  start_on_boot = true
  unprivileged  = true

  description = "Prometheus, Grafana, and Proxmox metrics exporter"

  operating_system {
    type             = "debian"
    template_file_id = proxmox_download_file.debian_13_lxc_template.id
  }

  cpu {
    architecture = "amd64"
    cores        = 4
  }

  console {
    enabled   = true
    tty_count = 2
    type      = "tty"
  }

  memory {
    dedicated = 2560
    swap      = 1024
  }

  disk {
    datastore_id = "fast-nvme"
    size         = 128
  }

  network_interface {
    name     = "eth0"
    bridge   = "vmbr0"
    firewall = false
  }

  initialization {
    hostname = "monitoring"

    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }

    dns {
      servers = ["1.1.1.1", "8.8.8.8"]
    }
  }

  # Debian 13 uses systemd 257, which needs LXC nesting support.
  features {
    nesting = true
  }

  lifecycle {
    ignore_changes = [
      operating_system, # template_file_id mismatch with state
    ]
  }
}

# ─── Storage layout (managed at host level) ─────────────────
# Host disk (500 GB Samsung 970 EVO Plus): ext4 root on pve/root, no LVM-Thin.
#   local-lvm is omitted so the host can use the remaining space under /var/lib/vz.
# VM disk (4 TB WD_BLACK SN850X): single-disk ZFS pool "vmdata" exposed as
#   Proxmox storage "fast-nvme". Add a second 4 TB disk as a mirror for redundancy.
# HDD pool: 4× 6TB ZFS RAIDZ1 "pool" (~22TB) — bulk data.
# ────────────────────────────────────────────────────────────

# ─── ZFS Pool (documented, not managed by OpenTofu) ─────────
# ZFS pool "pool" across 4× 6TB HDDs (RAIDZ1), ~22TB total.
# ZFS datasets are managed via Ansible (see ansible/roles/zfs/).
# The Proxmox API exposes ZFS info but the bpg provider does not
# manage ZFS pools/datasets directly.
