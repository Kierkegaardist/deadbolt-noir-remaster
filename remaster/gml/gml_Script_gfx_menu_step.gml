// oGfxPost scope: [F10] Interactive Noir Remaster Settings Menu input (12 rows: 0..11).
if (keyboard_check_pressed(vk_escape))
{
    menu_open = 0;
    gfx_config_save();
    exit;
}
if (keyboard_check_pressed(vk_up) || keyboard_check_pressed(ord("W")))
    menu_sel = (menu_sel + 11) mod 12;
if (keyboard_check_pressed(vk_down) || keyboard_check_pressed(ord("S")))
    menu_sel = (menu_sel + 1) mod 12;
var tdir = 0;
if (keyboard_check_pressed(vk_left) || keyboard_check_pressed(ord("A")))
    tdir = -1;
if (keyboard_check_pressed(vk_right) || keyboard_check_pressed(ord("D")) || keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space))
    tdir = 1;
if (tdir != 0)
{
    switch (menu_sel)
    {
        case 0:
            global.gfx_on = !global.gfx_on;
            if (!global.gfx_on) { global.gfx_split = 0; with (oPendantLight1) image_angle = 0; event_user(0); }
            break;
        case 1:
            global.gfx_qual = (global.gfx_qual + 3 + tdir) mod 3;
            if (global.gfx_qual == 0)
            {
                global.gfx_bloom = 0.6;
                global.gfx_vol = 0.6;
                global.gfx_grain = 0.5;
                global.gfx_gi_on = 0;
                global.gfx_cshad_on = 0;
                global.gfx_shade = 1;
                global.gfx_weather = 1;
                global.gfx_vfx = 1;
            }
            else if (global.gfx_qual == 1)
            {
                global.gfx_bloom = 0.9;
                global.gfx_vol = 0.9;
                global.gfx_grain = 0.85;
                global.gfx_gi_on = 0;
                global.gfx_cshad_on = 1;
                global.gfx_shade = 1;
                global.gfx_weather = 1;
                global.gfx_vfx = 1;
            }
            else
            {
                global.gfx_bloom = 1.0;
                global.gfx_vol = 1.0;
                global.gfx_grain = 1.0;
                global.gfx_gi_on = 1;
                global.gfx_cshad_on = 1;
                global.gfx_shade = 1;
                global.gfx_weather = 1;
                global.gfx_vfx = 1;
            }
            break;
        case 2:
            global.gfx_preset = (global.gfx_preset + 4 + tdir) mod 4;
            break;
        case 3:
            global.gfx_bloom = clamp(round((global.gfx_bloom + (0.15 * tdir)) * 20) / 20, 0, 1.5);
            break;
        case 4:
            global.gfx_vol = clamp(round((global.gfx_vol + (0.15 * tdir)) * 20) / 20, 0, 1.5);
            break;
        case 5:
            global.gfx_grain = clamp(round((global.gfx_grain + (0.15 * tdir)) * 20) / 20, 0, 1.5);
            break;
        case 6:
            global.gfx_gi_on = !global.gfx_gi_on;
            break;
        case 7:
            global.gfx_cshad_on = !global.gfx_cshad_on;
            break;
        case 8:
            global.gfx_shade = !global.gfx_shade;
            break;
        case 9:
            global.gfx_weather = !global.gfx_weather;
            break;
        case 10:
            global.gfx_vfx = !global.gfx_vfx;
            break;
        case 11:
            global.gfx_hud_remaster = !global.gfx_hud_remaster;
            break;
    }
    gfx_config_save();
}
