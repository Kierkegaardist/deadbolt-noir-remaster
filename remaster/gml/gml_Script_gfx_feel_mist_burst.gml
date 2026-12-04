// Glossy directional blood-mist burst: a few soft cloud puffs plus a fine spray of droplets.
// argument0 = x, argument1 = y, argument2 = direction (deg, the way the bullet travelled),
// argument3 = colour, argument4 = scale (1 = a pistol headshot).
// Shared helper: base-game headshots (gfx_feel_step) and anything else that wants a kill mist.
// Respects vanilla's gore toggle the same way phys_blood_spray does.
if (!global.gfx_on || !global.gfx_vfx || !global.gore_on)
    exit;
var mbx = argument0;
var mby = argument1;
var mbd = argument2;
var mbc = argument3;
var mbs = clamp(argument4, 0.25, 3);
var mbi;
repeat (max(1, round(4 * mbs)))
{
    mbi = global.gfx_mist_i;
    global.gfx_mist_i = (mbi + 1) mod global.gfx_mist_max;
    var mbdir = mbd + random_range(-35, 35);
    var mbsp = random_range(0.3, 0.9) * mbs;
    global.gfx_mist_x[mbi] = mbx + random_range(-2, 2);
    global.gfx_mist_y[mbi] = mby + random_range(-2, 2);
    global.gfx_mist_vx[mbi] = lengthdir_x(mbsp, mbdir);
    global.gfx_mist_vy[mbi] = lengthdir_y(mbsp, mbdir);
    global.gfx_mist_r[mbi] = random_range(3, 6) * mbs;
    global.gfx_mist_t[mbi] = irandom_range(26, 40);
    global.gfx_mist_tm[mbi] = global.gfx_mist_t[mbi];
    global.gfx_mist_c[mbi] = mbc;
}
repeat (max(2, round(8 * mbs)))
{
    mbi = global.gfx_mist_i;
    global.gfx_mist_i = (mbi + 1) mod global.gfx_mist_max;
    var mbdir2 = mbd + random_range(-18, 18);
    var mbsp2 = random_range(1.5, 3.5) * mbs;
    global.gfx_mist_x[mbi] = mbx;
    global.gfx_mist_y[mbi] = mby;
    global.gfx_mist_vx[mbi] = lengthdir_x(mbsp2, mbdir2);
    global.gfx_mist_vy[mbi] = lengthdir_y(mbsp2, mbdir2);
    global.gfx_mist_r[mbi] = 1;
    global.gfx_mist_t[mbi] = irandom_range(14, 24);
    global.gfx_mist_tm[mbi] = global.gfx_mist_t[mbi];
    global.gfx_mist_c[mbi] = merge_colour(mbc, c_white, 0.12);
}
