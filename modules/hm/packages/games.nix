{ pkgs, ... }:
{
  home.packages = with pkgs; [
    prismlauncher-unwrapped
    lunar-client
    lutris
    wineWow64Packages.full
    winetricks
    steam
    vulkan-tools
    deadlock-mod-manager
  ];
}
