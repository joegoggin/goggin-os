{ config, lib, ... }:
let
    theme = config.goggin-os.theme;
    c = theme.colors;
    defaults = lib.mapAttrsRecursive (_: lib.mkDefault);
in
{
    config = lib.mkIf (theme.enable && config.programs.yazi.enable) {
        programs.yazi.theme =
            defaults {
                spot = {
                    border.fg = c.blue;
                    title.fg = c.blue;
                    tbl_col.fg = c.blue;
                    tbl_cell = {
                        fg = c.yellow;
                        reversed = false;
                    };
                };
                mgr = {
                    cwd.fg = c.cyan;
                    border_style.fg = c.muted;
                    find_keyword = {
                        fg = c.yellow;
                        bold = true;
                    };
                    find_position.fg = c.purple;
                    symlink_target.fg = c.cyan;
                    marker_copied = {
                        fg = c.green;
                        bg = c.green;
                    };
                    marker_cut = {
                        fg = c.red;
                        bg = c.red;
                    };
                    marker_marked = {
                        fg = c.yellow;
                        bg = c.yellow;
                    };
                    marker_selected = {
                        fg = c.green;
                        bg = c.green;
                    };
                    count_copied = {
                        fg = c.background;
                        bg = c.green;
                    };
                    count_cut = {
                        fg = c.background;
                        bg = c.red;
                    };
                    count_selected = {
                        fg = c.background;
                        bg = c.yellow;
                    };
                };
                indicator = {
                    parent = {
                        fg = c.foreground;
                        bg = c.selection;
                        reversed = false;
                    };
                    current = {
                        fg = c.foreground;
                        bg = c.selection;
                        reversed = false;
                    };
                    preview = {
                        fg = c.foreground;
                        bg = c.selection;
                        reversed = false;
                    };
                };
                tabs = {
                    active = {
                        fg = c.background;
                        bg = c.green;
                        bold = true;
                    };
                    inactive = {
                        fg = c.foreground;
                        bg = c.surface;
                    };
                };
                mode = {
                    normal_main = {
                        fg = c.background;
                        bg = c.green;
                        bold = true;
                    };
                    normal_alt = {
                        fg = c.green;
                        bg = c.surface;
                    };
                    select_main = {
                        fg = c.background;
                        bg = c.yellow;
                        bold = true;
                    };
                    select_alt = {
                        fg = c.yellow;
                        bg = c.surface;
                    };
                    unset_main = {
                        fg = c.background;
                        bg = c.red;
                        bold = true;
                    };
                    unset_alt = {
                        fg = c.red;
                        bg = c.surface;
                    };
                };
                status = {
                    overall = {
                        fg = c.foreground;
                        bg = c.surface;
                    };
                    perm_type.fg = c.green;
                    perm_read.fg = c.yellow;
                    perm_write.fg = c.red;
                    perm_exec.fg = c.cyan;
                    perm_sep.fg = c.muted;
                    progress_label = {
                        fg = c.foreground;
                        bold = true;
                    };
                    progress_normal = {
                        fg = c.blue;
                        bg = c.surface;
                    };
                    progress_error = {
                        fg = c.red;
                        bg = c.surface;
                    };
                };
                input = {
                    border.fg = c.blue;
                    title.fg = c.blue;
                    value.fg = c.foreground;
                    selected = {
                        bg = c.selection;
                        reversed = false;
                    };
                };
                pick = {
                    border.fg = c.blue;
                    active = {
                        fg = c.green;
                        bold = true;
                    };
                    inactive.fg = c.foreground;
                };
                confirm = {
                    border.fg = c.blue;
                    title.fg = c.blue;
                    body.fg = c.foreground;
                    list.fg = c.foreground;
                    btn_yes = {
                        fg = c.background;
                        bg = c.green;
                        reversed = false;
                    };
                    btn_no = {
                        fg = c.foreground;
                        bg = c.selection;
                        reversed = false;
                    };
                };
                cmp = {
                    border.fg = c.blue;
                    active = {
                        fg = c.foreground;
                        bg = c.selection;
                        reversed = false;
                    };
                    inactive.fg = c.foreground;
                };
                tasks = {
                    border.fg = c.blue;
                    title.fg = c.blue;
                    hovered = {
                        fg = c.foreground;
                        bg = c.selection;
                        reversed = false;
                    };
                };
                help = {
                    on.fg = c.cyan;
                    run.fg = c.foreground;
                    desc.fg = c.muted;
                    hovered = {
                        fg = c.foreground;
                        bg = c.selection;
                        reversed = false;
                    };
                    footer = {
                        fg = c.background;
                        bg = c.foreground;
                    };
                };
                which = {
                    mask.bg = c.surface;
                    cand.fg = c.cyan;
                    rest.fg = c.muted;
                    desc.fg = c.foreground;
                    separator_style.fg = c.muted;
                };
                notify = {
                    title_info.fg = c.green;
                    title_warn.fg = c.yellow;
                    title_error.fg = c.red;
                };
            }
            // {
                icon.prepend_conds = lib.mkDefault [
                    {
                        "if" = "dir & !link & !orphan & !sticky & !dummy & hovered";
                        text = "";
                        fg = c.primary;
                    }
                    {
                        "if" = "dir & !link & !orphan & !sticky & !dummy";
                        text = "";
                        fg = c.primary;
                    }
                ];
                filetype.rules = lib.mkDefault [
                    {
                        mime = "image/*";
                        fg = c.cyan;
                    }
                    {
                        mime = "{audio,video}/*";
                        fg = c.purple;
                    }
                    {
                        mime = "application/*zip*";
                        fg = c.orange;
                    }
                    {
                        url = "*/";
                        fg = c.primary;
                    }
                    {
                        url = "*";
                        fg = c.foreground;
                    }
                ];
            };
    };
}
