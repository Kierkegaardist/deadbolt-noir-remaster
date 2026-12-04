// Spawns a pooled drifting volumetric gunsmoke puff that picks up nearby lamp tint!
// argument0 = x, argument1 = y, argument2 = vx, argument3 = vy, argument4 = radius, argument5 = life frames.
if (!global.gfx_on || !global.gfx_vfx)
    exit;
var ti = global.gfx_smk_i;
global.gfx_smk_i = (ti + 1) mod global.gfx_smk_max;
var tl = gfx_shade_light(argument0, argument1);
global.gfx_smk_x[ti] = argument0;
global.gfx_smk_y[ti] = argument1;
global.gfx_smk_vx[ti] = argument2;
global.gfx_smk_vy[ti] = argument3;
global.gfx_smk_r[ti] = argument4;
global.gfx_smk_t[ti] = argument5;
global.gfx_smk_tm[ti] = max(1, argument5);
global.gfx_smk_c[ti] = merge_colour(make_color_rgb(130, 138, 152), tl[2], clamp(tl[3] * 0.75, 0.15, 0.85));
