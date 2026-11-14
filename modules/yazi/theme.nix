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
                app.overall.bg = c.base00;
                spot = {
                    border.fg = c.base0D;
                    title.fg = c.base0D;
                    tbl_col.fg = c.base0D;
                    tbl_cell = {
                        fg = c.base0A;
                        reversed = false;
                    };
                };
                mgr = {
                    cwd.fg = c.base0C;
                    border_style.fg = c.base03;
                    find_keyword = {
                        fg = c.base0A;
                        bold = true;
                    };
                    find_position.fg = c.base0E;
                    symlink_target.fg = c.base0C;
                    marker_copied = {
                        fg = c.base0B;
                        bg = c.base0B;
                    };
                    marker_cut = {
                        fg = c.base08;
                        bg = c.base08;
                    };
                    marker_marked = {
                        fg = c.base0A;
                        bg = c.base0A;
                    };
                    marker_selected = {
                        fg = c.base0B;
                        bg = c.base0B;
                    };
                    count_copied = {
                        fg = c.base00;
                        bg = c.base0B;
                    };
                    count_cut = {
                        fg = c.base00;
                        bg = c.base08;
                    };
                    count_selected = {
                        fg = c.base00;
                        bg = c.base0A;
                    };
                };
                indicator = {
                    parent = {
                        fg = c.base05;
                        bg = c.base02;
                        reversed = false;
                    };
                    current = {
                        fg = c.base05;
                        bg = c.base02;
                        reversed = false;
                    };
                    preview = {
                        fg = c.base05;
                        bg = c.base02;
                        reversed = false;
                    };
                };
                tabs = {
                    active = {
                        fg = c.base00;
                        bg = c.base0B;
                        bold = true;
                    };
                    inactive = {
                        fg = c.base05;
                        bg = c.base01;
                    };
                };
                mode = {
                    normal_main = {
                        fg = c.base00;
                        bg = c.base0B;
                        bold = true;
                    };
                    normal_alt = {
                        fg = c.base0B;
                        bg = c.base01;
                    };
                    select_main = {
                        fg = c.base00;
                        bg = c.base0A;
                        bold = true;
                    };
                    select_alt = {
                        fg = c.base0A;
                        bg = c.base01;
                    };
                    unset_main = {
                        fg = c.base00;
                        bg = c.base08;
                        bold = true;
                    };
                    unset_alt = {
                        fg = c.base08;
                        bg = c.base01;
                    };
                };
                status = {
                    overall = {
                        fg = c.base05;
                        bg = c.base01;
                    };
                    perm_type.fg = c.base0B;
                    perm_read.fg = c.base0A;
                    perm_write.fg = c.base08;
                    perm_exec.fg = c.base0C;
                    perm_sep.fg = c.base03;
                    progress_label = {
                        fg = c.base05;
                        bold = true;
                    };
                    progress_normal = {
                        fg = c.base0D;
                        bg = c.base01;
                    };
                    progress_error = {
                        fg = c.base08;
                        bg = c.base01;
                    };
                };
                input = {
                    border.fg = c.base0D;
                    title.fg = c.base0D;
                    value.fg = c.base05;
                    selected = {
                        bg = c.base02;
                        reversed = false;
                    };
                };
                pick = {
                    border.fg = c.base0D;
                    active = {
                        fg = c.base0B;
                        bold = true;
                    };
                    inactive.fg = c.base05;
                };
                confirm = {
                    border.fg = c.base0D;
                    title.fg = c.base0D;
                    body.fg = c.base05;
                    list.fg = c.base05;
                    btn_yes = {
                        fg = c.base00;
                        bg = c.base0B;
                        reversed = false;
                    };
                    btn_no = {
                        fg = c.base05;
                        bg = c.base02;
                        reversed = false;
                    };
                };
                cmp = {
                    border.fg = c.base0D;
                    active = {
                        fg = c.base05;
                        bg = c.base02;
                        reversed = false;
                    };
                    inactive.fg = c.base05;
                };
                tasks = {
                    border.fg = c.base0D;
                    title.fg = c.base0D;
                    hovered = {
                        fg = c.base05;
                        bg = c.base02;
                        reversed = false;
                    };
                };
                help = {
                    on.fg = c.base0C;
                    run.fg = c.base05;
                    desc.fg = c.base03;
                    hovered = {
                        fg = c.base05;
                        bg = c.base02;
                        reversed = false;
                    };
                    footer = {
                        fg = c.base00;
                        bg = c.base05;
                    };
                };
                which = {
                    mask.bg = c.base01;
                    cand.fg = c.base0C;
                    rest.fg = c.base03;
                    desc.fg = c.base05;
                    separator_style.fg = c.base03;
                };
                notify = {
                    title_info.fg = c.base0B;
                    title_warn.fg = c.base0A;
                    title_error.fg = c.base08;
                };
            }
            // {
                filetype.rules = lib.mkDefault [
                    {
                        mime = "image/*";
                        fg = c.base0C;
                    }
                    {
                        mime = "{audio,video}/*";
                        fg = c.base0E;
                    }
                    {
                        mime = "application/*zip*";
                        fg = c.base09;
                    }
                    {
                        url = "*/";
                        fg = c.base0D;
                    }
                    {
                        url = "*";
                        fg = c.base05;
                    }
                ];
            };
    };
}
