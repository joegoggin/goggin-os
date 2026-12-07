{
    config,
    lib,
    pkgs,
    ...
}:
let
    cfg = config.goggin-os.hyprland;
    outputs = map (monitor: monitor.output) cfg.monitors;
    fallback = {
        output = "";
        mode = "preferred";
        position = "auto";
        scale = 1;
    };
    layout = import ./workspace-layout.nix {
        inherit lib;
        inherit (cfg) monitors;
    };
    workspaceSlots = builtins.listToAttrs (
        map (group: {
            name = group.output;
            value = group.workspaces;
        }) layout
    );
    monitorKeys = {
        "1" = [ ];
        "2" = [
            "U"
            "I"
        ];
        "3" = [
            "U"
            "I"
            "O"
        ];
        "4" = [
            "Y"
            "U"
            "I"
            "O"
        ];
    };
    keys = monitorKeys.${toString (builtins.length outputs)} or [ ];
    lua = lib.generators.mkLuaInline;
    toLua = lib.generators.toLua { };
    bind = key: action: {
        _args = [
            key
            (lua action)
        ];
    };
in
{
    options.goggin-os.hyprland.monitors = lib.mkOption {
        type = lib.types.listOf (
            lib.types.submodule {
                freeformType = lib.types.attrsOf lib.types.anything;
                options.output = lib.mkOption {
                    type = lib.types.nonEmptyStr;
                    description = "Hyprland output name, such as DP-1 or eDP-1.";
                };
            }
        );
        default = [ ];
        description = ''
            Up to four Hyprland monitor rules ordered from left to right for
            monitor shortcuts. An empty list uses automatic single-monitor setup.
        '';
    };

    config =
        lib.mkIf
            (cfg.enable && pkgs.stdenv.hostPlatform.isLinux && config.wayland.windowManager.hyprland.enable)
            {
                assertions = [
                    {
                        assertion = builtins.length outputs <= 4;
                        message = "goggin-os.hyprland.monitors supports up to four outputs.";
                    }
                    {
                        assertion = lib.allUnique outputs;
                        message = "goggin-os.hyprland.monitors requires distinct output names.";
                    }
                ];

                wayland.windowManager.hyprland = {
                    settings = {
                        monitor =
                            if cfg.monitors == [ ] then
                                lib.mapAttrs (_: lib.mkDefault) fallback
                            else
                                cfg.monitors ++ [ fallback ];

                        workspace_rule = lib.concatMap (
                            group:
                            map (
                                id:
                                {
                                    workspace = toString id;
                                    persistent = true;
                                }
                                // lib.optionalAttrs (group.output != "") {
                                    monitor = group.output;
                                    default = id == builtins.head group.workspaces;
                                }
                            ) group.workspaces
                        ) layout;

                        bind = lib.concatLists (
                            lib.zipListsWith (key: output: [
                                (bind "ALT + ${key}" "hl.dsp.focus(${toLua { monitor = output; }})")
                                (bind "ALT + SHIFT + ${key}" "hl.dsp.window.move(${
                                    toLua {
                                        monitor = output;
                                        follow = false;
                                    }
                                })")
                            ]) keys outputs
                        );
                    };

                    extraConfig = ''
                        do
                            local workspaces = ${toLua workspaceSlots}

                            local function workspace_action(slot, step, move)
                                return function()
                                    local monitor = hl.get_active_monitor()
                                    if not monitor then return end
                                    local slots = workspaces[monitor.name] or workspaces[""]
                                    if not slots then return end

                                    local current = hl.get_active_workspace()
                                    local target = slot
                                    if step then
                                        target = step > 0 and 1 or #slots
                                        for index, id in ipairs(slots) do
                                            if current and current.id == id then
                                                target = (index - 1 + step) % #slots + 1
                                                break
                                            end
                                        end
                                    end

                                    local id = slots[target]
                                    if current and current.id == id then return end
                                    local destination = hl.get_workspace(id)
                                    if destination and destination.monitor and destination.monitor.name ~= monitor.name then
                                        return
                                    end

                                    if move then
                                        local window = hl.get_active_window()
                                        if window and window.monitor and window.monitor.name == monitor.name then
                                            hl.dispatch(hl.dsp.window.move({ workspace = id, follow = true }))
                                        end
                                    else
                                        hl.dispatch(hl.dsp.focus({ workspace = id }))
                                    end
                                end
                            end

                            hl.bind("ALT + F", workspace_action(nil, 1, false))
                            hl.bind("ALT + A", workspace_action(nil, -1, false))
                            hl.bind("ALT + SHIFT + F", workspace_action(nil, 1, true))
                            hl.bind("ALT + SHIFT + A", workspace_action(nil, -1, true))

                            for slot = 1, 5 do
                                hl.bind("ALT + " .. slot, workspace_action(slot, nil, false))
                                hl.bind("ALT + SHIFT + " .. slot, workspace_action(slot, nil, true))
                            end
                        end
                    '';
                };
            };
}
