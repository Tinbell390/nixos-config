# Portable hardware support: this system lives on an external SSD and
# boots on multiple PCs, so keep the initrd module set broad instead
# of tuned to one machine. Filesystems (SSD UUIDs) stay in the
# machine-local hardware-configuration.nix.
{ lib, ... }:

{
  boot.initrd.availableKernelModules = [
    # Storage: NVMe, SATA, USB mass storage / UAS
    "nvme"
    "ahci"
    "sd_mod"
    "sr_mod"
    "usb_storage"
    "uas"
    # USB host controllers
    "xhci_pci"
    "ehci_pci"
    "ohci_pci"
    "uhci_hcd"
    # Common laptop/desktop extras
    "rtsx_pci_sdmmc"
    "sdhci_pci"
    "thunderbolt"
  ];
  boot.initrd.kernelModules = [ ];

  # CPU microcode for both vendors; the wrong one is simply unused.
  hardware.cpu.intel.updateMicrocode = lib.mkDefault true;
  hardware.cpu.amd.updateMicrocode = lib.mkDefault true;

  # Wi-Fi / GPU firmware for whichever machine this boots on.
  hardware.enableRedistributableFirmware = true;
  hardware.enableAllFirmware = true;
}
