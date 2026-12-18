# Windows VM support (QEMU/KVM + libvirt + virt-manager).
# The VM disk image itself lives outside the Nix store (e.g. ~/VMs/)
# on the external SSD. Use a generic CPU model (qemu64 / host-model)
# in the VM definition, not host-passthrough, so the same VM starts
# on both Intel and AMD machines. Each PC needs VT-x/AMD-V enabled
# in firmware for KVM acceleration.
{ pkgs, lib, ... }:

{
  virtualisation.libvirtd = {
    enable = true;
    qemu = {
      package = pkgs.qemu_kvm;
      # Windows 11 wants a TPM 2.0; swtpm provides it in software.
      swtpm.enable = true;
      # UEFI firmware (OVMF) is available by default in current
      # nixpkgs; the old qemu.ovmf submodule was removed.
    };
  };

  programs.virt-manager.enable = true;

  # qemu-img etc. on PATH for creating the VM disk image by hand.
  environment.systemPackages = [ pkgs.qemu_kvm ];

  # Let the guest reach DHCP/DNS on the libvirt NAT bridge.
  networking.firewall.trustedInterfaces = [ "virbr0" ];

  # Declarative VM definitions via NixVirt. NOTE: domains not listed
  # here are deleted from libvirt, so keep every VM in this list.
  virtualisation.libvirt = {
    enable = true;
    connections."qemu:///system" = {
      # The default NAT network starts inactive on NixOS; declare it
      # active so the VM can start. NOTE: networks not listed here
      # are deleted from libvirt, same as domains below.
      networks = [
        {
          definition = ../config/vm/default-network.xml;
          active = true;
        }
      ];
      domains = [
        {
          definition = ../config/vm/windows.xml;
          active = null; # do not force running/stopped on rebuild
        }
      ];
    };
  };

  # SPICE guest tools channel / USB redirection support.
  virtualisation.spiceUSBRedirection.enable = true;

  # This install boots on multiple PCs from an external SSD, so the
  # libvirt secrets key must not be sealed to one PC's TPM (libvirtd
  # fails at the CREDENTIALS step on any other machine). Disable
  # secret encryption entirely; no libvirt secrets are used.
  environment.etc."libvirt/secret.conf".text = ''
    encrypt_data = 0
  '';
  # Empty assignments reset the packaged 10-secret.conf drop-in
  # (Requires + LoadCredentialEncrypted for the TPM-sealed key).
  systemd.services.libvirtd.overrideStrategy = "asDropinIfExists";
  systemd.services.libvirtd.serviceConfig.LoadCredentialEncrypted = "";
  # Requires= cannot be reset by an empty assignment, so instead of
  # masking the key-init service (which libvirtd Requires), turn it
  # into a no-op.
  systemd.services.virt-secret-init-encryption.serviceConfig.ExecStart =
    lib.mkForce [ "" "${pkgs.coreutils}/bin/true" ];
}
