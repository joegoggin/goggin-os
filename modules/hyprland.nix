{ config, lib, pkgs, ... }:
let
  selectedUsers = lib.unique config.goggin-os.hyprland.users;
  isNormalUser = name:
    builtins.hasAttr name config.users.users && config.users.users.${name}.isNormalUser;
  validUsers = builtins.filter isNormalUser selectedUsers;
  userSettings = name:
    let user = config.users.users.${name};
    in {
      "${user.home}/.config".d = {
        mode = "0755";
        user = name;
        group = user.group;
      };
      "${user.home}/.config/hypr".d = {
        mode = "0755";
        user = name;
        group = user.group;
      };
      "${user.home}/.config/hypr/hyprland.lua"."L+" = {
        user = name;
        group = user.group;
        argument = "/etc/nixos-hyprland.lua";
      };
    };
in
{
  options.goggin-os.hyprland.users = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    example = [ "alice" ];
    description = ''
      Existing normal-user accounts that receive the shared Hyprland configuration.
      Each selected account's home directory and primary group come from its
      NixOS user definition. This manages the link at
      .config/hypr/hyprland.lua inside that account's home directory.
    '';
  };

  config = {
    assertions = map (name: {
      assertion = isNormalUser name;
      message = "goggin-os.hyprland.users: '${name}' must name an existing normal-user account declared in users.users.";
    }) selectedUsers;

    programs.hyprland = {
      enable = true;
      withUWSM = true;
      xwayland.enable = true;
    };

    environment.systemPackages = with pkgs; [ foot fuzzel wl-clipboard ];
    fonts.packages = with pkgs; [ dejavu_fonts ];

    environment.etc."nixos-hyprland.lua".text = ''
      hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
      hl.config({
        general = { gaps_in = 4, gaps_out = 8, border_size = 2, layout = "dwindle" },
        input = { follow_mouse = 1 },
        misc = { disable_hyprland_logo = true, force_default_wallpaper = 0 },
      })
      hl.bind("SUPER + Return", hl.dsp.exec_cmd("foot"))
      hl.bind("SUPER + D", hl.dsp.exec_cmd("fuzzel"))
      hl.bind("SUPER + Q", hl.dsp.window.close())
      hl.bind("SUPER + SHIFT + E", hl.dsp.exec_cmd("uwsm stop"))
      hl.bind("SUPER + V", hl.dsp.window.float({ action = "toggle" }))
      hl.bind("SUPER + left", hl.dsp.focus({ direction = "left" }))
      hl.bind("SUPER + right", hl.dsp.focus({ direction = "right" }))
      hl.bind("SUPER + up", hl.dsp.focus({ direction = "up" }))
      hl.bind("SUPER + down", hl.dsp.focus({ direction = "down" }))
      for i = 1, 9 do
        hl.bind("SUPER + " .. i, hl.dsp.focus({ workspace = i }))
        hl.bind("SUPER + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
      end
      hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
      hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })
      hl.on("hyprland.start", function () hl.exec_cmd("foot") end)
    '';

    systemd.tmpfiles.settings."goggin-os-hyprland" = lib.mkMerge (map userSettings validUsers);
  };
}
