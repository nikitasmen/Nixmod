{ config, pkgs, lib,  ... }:

{
   
  #Enable OpenGl
  hardware.graphics = {
  enable = true; 
  }; 

  # Stable DRM names for Hyprland's AQ_DRM_DEVICES: cardN numbering changes between boots
  # (simpledrm sometimes takes card0), and /dev/dri/by-path names contain ':' which breaks the list.
  services.udev.extraRules = ''
    SUBSYSTEM=="drm", KERNEL=="card*", KERNELS=="0000:05:00.0", SYMLINK+="dri/amd-igpu"
    SUBSYSTEM=="drm", KERNEL=="card*", KERNELS=="0000:01:00.0", SYMLINK+="dri/nvidia-dgpu"
  '';

  services.xserver.videoDrivers = [ "modesetting" "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true;
    powerManagement.finegrained = true; 
    
    open = true;
    
    prime = {
      amdgpuBusId = "PCI:5:0:0";
      nvidiaBusId = "PCI:1:0:0";
      offload.enable = true; 
      offload.enableOffloadCmd = true; 
    };
    package = config.boot.kernelPackages.nvidiaPackages.stable; 
  };
} 
