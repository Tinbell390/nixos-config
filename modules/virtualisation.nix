# Windows VM support (QEMU/KVM + libvirt + virt-manager).
# The VM disk image itself lives outside the Nix store (e.g. ~/VMs/)
# on the external SSD. Use a generic CPU model (qemu64 / host-model)
# in the VM definition, not host-passthrough, so the same VM starts
# on both Intel and AMD machines. Each PC needs VT-x/AMD-V enabled
# in firmware for KVM acceleration.
{ pkgs, ... }:

{
  virtualisation.libvirtd = {
    enable = true;
    qemu = {
      package = pkgs.qemu_kvm;
      # Windows 11 wants a TPM 2.0; swtpm provides it in software.
      swtpm.enable = true;
      # UEFI firmware (OVMF) with Secure Boot support.
      ovmf = {
        enable = true;
        packages = [ pkgs.OVMFFull.fd ];
      };
    };
  };

  programs.virt-manager.enable = true;

  # Declarative VM definitions via NixVirt. NOTE: domains not listed
  # here are deleted from libvirt, so keep every VM in this list.
  virtualisation.libvirt = {
    enable = true;
    connections."qemu:///system".domains = [
      {
        definition = ../config/vm/windows.xml;
        active = null; # do not force running/stopped on rebuild
      }
    ];
  };

  # SPICE guest tools channel / USB redirection support.
  virtualisation.spiceUSBRedirection.enable = true;
}
