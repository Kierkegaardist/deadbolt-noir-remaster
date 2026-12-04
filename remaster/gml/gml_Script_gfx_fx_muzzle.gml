// Gunshot muzzle flash pool + drifting lit gunsmoke + subtle cinematic recoil kick.
// argument0 = muzzle x, argument1 = muzzle y, argument2 = angle, argument3 = power (0.5..1.5).
if (!global.gfx_on || !global.gfx_vfx)
    exit;
var mx = argument0;
var my = argument1;
var mang = argument2;
var mpow = clamp(argument3, 0.4, 1.6);
var mcol = make_color_rgb(255, 202, 108);
global.gfx_muzzle_t = 5;
global.gfx_muzzle_x = mx;
global.gfx_muzzle_y = my;
global.gfx_muzzle_c = mcol;
global.gfx_kick = max(global.gfx_kick, 0.25 * mpow);
var pi0 = global.gfx_pl_i;
global.gfx_pl_i = (pi0 + 1) mod global.gfx_pl_max;
global.gfx_pl_x[pi0] = mx;
global.gfx_pl_y[pi0] = my;
global.gfx_pl_r[pi0] = 68 * mpow;
global.gfx_pl_t[pi0] = 5;
global.gfx_pl_tm[pi0] = 5;
global.gfx_pl_c[pi0] = mcol;
// 2-3 drifting lit gunsmoke puffs curling out of the barrel
var tcnt = 2 + (mpow >= 1.1);
for (var si = 0; si < tcnt; si++)
{
    var sa = mang + random_range(-24, 24);
    var sp = random_range(0.5, 1.6) * mpow;
    gfx_fx_smoke(mx + lengthdir_x(4, mang), my + lengthdir_y(4, mang), lengthdir_x(sp, sa), lengthdir_y(sp, sa) - 0.15, random_range(3, 6), irandom_range(26, 48));
}
